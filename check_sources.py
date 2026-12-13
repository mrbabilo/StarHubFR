#!/usr/bin/env python3
"""Contrôle les sources externes dont StarHubFR dépend.

Le pendant de `check_standards.py` pour ce qui vit **hors** du dépôt : les API
qu'on interroge, les dumps qu'on télécharge, les projets dont on a repris du
code ou des idées. Même patron — un relevé comparé à `.sources-baseline.json`,
un `--update` explicite pour assumer un changement, visible dans le diff.

La différence avec le cliquet des conventions : ici, un écart n'est pas une
faute. C'est un **signal**. Une nouvelle version de SMAPI n'est pas un bug ;
c'est une chose à aller regarder. Le script dit ce qui a bougé, pas ce qui est
cassé.

Trois familles de sondes :

- `repo`      — dépôt GitHub : dernière release et date du dernier commit.
- `http`      — une URL qu'on télécharge vraiment : code HTTP et taille.
- `contract`  — une vérification de comportement, pas de version : le champ
                qu'on envoie est-il toujours accepté, la réponse a-t-elle
                toujours les clés qu'on décode. C'est la seule famille qui
                attrape une rupture **silencieuse**, celle qui rend HTTP 200 et
                une liste vide.

Usage :
    python3 check_sources.py              # relève et compare (sortie 1 si écart)
    python3 check_sources.py --report     # relève et affiche, sans juger
    python3 check_sources.py --update     # assume l'état courant comme référence
    python3 check_sources.py --only smapi # ne sonde que les clés contenant « smapi »
    python3 check_sources.py --offline    # n'exécute que les contrôles locaux

Codes de sortie :
    0  rien n'a bougé (ou --report / --update)
    1  au moins une source a changé
    2  le script lui-même n'a pas pu faire son travail (référence illisible)

Les sources injoignables sont **signalées, pas comptées comme un écart** : une
panne de réseau ne doit pas se lire comme « SMAPI a sorti une version ».
"""

from __future__ import annotations

import argparse
import html
import json
import os
import re
import shutil
import subprocess
import sys
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.abspath(__file__))
BASELINE = os.path.join(ROOT, ".sources-baseline.json")
TIMEOUT = 30
UA = "StarHubFR-source-check/1.0 (+https://github.com/mrbabilo/StarHubFR)"


# ── Sortie ────────────────────────────────────────────────────────────────────

class C:
    """Couleurs ANSI, neutralisées hors terminal."""
    on = sys.stdout.isatty()
    RED = "\033[91m" if on else ""
    YEL = "\033[93m" if on else ""
    GRN = "\033[92m" if on else ""
    DIM = "\033[2m" if on else ""
    BOLD = "\033[1m" if on else ""
    END = "\033[0m" if on else ""


def say(msg=""):
    print(msg)


# ── Accès réseau ──────────────────────────────────────────────────────────────

def _gh(path):
    """Interroge l'API GitHub, par `gh` si disponible (quota authentifié, 5 000/h)
    et par urllib sinon (60/h, partagé par IP — vite épuisé)."""
    if shutil.which("gh"):
        try:
            out = subprocess.run(["gh", "api", path],
                                 capture_output=True, text=True, timeout=TIMEOUT,
                                 stdin=subprocess.DEVNULL)
            if out.returncode == 0:
                return json.loads(out.stdout)
            # `gh` répond proprement sur un 404 : c'est une réponse, pas une panne.
            if "Not Found" in (out.stderr or ""):
                return None
        except Exception:
            pass
    req = urllib.request.Request("https://api.github.com" + path,
                                 headers={"User-Agent": UA,
                                          "Accept": "application/vnd.github+json"})
    with urllib.request.urlopen(req, timeout=TIMEOUT) as r:
        return json.load(r)


def _get(url, headers=None):
    req = urllib.request.Request(url, headers={"User-Agent": UA, **(headers or {})})
    with urllib.request.urlopen(req, timeout=TIMEOUT) as r:
        return r.status, r.read()


def _post_json(url, body):
    req = urllib.request.Request(
        url, data=json.dumps(body).encode(),
        headers={"User-Agent": UA, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=TIMEOUT) as r:
            return r.status, json.load(r)
    except urllib.error.HTTPError as e:
        return e.code, None


# ── Sondes « dépôt » ──────────────────────────────────────────────────────────

def probe_repo(spec):
    """Dernière release et dernier commit d'un dépôt GitHub.

    Les deux, et pas seulement la release : une liste de compatibilité ou un
    dépôt de traductions n'en publie jamais, et son activité ne se lit que dans
    les commits. À l'inverse, un dépôt qui publie des releases bouge tout le
    temps sur `develop` sans que ça nous concerne.
    """
    repo = spec["repo"]
    meta = _gh(f"/repos/{repo}")
    state = {"pushed_at": meta.get("pushed_at"),
             "archived": bool(meta.get("archived")),
             "default_branch": meta.get("default_branch")}
    rel = None
    prefix = spec.get("tag_prefix")
    try:
        if prefix:
            # Dépôt multi-projets : `releases/latest` rend la release du
            # dernier projet publié, quel qu'il soit (relevé du 2026-10-10 :
            # GiantCropFertilizerContinued au lieu d'UIFramework). On garde la
            # plus récente dont le tag porte le préfixe du projet suivi.
            rel = next((r for r in _gh(f"/repos/{repo}/releases?per_page=100")
                        if (r.get("tag_name") or "").startswith(prefix)), None)
        else:
            rel = _gh(f"/repos/{repo}/releases/latest")
    except urllib.error.HTTPError as e:
        if e.code != 404:
            raise
    if rel:
        state["release"] = rel.get("tag_name")
        state["released_at"] = rel.get("published_at")
    if spec.get("track_commit", True):
        # `path` : le dossier du projet suivi dans un dépôt multi-projets —
        # sinon chaque commit d'un projet voisin passe pour un écart.
        path = spec.get("path")
        commits = _gh(f"/repos/{repo}/commits?per_page=1" + (f"&path={path}" if path else ""))
        if commits:
            state["last_commit"] = commits[0]["sha"][:7]
            state["last_commit_at"] = commits[0]["commit"]["committer"]["date"]
    return state


# ── Sondes « http » ───────────────────────────────────────────────────────────

def probe_http(spec):
    """Une URL qu'on télécharge pour de vrai.

    On relève le **code et la taille**, pas une empreinte du contenu : le dump
    de compatibilité change plusieurs fois par semaine, une empreinte crierait
    en permanence. La taille attrape ce qui compte — une URL qui devient un 404
    de 14 octets, ou un fichier qui fond de moitié.

    Un code d'erreur HTTP est un **état relevé**, pas une panne de sonde. Sans
    ça, le `401` que Nexus rend légitimement à une requête sans clé se serait
    lu « injoignable » — et un vrai `404`, le jour où l'hôte change de forme,
    aurait été indistinguable de ce 401 attendu.
    """
    try:
        status, body = _get(spec["url"])
    except urllib.error.HTTPError as e:
        body = e.read() or b""
        status = e.code
    state = {"http": status, "bytes": len(body)}
    if spec.get("expect_bytes_at_least") and len(body) < spec["expect_bytes_at_least"]:
        state["alerte"] = (f"corps de {len(body)} octets, moins que le plancher "
                           f"de {spec['expect_bytes_at_least']} — l'URL a peut-être bougé")
    return state


# ── Sondes « mod » — version d'un mod du jeu, via l'oracle smapi.io ──────────

def probe_smapi_mod(spec):
    """La dernière version d'un mod Nexus, **sans clé**.

    Les pages Nexus refusent les clients non-navigateurs (403 Cloudflare,
    mesuré sur urllib et curl le 2026-09-04) et l'API v1 exige la clé du
    Trousseau — hors de question de la faire lire à un script de relevé.
    On passe donc par smapi.io, déjà le contrat réseau n° 1 de l'app, avec
    la grammaire exacte de `SmapiUpdateRequest` : une entrée
    `{id, updateKeys, installedVersion}`, **lot d'un** (un `installedVersion`
    illisible vide le lot entier — voir docs/SOURCES.md §2.1), version
    ancienne par construction pour forcer la suggestion. La réponse porte
    `metadata.main.version` : c'est l'oracle de version gratuit.

    Une réponse vide n'est pas une panne : la base smapi.io couvre les mods
    avec un décalage, un mod tout neuf peut y être absent — état relevé,
    pas alerte.
    """
    body = {
        "apiVersion": "4.1.10",   # figée, voir probe_smapi_contract
        "gameVersion": "1.6.15",
        "platform": "Mac",        # sensible à la casse : « mac » vide le lot
        "includeExtendedMetadata": True,
        # Sans UniqueID connu (archive non lue), smapi.io résout quand même par
        # la clé Nexus : l'`id` n'est qu'un écho (mesuré sur 53820, 2026-10-14).
        "mods": [{"id": spec.get("uniqueId") or f"nexus.{spec['nexusId']}",
                  "updateKeys": [f"Nexus:{spec['nexusId']}"],
                  "installedVersion": "0.0.1"}],
    }
    status, data = _post_json("https://smapi.io/api/v3.0/mods", body)
    if status != 200 or not data:
        return {"version": None,
                "note": f"réponse {status}{' vide' if status == 200 else ''} — couverture smapi.io en décalage ?"}
    meta = (data[0].get("metadata") or {})
    return {
        "version": (meta.get("main") or {}).get("version"),
        "name": meta.get("name"),
        "gitHubRepo": meta.get("gitHubRepo"),
    }


# ── Sondes « contrat » ────────────────────────────────────────────────────────

SMAPI_ENDPOINT = "https://smapi.io/api/v3.0/mods"
SMAPI_SAMPLE = [
    {"id": "Pathoschild.ContentPatcher", "updateKeys": ["Nexus:1915"],
     "installedVersion": "2.0.0"},
    {"id": "spacechase0.GenericModConfigMenu", "updateKeys": ["Nexus:5098"],
     "installedVersion": "1.11.0"},
]


def _smapi_body(**over):
    body = {"mods": SMAPI_SAMPLE, "includeExtendedMetadata": True,
            "gameVersion": "1.6.15", "platform": "Mac", "apiVersion": "4.1.10"}
    body.update(over)
    return body


def probe_smapi_contract(spec):
    """Ce que smapi.io fait de notre requête — pas sa version.

    Trois choses, et chacune a déjà cassé une fois :

    1. la requête nominale rend-elle encore des suggestions ? Un HTTP 200 avec
       une liste vide est le mode de panne maison de ce service : ni erreur, ni
       message, juste zéro mise à jour pour tout le parc ;
    2. `platform` reste-t-il sensible à la casse ? Mesuré le 2026-09-04 :
       « Mac » répond, « macOS » rend une liste vide. Le jour où le serveur
       accepte les deux, ce contrôle le dira — et le jour où il refuse
       « Mac », il criera avant que l'utilisateur ne le découvre ;
    3. la réponse porte-t-elle toujours les clés qu'on décode ?
    """
    state = {}

    status, data = _post_json(SMAPI_ENDPOINT, _smapi_body())
    state["http"] = status
    if not isinstance(data, list):
        state["alerte"] = "réponse non conforme (liste attendue)"
        return state
    state["mods_rendus"] = len(data)
    state["suggestions"] = sum(1 for m in data if (m.get("suggestedUpdate") or {}).get("version"))
    if state["suggestions"] == 0:
        state["alerte"] = ("zéro suggestion sur un échantillon volontairement "
                           "périmé — le lot silencieusement vide est de retour")

    # Le piège de la casse de `platform`.
    _, alt = _post_json(SMAPI_ENDPOINT, _smapi_body(platform="macOS"))
    state["platform_macOS_rend"] = len(alt) if isinstance(alt, list) else None

    if data:
        state["cles_racine"] = sorted(data[0].keys())
        state["cles_metadata"] = sorted((data[0].get("metadata") or {}).keys())
    return state


def probe_pathoschild_fields(spec):
    """Les champs du dump de compatibilité, et leur fréquence.

    On décode `status`, `brokeIn` et `summary`. Le dump en porte d'autres —
    `unofficialUpdate`, `warnings`, `abandonedReason` — qu'on n'exploite pas
    encore : les compter ici, c'est savoir ce qu'on laisse sur la table, et
    voir tout de suite le jour où l'un de ceux qu'on lit disparaît.
    """
    status, body = _get(spec["url"])
    raw = body.decode("utf-8", "replace")
    mods = json.loads(_strip_jsonc(raw))["mods"]
    interesting = ("status", "brokeIn", "summary", "unofficialUpdate",
                   "warnings", "abandonedReason", "nexus", "id")
    counts = {k: sum(1 for m in mods if m.get(k) is not None) for k in interesting}
    return {"http": status, "mods": len(mods), "champs": counts}


def probe_smapi_blacklist(spec):
    """La liste des mods **malveillants** bloqués par SMAPI (A2-T7).

    On relève le compte des deux sections et les clés de chaque entrée : une
    entrée neuve est un mod piégé de plus, et un changement de clés casserait
    silencieusement le croisement. Distincte de `mods.jsonc`, qui porte les
    incompatibilités — celle-ci parle de code hostile.
    """
    status, body = _get(spec["url"])
    doc = json.loads(_strip_jsonc(body.decode("utf-8", "replace")))
    entries = doc.get("Blacklist", [])
    loose = doc.get("LooseFileBlacklist", [])
    keys = sorted({k for e in entries for k in e})
    return {"http": status,
            "mods_bloques": len(entries),
            "fichiers_pieges": len(loose),
            "champs_entree": keys,
            "noms_surveilles": sorted(e.get("Name", "") for e in loose)}


def probe_nexus_file_manifests(spec):
    """A1-T11 — les manifestes de fichiers Nexus que lit la mise à jour.

    Format récent (`mod-file-manifests.nexusmods.com/<uri>`) : chemin et
    SHA-256 de chaque fichier, empreinte de l'archive. Format ancien
    (`file-metadata.nexusmods.com/…/<nom encodé>.json`) : l'arbre des chemins
    seuls, lu par le nettoyage (plan 2). Un champ renommé chez Nexus rendrait
    des manifestes lisibles mais sans empreinte : tout deviendrait « gardé »
    en silence — c'est ce que cette sonde attrape.
    """
    status, body = _get(spec["url"])
    doc = json.loads(body)
    files = doc.get("files", [])
    # Relevé du 2026-11-11 : l'hôte ancien rend 404 sur un fichier toujours
    # listé par Nexus (ItemBags 3.1.0). Laissé en exception, ce 404 faisait
    # passer toute la sonde pour « injoignable » — format récent compris, qui
    # répond — et taisait une rupture de contrat. C'est une valeur relevée :
    # 200 → 404 est un écart, que l'app dit désormais elle-même
    # (`NexusFileManifestFetcher.Outcome.legacyUnreadable`).
    try:
        legacy_status, legacy_body = _get(spec["legacy_url"])
        legacy = json.loads(legacy_body)
    except urllib.error.HTTPError as e:
        legacy_status, legacy = e.code, {}

    def children(node):
        for child in node.get("children", []):
            yield child
            yield from children(child)

    return {"http": status,
            "fichiers": len(files),
            "champs_fichier": sorted({k for f in files for k in f}),
            "empreintes_fichiers": sum(1 for f in files
                                       if (f.get("file_hashes") or {}).get("SHA256")),
            "empreinte_archive": bool(((doc.get("archive") or {}).get("hashes") or {}).get("SHA256")),
            "http_ancien": legacy_status,
            "champs_ancien": sorted({k for c in children(legacy) for k in c})}


def _strip_jsonc(raw):
    """Retire commentaires et virgules traînantes, **sans toucher aux chaînes**.

    Un `//` vit dans presque toutes les URL du dump : une regex naïve couperait
    au milieu de `https://…` et rendrait le fichier illisible.
    """
    out, in_str, esc, i = [], False, False, 0
    while i < len(raw):
        c = raw[i]
        if in_str:
            out.append(c)
            if esc:
                esc = False
            elif c == "\\":
                esc = True
            elif c == '"':
                in_str = False
            i += 1
            continue
        if c == '"':
            in_str = True
            out.append(c)
            i += 1
            continue
        if c == "/" and i + 1 < len(raw) and raw[i + 1] == "/":
            while i < len(raw) and raw[i] != "\n":
                i += 1
            continue
        if c == "/" and i + 1 < len(raw) and raw[i + 1] == "*":
            j = raw.find("*/", i + 2)
            i = j + 2 if j >= 0 else len(raw)
            continue
        out.append(c)
        i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(out))


# ── Sondes locales ────────────────────────────────────────────────────────────

def probe_pinned_constants(spec):
    """Les versions **codées en dur** dans les sources, relevées sur le disque.

    Elles ne changent que par un commit, mais c'est justement le point : les
    comparer à ce que les sources externes annoncent est la seule façon de voir
    qu'une constante a pris du retard. Aucune n'est fautive par nature —
    `apiVersion` est délibérément figée, et mesurée comme sans effet.
    """
    def grep1(path, pattern):
        try:
            text = open(os.path.join(ROOT, path), encoding="utf-8").read()
        except OSError:
            return None
        m = re.search(pattern, text)
        return m.group(1) if m else None

    return {
        "smapi_apiVersion": grep1("StarHubTH/Models/SmapiUpdateRequest.swift",
                                  r'apiVersion\s*=\s*"([^"]+)"'),
        "smapi_defaultGameVersion": grep1("StarHubTH/Models/SmapiUpdateRequest.swift",
                                          r'defaultGameVersion\s*=\s*"([^"]+)"'),
        "nexus_apiBase": grep1("StarHubTH/Models/NexusRequestBuilder.swift",
                               r'apiBase\s*=\s*"([^"]+)"'),
        "smapi_endpoint": grep1("StarHubTH/SmapiUpdateClient.swift",
                                r'endpoint\s*=\s*URL\(string:\s*"([^"]+)"'),
        "pathoschild_dumpURL": grep1("StarHubTH/Models/PathoschildCompatibilityList.swift",
                                     r'"(https://raw\.githubusercontent\.com/[^"]+)"'),
    }


# ── Le registre ───────────────────────────────────────────────────────────────
#
# L'ordre est celui de `docs/SOURCES.md` : ce que l'app appelle en marche,
# puis ce dont elle a repris du code, puis ce qu'elle observe.

SOURCES = [
    # — Contrats réseau vivants —
    {"key": "smapi.io/contrat", "kind": "contract", "probe": probe_smapi_contract,
     "role": "API de mise à jour : le verdict de tous les mods du parc",
     "used_by": "StarHubTH/SmapiUpdateClient.swift"},

    {"key": "pathoschild/dump", "kind": "contract", "probe": probe_pathoschild_fields,
     "url": "https://raw.githubusercontent.com/Pathoschild/SmapiCompatibilityList"
            "/develop/data/mods.jsonc",
     "role": "filet hors-ligne des verdicts de compatibilité",
     "used_by": "StarHubTH/Models/PathoschildCompatibilityList.swift"},

    {"key": "smapi/blacklist", "kind": "contract", "probe": probe_smapi_blacklist,
     "url": "https://smapi.io/SMAPI.blacklist.json",
     "role": "la liste des mods MALVEILLANTS que SMAPI refuse de charger — "
             "distincte de mods.jsonc (incompatibilités) : ici les messages "
             "parlent de code hostile, et plusieurs entrées sont des reuploads "
             "piégés de mods légitimes",
     "used_by": "StarHubTH/Models/SmapiBlacklist.swift",
     "note": "un écart ici n'est pas une régression mais une nouvelle menace : "
             "une entrée de plus veut dire un mod piégé de plus, à croiser au parc"},

    {"key": "nexus/manifestes-fichiers", "kind": "contract", "probe": probe_nexus_file_manifests,
     "url": "https://mod-file-manifests.nexusmods.com/2f/0b/09/2f0b092f-2356-40ca-9fa0-de6a44e27c00",
     "legacy_url": "https://file-metadata.nexusmods.com/file/nexus-files-s3-meta/1303/5382/"
                   "ItemBags%203.1.0%20%28PC%29-5382-3-1-0-1746473523.zip.json",
     "role": "A1-T11 — ce que chaque fichier Nexus contient (chemins, SHA-256) : "
             "la mise à jour y reconnaît les fichiers qu'un auteur a retirés",
     "used_by": "StarHubTH/Models/NexusFileManifestFetcher.swift",
     "note": "témoins : Wildroot Chronicles 1.4.2 (fichier 184199, format récent) "
             "et ItemBags 3.1.0 (format ancien, chemins seuls)"},

    {"key": "nexus/api-v1", "kind": "http",
     "url": "https://api.nexusmods.com/v1/games/stardewvalley.json",
     "role": "API Nexus v1 — mods, fichiers, quota, compte",
     "used_by": "StarHubTH/Models/NexusRequestBuilder.swift",
     "note": "sans clé, un 401 est la bonne réponse : on vérifie que l'hôte "
             "répond et n'a pas été retiré, pas qu'il nous laisse entrer"},

    # — Dépôts dont on suit les versions —
    {"key": "SMAPI", "kind": "repo", "repo": "Pathoschild/SMAPI",
     "role": "le format du journal, le schéma de manifeste, l'installateur téléchargé, "
             "et les accroches internes de la sonde (SCore.RequestAssetOperations, "
             "SCore.ReloadTranslations, ModMetadata.SetApi, SCore.TryLoadMod), "
             "et le format de config.user.json (ModsToLoadEarly)",
     "used_by": "SmapiInstaller.swift, SmapiLogParser.swift, SmapiDiagnostics.swift, "
                "companion/StarHubFR.Probe (ModCosts.cs, StartupHooks.cs)"},

    {"key": "compat-list", "kind": "repo", "repo": "Pathoschild/SmapiCompatibilityList",
     "role": "le dépôt derrière le dump ci-dessus",
     "used_by": "PathoschildCompatibilityList.swift"},

    {"key": "amont/StarHubTH", "kind": "repo", "repo": "AppleBoiy/StarHubTH",
     "role": "le projet dont StarHubFR est le fork",
     "used_by": "tout le dépôt (base commune : e38c4eb)"},

    {"key": "thai-translations", "kind": "repo", "repo": "AppleBoiy/stardew-thai-translations",
     "role": "catalogue et archives du hub de traduction thaï",
     "used_by": "StarHubTHViewModel.fetchThaiTranslations / installThaiTranslation"},

    {"key": "fork/StarHubFR", "kind": "repo", "repo": "mrbabilo/StarHubFR",
     "role": "le dépôt du fork — sa page releases alimente la détection "
             "de mise à jour de l'app (jamais l'upstream : ses releases "
             "ne sont pas les nôtres)",
     "used_by": "StarHubTHViewModel.checkForAppRelease / Models/AppReleaseCheck.swift"},

    {"key": "Stardrop", "kind": "repo", "repo": "Floogen/Stardrop",
     "role": "gestionnaire concurrent (C#/Avalonia) — audité pour ses idées",
     "used_by": "docs/audit-stardrop.md"},

    {"key": "JuniGrid", "kind": "repo", "repo": "MLD-yu/JuniGrid",
     "role": "gestionnaire concurrent (C#/WebView2, Windows, Nexus mod 53227) — "
             "relevé pour ses idées, rien de repris",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "Stardrop-NativeMac", "kind": "repo", "repo": "kxgcayh/Stardrop-NativeMac",
     "role": "gestionnaire concurrent (SwiftUI, macOS natif, Nexus mod 53356) — "
             "un fork de Stardrop qui recouvre notre créneau exact ; dépôt sous "
             "GPL-3.0 (héritée du parent) quand la page Nexus revendique MIT : "
             "ses idées se relèvent, son code ne se reprend pas sans trancher",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "MoonValley", "kind": "repo", "repo": "Vargking/MoonValley",
     "role": "gestionnaire concurrent (WinUI 3, Windows x64, .NET 10) — "
             "bibliothèque de mods avec profils, éditeur visuel de sauvegardes "
             "et atelier de mods sans code ; paru le 2026-11-24, aucune "
             "licence déclarée : ses idées se relèvent, son code ne se "
             "reprend pas",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "i18n-translator", "kind": "repo", "repo": "Nana1873/stardew-i18n-translator",
     "role": "référence du hub de traduction : jetons protégés, garanties d'écriture",
     "used_by": "docs/ (spec du hub FR), TranslationTokenCheck, TranslationDocument"},

    {"key": "save-editor", "kind": "repo", "repo": "colecrouter/stardew-save-editor",
     "role": "référence de l'édition de sauvegardes",
     "used_by": "SaveManager.swift"},

    {"key": "XnbHack", "kind": "repo", "repo": "Pathoschild/StardewXnbHack",
     "role": "référence du dépaquetage `.xnb` (glossaire du jeu)",
     "used_by": "XnbStringDictionaryReader.swift"},

    {"key": "log-doctor", "kind": "repo", "repo": "ZeroXPatch/Projects-for-Nexus-Mod",
     "role": "l'idée du diagnostic de journal SMAPI présenté au joueur ; "
             "héberge aussi la source de FasterMenuLoad",
     "used_by": "SmapiDiagnostics.swift (crédité dans CHANGELOG.md)"},

    {"key": "gmcm-source", "kind": "repo", "repo": "spacechase0/StardewValleyMods",
     "role": "source de Generic Mod Config Menu — l'origine de la convention "
             "config.<clé>.name/.tooltip que notre éditeur de config lit "
             "dans les i18n",
     "used_by": "ModConfigSchema (libellés), docs/SOURCES.md §6"},

    # — Mods du jeu observés (docs/SOURCES.md §6, audit-mods-config-perf.md) —
    {"key": "mod/gmcm", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 5098, "uniqueId": "spacechase0.GenericModConfigMenu",
     "role": "l'origine de la convention config.* lue par notre éditeur",
     "used_by": "ModConfigSchema (libellés), docs/audit-mods-config-perf.md"},

    {"key": "mod/modern-config-menu", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 49437, "uniqueId": "palmhacker13.ModernConfigMenu",
     "role": "front alternatif à la même API — la convention survit au changement de front",
     "used_by": "docs/audit-mods-config-perf.md"},

    {"key": "mod/ultrasmooth", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 50971, "uniqueId": "palmhacker13.UltraSmooth",
     "role": "corpus de test de l'éditeur (115 clés config.*) ; perf : "
             "us_analyze est un profil de soi, l'outil profond est la "
             "boîte noire us_trace (60 s) — rien chez les autres mods",
     "used_by": "docs/audit-mods-config-perf.md, docs/audit-perf-analyzers.md"},

    {"key": "mod/pure-binary-save", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 54266, "uniqueId": "palmhacker13.PureBinarySave",
     "role": "moteur de sauvegarde binaire de l'auteur d'UltraSmooth (2.0.6 "
             "sur le parc, actif ; la série 2.0.x a réécrit la fiabilité) : "
             "la partie s'écrit d'abord dans un .bin, le XML vanilla n'est "
             "recopié que ~6 s après le réveil, et plus du tout en mode "
             "disque pur. Depuis la 2.0.4, un suivi <partie>.bin.sync (date "
             "UTC + longueur du XML) fait gagner le XML à la lecture dès "
             "qu'il a été modifié ou restauré hors du mod : le .bin périmé "
             "est jeté et re-migré (AutoHeal), pas l'inverse — le scénario "
             "X138 est traité en amont, garde vérifiée en DLL le "
             "2026-11-18, alerte de l'app maintenue comme filet jusqu'à "
             "validation en jeu. 2.0.2 protège spacecore-serialization.json ; "
             "2.0.3 charge les caches en priorité Low (plus de conflit avec "
             "les packs CP) ; 2.0.5 surveille Centre communautaire et Musée. "
             "Décompilé le 2026-11-02 (1.0.10) puis le 2026-11-18 (2.0.6) ; "
             "hors du catalogue A5-T7 (l'unique commune avec UltraSmooth "
             "2.8.4, InvalidateCache, a disparu : 2.9.x ne la patche plus)",
     "used_by": "docs/audit-ultrasmooth-2.7.2.md, docs/audit-ultrasmooth-2.9.2.md, docs/SOURCES.md §5"},

    {"key": "mod/faster-menu-load", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 41564, "uniqueId": "ZeroXPatch.FasterMenuLoad",
     "role": "mod de perf ZeroXPatch — sa source vit dans le monorepo déjà suivi (log-doctor)",
     "used_by": "docs/audit-mods-config-perf.md"},

    {"key": "mod/loading-optimizer", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 50153, "uniqueId": "neoiw.StardewLoadingOptimizer",
     "role": "orchestrateur perf ; journalise [OPTIMIZER CONFIG], ligne à parser (chantier D2)",
     "used_by": "docs/audit-mods-config-perf.md"},

    {"key": "mod/speedy-solutions", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 37301, "uniqueId": "SinZ.SpeedySolutions",
     "role": "mod de perf de chargement (cache d'images, TBin) ; membre de deux "
             "paires du catalogue des recouvrements (A5-T7) — une version neuve "
             "peut rendre la ligne fausse, la redécompiler",
     "used_by": "StarHubTH/Models/PerformanceOverlap.swift"},

    {"key": "mod/profiler", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 12135, "uniqueId": "SinZ.Profiler",
     "role": "la télémétrie que le chantier D1 parse ([BigLoop]) ; installé mais en pause sur le parc",
     "used_by": "chantier D1 (ROADMAP), docs/SOURCES.md §5, §6"},

    {"key": "mod/fast-loads", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 19454, "uniqueId": "spajus.fastloads",
     "role": "cache de hachage des routes de PNJ (2023) — le coût de chargement "
             "que le jeu a corrigé en 1.6 ; étiqueté « Broken in Version 1.6 » "
             "sur Nexus, jamais installé sur le parc",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "fastloads-source", "kind": "repo", "repo": "spajus/stardew-valley-fast-loads",
     "role": "source du mod FastLoads — figée en 2023-12 ; un nouveau commit "
             "signifierait une reprise (port 1.6+) à réévaluer",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "profiler-source", "kind": "repo", "repo": "SinZ163/StardewMods",
     "role": "source du mod Profiler — le format de journal que D1-T2 doit parser",
     "used_by": "chantier D1 (ROADMAP)"},

    {"key": "mod/radiance", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 49397, "uniqueId": "phuicmt.SDVRadiance",
     "role": "suite graphique lourde ; diagnostic FrameCost (14 parties "
             "CPU+GPU, ours / not ours, arrival+N) — radiance_report "
             "écrit dans ~/Documents/Radiance-Dumps/",
     "used_by": "docs/SOURCES.md §6, docs/audit-perf-analyzers.md"},

    {"key": "mod/save-launcher", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 52041, "uniqueId": "Codex.StardewSaveLauncher.Companion",
     "role": "le cas limite de l'installateur : une archive de 113 Mo dont le "
             "SEUL manifeste vit quatre niveaux sous un .app (Contents/Resources/"
             "CompanionMod). `detectZipStructure` y répond `.singleMod` et pose "
             "le companion seul — l'application, qui est le produit, est écartée "
             "sans un mot. Le mod est inerte sans elle : il lit la variable "
             "STARDEW_SAVE_LAUNCHER_REQUEST qu'elle seule pose. Audité le "
             "2026-09-14 : serveur ASP.NET sur 127.0.0.1:5177, onze routes /api "
             "sans authentification, signature ad-hoc sans TeamIdentifier",
     "used_by": "docs/roadmap-archive.md §3 ter (audit), A1-T4"},

    {"key": "mod/event-studio", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 51824, "uniqueId": "xzqute.StardewEventStudio",
     "role": "éditeur d'évènements en jeu, suivi pour son i18n/default.json de "
             "41 992 octets — le plus gros corpus de clés d'un seul mod du parc "
             "de test, et donc le cas de charge de l'éditeur de traduction. "
             "Audité le 2026-09-14 : aucune référence réseau, process ou "
             "réflexion dans ses deux DLL",
     "used_by": "docs/roadmap-archive.md §3 ter (audit)"},

    {"key": "mod/keybind-radar", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 52710, "uniqueId": "wooa.KeybindRadar",
     "role": "radar de raccourcis en jeu (conflits, non-assignés, saut GMCM) — "
             "recouvre l'axe C4 ; décompilé le 2026-09-23, notre KeybindScanner "
             "est plus riche (118 raccourcis sans indice de nom que son "
             "heuristique rate)",
     "used_by": "docs/audit-keybind-radar-savesaver.md, docs/SOURCES.md §5"},

    {"key": "mod/hotkey-hub", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 53820, "uniqueId": "tangsuan.Hotkeys",
     "role": "panneau de raccourcis en jeu (tangsuanz, 0.1.0, paru le "
             "2026-10-13), recouvre l'axe C4 comme Keybind Radar ; décompilé "
             "le 2026-10-14, en pause sur le parc. Parcourt tout Mods/ sur "
             "disque (dossiers pointés exclus) et parse chaque config.json au "
             "SaveLoaded, synchrone ; déclenche par Helper.Input.Press ; ni "
             "réseau ni Harmony. Dépend de StardewUI 0.6.1+. UpdateKeys vide",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "mod/keybind-sheet", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 54867, "uniqueId": "bao7221.KeybindSheet",
     "role": "panneau de raccourcis en jeu (bao7221, 1.0.1, paru le "
             "2026-10-31), recouvre l'axe C4 : configs de tous les mods + 27 "
             "raccourcis vanilla, conflits en trois couleurs. Traduction à la "
             "volée par DeepL/Google/OpenAI/DeepSeek avec la clé de "
             "l'utilisateur, clés en clair dans son config.json, cache "
             "translation.cache.json à sa racine ; notes utilisateur réécrites "
             "dans assets/catalog.json livré. Décompilé le 2026-11-02",
     "used_by": "docs/audit-keybind-mods-2026-11-02.md, docs/SOURCES.md §5"},

    {"key": "mod/mld-keybind", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 54946, "uniqueId": "YuGe.KeybindAtlas",
     "role": "table de raccourcis en jeu qui les RÉÉCRIT (MLD210, 0.2.0, "
             "paru le 2026-11-02) : vanilla dans les options, mods par les "
             "objets GMCM ; changements mis en attente jusqu'à Apply, "
             "réinitialisation par une copie jetable de la classe de config, "
             "repli par Reset + Save du mod. UpdateKeys vide. Décompilé le "
             "2026-11-02 : écrit dès le premier F9, réduit une KeybindList à "
             "une combinaison",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "mod/taums-inventory-hotkeys", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 54533, "uniqueId": "Taum.InventoryHotkeys",
     "role": "boutons de raccourcis dans l'inventaire (Taum, version Nexus "
             "« 7 », paru le 2026-10-25), GMCM requis. Ses profils saisis à "
             "la main vivent dans Mods/Taum's Inventory Hotkeys/profiles/ — "
             "classe « données runtime » du §6, non régénérables, gardés par "
             "le tri A1-T11. Manifeste 1.0.3 sans UpdateKeys. Décompilé le "
             "2026-11-02 : rejoue les touches des autres mods",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "mod/global-settings", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 55454, "uniqueId": "yousv.GlobalSettings",
     "role": "menu Options refait en jeu (Yousv, 1.0.0, paru le 2026-11-14) : "
             "recherche dans tous les onglets, réglages globaux partagés entre "
             "parties avec exclusions par save, rebinding des contrôles vanilla "
             "avec alertes de conflit en direct — même terrain que GCSR "
             "(Nexus 33653), actif sur le parc, contre lequel il est gardé en "
             "pause ; sans GMCM : ses options passent ni par l'API, ni par la "
             "convention config.* — hors des relevés de la sonde (D4-T7) et de "
             "l'éditeur",
     "used_by": "docs/SOURCES.md §5, §6 ter"},

    {"key": "mod/profile-manager", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 55509, "uniqueId": "ModProfileManager",
     "role": "profils de mods gérés en jeu (Cielestia, « Mod Profiles » sur "
             "Nexus, 1.0.0, paru le 2026-11-14 ; lien Nexus déduit — UpdateKeys "
             "vide) : profils créés depuis Mods/, import de dossiers, bascule "
             "au redémarrage avec sauvegarde du dossier Mods actif avant "
             "switch — la manipulation de dossiers entiers que notre préfixe "
             "point évite. UniqueID SANS namespace (« ModProfileManager »), "
             "hors convention auteur.mod ; smapi.io ne le couvre pas encore "
             "(état relevé, pas alerte). En pause sur le parc",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "mod/translation-hub", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 55410, "uniqueId": "Hazel.TranslationHub",
     "role": "hub de traductions i18n en jeu (Hazel — 4Moonnnn sur Nexus, "
             "0.6.1, paru le 2026-11-12), concurrent direct de l'axe C : "
             "dossier de traduction déposé dans Mods/TranslationHub/Inbox, "
             "rattaché au bon mod automatiquement (UniqueID du manifeste → "
             "nom de dossier nettoyé → comparaison des clés avec chaque mod "
             "installé) puis fusionné en mémoire, sans toucher aux fichiers "
             "du mod — survit aux mises à jour ; jetons incohérents ignorés, "
             "deux traductions actives d'un même mod mises en pause ensemble, "
             "12 langues d'interface, pack compagnon "
             "Hazel.TranslationHub.Data. En pause sur le parc (les deux dossiers)",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "mod/valley-keepsake", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 56037,
     "role": "traductions et réglages des mods gardés à travers les mises à "
             "jour (NatrollEXE, « Valley Keepsake », 1.0.0, paru le "
             "2026-11-25) : bibliothèque miroir des i18n hors Mods/, "
             "appariement par score, garde anti-écrasement, restauration de "
             "config.json — en réalité un OUTIL Windows autonome (WinForms, "
             ".NET auto-contenu de 116 Mo), pas un mod SMAPI : smapi.io "
             "résout sa version par la seule clé Nexus. Décompilé le "
             "2026-11-26 (mécaniques dans ~/Outils/analyses/"
             "valleykeepsake-1.0.0/mecaniques.md) ; aucun appel smapi.io ni "
             "Nexus dans son code, mises à jour par l'API GitHub de son "
             "dépôt. Pas sur le parc",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "mod/valley-keepsake-src", "kind": "repo", "repo": "SheilaEXE/Valley-Keepsake",
     "role": "dépôt public de Valley Keepsake (aucune licence déclarée) — "
             "l'outil interroge ses releases pour se mettre à jour ; suivi "
             "de l'activité du projet",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "mod/savesaver", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 52709, "uniqueId": "Sky.SaveSaver",
     "role": "sanitation de sauvegardes au chargement (types orphelins, "
             "ErrorItems) ; décompilé le 2026-09-23. SANS UpdateKeys dans son "
             "manifeste — smapi.io peut rester muet en permanence, état relevé, "
             "pas alerte ; ses Backups vivent dans son dossier de mod "
             "(classe « données runtime » du §6, non régénérables)",
     "used_by": "docs/audit-keybind-radar-savesaver.md, docs/SOURCES.md §5"},

    {"key": "mod/internationalization", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 21317, "uniqueId": "bcmpinc.Internationalization",
     "role": "éditeur de traductions i18n en jeu (serveur web local + "
             "navigateur, aperçu vivant par réflexion dans SMAPI) — complément "
             "en jeu de notre axe C ; audité le 2026-10-04. UpdateKeys "
             "« Nexus:0 » cassé dans son manifeste — alertes SMAPI en jeu "
             "muettes, mais smapi.io résout par UniqueID (0.8.0 au relevé)",
     "used_by": "docs/audit-internationalization.md, docs/SOURCES.md §5"},

    {"key": "mod/stardropium", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 52803, "uniqueId": "Arshia1381.Stardropium",
     "role": "mod de performances (37 modules en 0.1.3, dont 15 patchent des types "
             "internes d'autres mods) ; paru et audité le 2026-09-25, delta "
             "0.1.3 puis 0.1.4-beta audités le 2026-09-26, actif sur le parc "
             "à côté d'UltraSmooth. UpdateKeys Nexus + GitHub depuis 0.1.4 ; "
             "20 méthodes patchées en commun avec UltraSmooth 2.7.2 "
             "(catalogue A5-T7, remesuré le 2026-11-02)",
     "used_by": "docs/audit-stardropium.md, docs/SOURCES.md §5"},

    {"key": "mod/stardewoptimizer", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 53663, "uniqueId": "baiyu.StardewOptimizer",
     "role": "mod de performances (14 modules sous un hub, budget de 25 % du "
             "temps d'image) ; paru et décompilé le 2026-10-09, en pause sur le "
             "parc. 6 modules actifs par défaut malgré la page, dont un GC "
             "complet bloquant et un frein sur les internes d'Automate ; "
             "UpdateKeys vide — smapi.io peut l'ignorer un temps",
     "used_by": "docs/audit-stardewoptimizer.md, docs/SOURCES.md §5"},

    {"key": "mod/stardropium-src", "kind": "repo", "repo": "ArshiaS1381/StardropiumMod",
     "role": "sources de Stardropium — un module retiré le jour même de la "
             "parution (suppression de mises à jour de Content Patcher) : "
             "suivre les commits, pas seulement la version",
     "used_by": "docs/audit-stardropium.md"},

    {"key": "mod/ui-framework", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 52945, "uniqueId": "6135.UIFramework",
     "role": "bibliothèque de menus en jeu (JSON ou C#), parue le 2026-09-26, "
             "en pause sur le parc : les packs Content Patcher y construisent "
             "des pages de réglages qui lient leurs champs à un état "
             "(`\"Bind\": \"config.volume\"`) — un second front de config, hors "
             "GMCM (optionnel), que ni le relevé GMCM de la sonde (D4-T7) ni la "
             "convention config.* ne voient ; à décompiler avant d'en conclure",
     "used_by": "docs/SOURCES.md §6"},

    {"key": "ui-framework-source", "kind": "repo", "repo": "6135/StardewValleyMods",
     "tag_prefix": "UIFramework/", "path": "StardewUIFramework",
     "role": "sources d'UI Framework (GPL-3.0, dossier StardewUIFramework) et "
             "de ses exemples ([CP] UI Framework Example) : le schéma JSON des "
             "menus et du Bind vit là",
     "used_by": "docs/SOURCES.md §6"},

    {"key": "mod/key-list", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 56754,
     "role": "panneau de raccourcis en jeu (« Key List - Quickly look up "
             "keyboard shortcuts », toantraned, 1.1.0, paru le 2026-12-10) : "
             "raccourcis vanilla et des mods installés, description, mod "
             "d'origine, recherche et filtre, doublons — cinquième du genre "
             "après Keybind Radar, hotkey hub, Keybind Sheet et MLD's Keybind, "
             "recouvre l'axe C4. Absent du parc (UniqueID non relevé) ; page "
             "Nexus lue à l'inscription, aucun journal publié, non décompilé",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "mod/yet-another-mod-menu", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 56735, "uniqueId": "Creeperkatze.YetAnotherModMenu",
     "role": "liste des mods installés en jeu (Creeperkatze, 1.2.0, paru le "
             "2026-12-10, mis à jour le 2026-12-13 ; étiqueté « AI Assisted » "
             "sur Nexus, GMCM optionnel, UpdateKeys Nexus et CurseForge) : "
             "détails et liens de chaque mod, configuration, mises à jour "
             "disponibles — recouvre notre liste de mods et l'axe C4 côté jeu. "
             "D'après son journal (1.0.0 → 1.2.0) : trie par nom, auteur ou "
             "date d'installation, groupe les mods par dossier, distingue "
             "mods C# et packs avec leur framework hôte, et télécharge puis "
             "garde les icônes des mods (revérifiées une fois par semaine). "
             "En pause sur le parc (`.Yet Another Mod Menu`, posé le "
             "2026-12-13) ; page, manifeste et journal Nexus lus à "
             "l'inscription, non décompilé",
     "used_by": "docs/SOURCES.md §5"},

    {"key": "mod/stardew-g-core", "kind": "smapi-mod", "probe": probe_smapi_mod,
     "nexusId": 56699, "uniqueId": "K4rthus.StardewGCore",
     "role": "boîte à outils de triche en jeu, touche F7 (K4rthus, 1.5.0, paru "
             "le 2026-12-09, mis à jour le 2026-12-13) : d'après son journal "
             "1.5.0, générateur d'objets (variantes aromatisées, sorties de "
             "machines), page Machines, recherche d'un objet dans tous les "
             "coffres et tri des coffres — à côté de notre catalogue d'objets "
             "et de notre lecture des coffres (B6), sans rapport avec eux ; "
             "même terrain que Control Panel (actif) et CJB Cheats Menu (en "
             "pause). Mods compagnons déclarés dans son journal : G Squad "
             "(Nexus 56913) et Outfit Perks (Nexus 56718), pages d'extension "
             "de son menu. Dépôt GitHub déclaré dans ses UpdateKeys "
             "(Karthus3560/stardew-g-core, sans licence, en retard sur Nexus). "
             "En pause sur le parc (`.StardewGCore`, posé le 2026-12-13) ; "
             "page, manifeste et journal Nexus lus à l'inscription, non "
             "décompilé",
     "used_by": "docs/SOURCES.md §5"},

    # — Local —
    {"key": "constantes-figées", "kind": "local", "probe": probe_pinned_constants,
     "role": "les versions et URL codées en dur dans les sources",
     "used_by": "—"},
]

# Sources sans sonde automatique, listées pour mémoire par `--report`.
# Les sonder demanderait une clé (donc du quota de l'utilisateur) ou un service
# qui ne tourne pas forcément.
UNPROBED = [
    ("DeepL", "api.deepl.com et api-free.deepl.com, chemins /v2/translate et "
              "/v2/usage — une sonde consommerait le quota de la clé",
     "StarHubTH/Models/DeepLClient.swift"),
    ("IA locale", "Ollama / LM Studio sur le loopback, contrat OpenAI "
                  "`POST {base}/v1/chat/completions` — ne tourne pas toujours",
     "StarHubTH/Models/LocalLLMClient.swift"),
    ("Nexus GraphQL v2", "api.nexusmods.com/v2/graphql — la recherche ; "
                         "exige un jeton",
     "StarHubTH/NexusSearchClient.swift"),
    ("Steam", "steam://run/413150 et les fichiers locaux du client Steam "
              "(nom et avatar)",
     "StarHubTHViewModel.launchGame / fetchSteamUser"),
    ("lzxd", "codeberg.org/Lonami/lzxd — le décodeur LZX dont l'algorithme a "
             "été porté. Le dépôt a **quitté GitHub** le 2026-02-09 ; "
             "Codeberg n'a pas d'API publique stable à sonder",
     "LzxdDecoder.swift, LzxdWindow.swift, LzxdTree.swift, LzxdBitstream.swift"),
]


# ── Comparaison ───────────────────────────────────────────────────────────────

def flatten(prefix, value, out):
    """Aplatit un relevé en chemins → valeur, pour dire *quoi* a bougé plutôt
    que « cette source a changé »."""
    if isinstance(value, dict):
        for k in sorted(value):
            flatten(f"{prefix}.{k}" if prefix else k, value[k], out)
    elif isinstance(value, list):
        out[prefix] = json.dumps(value, ensure_ascii=False, sort_keys=True)
    else:
        out[prefix] = value
    return out


def diff(old, new):
    a, b = flatten("", old or {}, {}), flatten("", new or {}, {})
    changes = []
    for k in sorted(set(a) | set(b)):
        if a.get(k) != b.get(k):
            changes.append((k, a.get(k), b.get(k)))
    return changes


# ── Suivi des changelogs ──────────────────────────────────────────────────────

# La clé que porte une source dans la référence pour dire jusqu'où son journal
# des modifications a été **lu par un humain ou un agent**, pas par le script.
CHANGELOG_FIELD = "changelog_reviewed"


def changelog_reminders(baseline, observed):
    """Les sources dont la version a dépassé le dernier changelog instruit.

    **Pourquoi ce n'est pas une sonde.** Les changelogs Nexus ne sont lisibles
    par aucun script : `urllib` et `curl` prennent un 403 Cloudflare (mesuré le
    2026-09-04, re-mesuré le 2026-09-14), la page `?tab=logs` ouverte dans un
    vrai navigateur ne rend qu'un squelette — son contenu arrive en AJAX et
    l'ancien endpoint `Core/Libs/Common/Widgets/ModChangeLogs` a disparu avec le
    passage à Next.js — et l'API v1 `/mods/{id}/changelogs.json` exige la clé du
    Trousseau, qu'un script de relevé n'a pas à lire.

    **Pourquoi pas GitHub non plus.** Mesuré le 2026-09-14 sur les trois seules
    sources `smapi-mod` qui déclarent un dépôt : `spacechase0/StardewValleyMods`,
    `SinZ163/StardewMods` et `ZeroXPatch/Projects-for-Nexus-Mod` n'ont **aucune
    release**, et sur les 100 tags du premier, **aucun** ne nomme GMCM. Un étage
    « notes de release » ne rendrait donc rien pour aucune d'elles — seulement
    du bruit.

    Ce qui reste est le seul geste honnête : **se souvenir de ce qui a été lu**.
    Le script compare la version relevée au dernier changelog instruit et le
    **rappelle** — il ne l'échoue pas. Un changelog non lu n'est ni un écart de
    source (sortie 1) ni une panne du script (sortie 2) : c'est une dette de
    lecture.
    """
    out = []
    for key, state in sorted(observed.items()):
        version = (state or {}).get("version")
        if not version:
            continue
        seen = (baseline.get(key) or {}).get(CHANGELOG_FIELD)
        if seen != version:
            out.append((key, version, seen))
    return out


NEXUS_GRAPHQL = "https://api.nexusmods.com/v2/graphql"


def fetch_changelog(mod_id):
    """Les changelogs d'un mod Nexus, par l'API v2 GraphQL, **sans clé**.

    **Pourquoi l'API et pas la page.** La page `?tab=logs` est publique et
    parfaitement lisible **dans un navigateur** — vérifié le 2026-09-14, 33
    versions extraites de MCM. Mais aucun client de script ne l'atteint :
    `urllib` et `curl` prennent un **403** (Cloudflare filtre sur l'empreinte
    TLS, que des en-têtes ne déguisent pas).

    **Pourquoi la v2 et plus la v1.** La v1 (`changelogs.json`) exige la clé
    du Trousseau. La v2 rend le même contenu sans clé — mesuré le 2026-09-25
    sur cinq mods (F9) : `modFiles` donne, **par fichier**, sa version, sa date
    et `changelogText`. Rendu ici au format de la v1, `{version: [lignes]}`,
    du plus ancien au plus récent ; un fichier sans journal ne crée pas
    d'entrée — un mod qui n'en publie aucun rend `{}`.
    """
    query = ("{ modFiles(modId: %d, gameId: 1303) "
             "{ version date changelogText } }" % int(mod_id))
    try:
        status, data = _post_json(NEXUS_GRAPHQL, {"query": query})
    except Exception as e:
        return None, f"{type(e).__name__}: {e}"
    if status != 200 or not isinstance(data, dict):
        return None, f"HTTP {status}"
    if data.get("errors"):
        return None, "; ".join(str(e.get("message", e)) for e in data["errors"])
    files = (data.get("data") or {}).get("modFiles")
    if files is None:
        return None, "réponse sans modFiles"
    # Même règle que `NexusModDetailV2.mergeChangelogs` (A3-T7) : un journal
    # identique sur plusieurs fichiers d'une version compte une fois, un
    # journal différent ajoute ses lignes neuves — jamais de dédoublonnage à
    # l'intérieur d'un fichier (SVE répète « . » comme séparateur).
    logs = {}
    for f in sorted(files, key=lambda f: f.get("date") or 0):
        lines = f.get("changelogText") or []
        version = f.get("version")
        if not lines or not version:
            continue
        if version not in logs:
            logs[version] = list(lines)
        elif lines != logs[version]:
            logs[version].extend(line for line in lines if line not in logs[version])
    return logs, None


def load_baseline():
    if not os.path.exists(BASELINE):
        return {}
    try:
        with open(BASELINE, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, json.JSONDecodeError) as e:
        say(f"{C.RED}[ERREUR]{C.END} `{os.path.basename(BASELINE)}` illisible : {e}")
        say("         Le corriger, ou le régénérer par `--update` en connaissance de cause.")
        sys.exit(2)


def save_baseline(data):
    with open(BASELINE, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2, sort_keys=True)
        f.write("\n")


# ── Programme ─────────────────────────────────────────────────────────────────

def main():
    ap = argparse.ArgumentParser(
        description="Relève l'état des sources externes de StarHubFR.")
    ap.add_argument("--update", action="store_true",
                    help="assume l'état courant comme nouvelle référence")
    ap.add_argument("--report", action="store_true",
                    help="affiche le relevé sans juger (sortie 0)")
    ap.add_argument("--only", metavar="MOTIF",
                    help="ne sonde que les sources dont la clé contient MOTIF")
    ap.add_argument("--offline", action="store_true",
                    help="n'exécute que les contrôles qui ne sortent pas de la machine")
    ap.add_argument("--fetch-changelogs", action="store_true",
                    help="récupère et affiche les changelogs des sources dont la "
                         "version a dépassé le dernier journal instruit (API Nexus v2, "
                         "sans clé). N'inscrit RIEN : c'est à la lecture de décider, "
                         "puis --changelog-reviewed")
    ap.add_argument("--changelog-reviewed", metavar="CLÉ=VERSION", action="append",
                    help="note qu'on a LU le journal des modifications d'une source "
                         "jusqu'à cette version (ex. mod/modern-config-menu=2.1.2). "
                         "Volontairement séparé de --update : celui-ci assume un "
                         "changement de version, il ne peut pas prétendre qu'on a lu "
                         "un changelog")
    args = ap.parse_args()

    # X149 — la note de lecture sort avant tout relevé : `--update` passerait
    # à la trappe en rendant 0.
    if args.changelog_reviewed and args.update:
        ap.error("--changelog-reviewed et --update se lancent séparément")

    if args.changelog_reviewed:
        base = load_baseline()
        for pair in args.changelog_reviewed:
            if "=" not in pair:
                say(f"{C.RED}[ERREUR]{C.END} attendu CLÉ=VERSION, reçu « {pair} »")
                return 2
            key, version = pair.split("=", 1)
            if key not in base:
                say(f"{C.RED}[ERREUR]{C.END} source inconnue : « {key} »")
                return 2
            base[key][CHANGELOG_FIELD] = version
            say(f"{C.GRN}[OK]{C.END} {key} — changelog instruit jusqu'à {C.BOLD}{version}{C.END}")
        save_baseline(base)
        return 0

    baseline = load_baseline()
    observed, unreachable = {}, []

    selected = [s for s in SOURCES
                if (not args.only or args.only.lower() in s["key"].lower())
                and (not args.offline or s["kind"] == "local")]
    if not selected:
        say(f"{C.YEL}Aucune source ne correspond au filtre.{C.END}")
        return 0

    say(f"{C.BOLD}Sources externes — relevé{C.END}")
    say("")
    for spec in selected:
        key = spec["key"]
        try:
            if spec["kind"] == "repo":
                state = probe_repo(spec)
            elif spec["kind"] == "http":
                state = probe_http(spec)
            else:
                state = spec["probe"](spec)
            observed[key] = state
            say(f"  {C.DIM}·{C.END} {key:22s} {C.DIM}{spec['role']}{C.END}")
        except Exception as e:
            unreachable.append((key, f"{type(e).__name__}: {e}"))
            say(f"  {C.YEL}?{C.END} {key:22s} {C.DIM}injoignable{C.END}")

    say("")

    if args.update:
        # Une source injoignable garde sa référence : l'écraser par du vide
        # ferait passer la panne pour un état, et le prochain retour du service
        # pour un changement.
        merged = dict(baseline)
        merged.update(observed)
        # ⚠️ Le suivi de changelog **survit** à `--update`, il n'est jamais posé
        # par lui. Sans ça, le réflexe « la version a bougé → --update »
        # estampillerait « changelog lu » sur un changelog que personne n'a
        # ouvert, et le rappel ne repartirait plus jamais. Seul
        # `--changelog-reviewed` écrit ce champ.
        for key, previous in baseline.items():
            if isinstance(previous, dict) and CHANGELOG_FIELD in previous:
                merged.setdefault(key, {})
                if isinstance(merged[key], dict):
                    merged[key][CHANGELOG_FIELD] = previous[CHANGELOG_FIELD]
        save_baseline(merged)
        say(f"{C.GRN}[OK]{C.END} Référence mise à jour "
            f"({len(observed)} source(s) relevée(s), "
            f"{len(unreachable)} conservée(s) telle(s) quelle(s)).")
        return 0

    drift = 0
    for key in sorted(observed):
        # Le suivi de changelog n'est pas un état de la source : c'est une note
        # que nous prenons sur elle. Le laisser dans la comparaison ferait
        # compter « quelqu'un a lu le changelog » comme un écart — mesuré, et
        # c'est ce qui rendait le script rouge après un `--changelog-reviewed`.
        previous = baseline.get(key)
        if isinstance(previous, dict):
            previous = {k: v for k, v in previous.items() if k != CHANGELOG_FIELD}
        changes = diff(previous, observed[key])
        if not changes:
            continue
        drift += 1
        known = key in baseline
        head = "NOUVELLE SOURCE" if not known else "A CHANGÉ"
        say(f"{C.YEL}[{head}]{C.END} {C.BOLD}{key}{C.END}")
        for path, was, now in changes:
            if known:
                say(f"    {path} : {C.DIM}{was}{C.END} → {C.BOLD}{now}{C.END}")
            else:
                say(f"    {path} = {now}")
        say("")

    for key, why in unreachable:
        say(f"{C.YEL}[INJOIGNABLE]{C.END} {key} — {why}")
    if unreachable:
        say(f"{C.DIM}    Une source injoignable n'est pas un écart : elle est "
            f"reportée, pas comptée.{C.END}")
        say("")

    if args.report:
        say(f"{C.BOLD}Relevé complet{C.END}")
        say(json.dumps(observed, ensure_ascii=False, indent=2, sort_keys=True))
        say("")
        say(f"{C.BOLD}Sources suivies à la main (pas de sonde){C.END}")
        for name, why, used in UNPROBED:
            say(f"  · {name} — {why}")
            say(f"    {C.DIM}{used}{C.END}")
        return 0

    pending = changelog_reminders(baseline, observed)

    if args.fetch_changelogs:
        if not pending:
            say(f"{C.GRN}[OK]{C.END} Aucun changelog en retard.")
            return 0
        by_key = {spec["key"]: spec for spec in SOURCES}
        missing = 0
        for skey, version, seen in pending:
            mod_id = (by_key.get(skey) or {}).get("nexusId")
            if not mod_id:
                continue
            logs, err = fetch_changelog(mod_id)
            say(f"{C.BOLD}{skey}{C.END} — Nexus {mod_id}, version {version}")
            if err:
                say(f"    {C.YEL}injoignable — {err}{C.END}")
                missing += 1
                say("")
                continue
            # Les versions postérieures au dernier journal instruit, celles
            # qu'on n'a pas lues. Sans repère, tout le journal est neuf.
            fresh = [v for v in logs if not seen or v != seen]
            if seen and seen in logs:
                order = list(logs)
                fresh = order[order.index(seen) + 1:] if seen in order else fresh
            if not logs:
                # État légitime : l'auteur n'a jamais publié de journal. Le
                # dire, plutôt que de laisser une ligne muette qu'on lirait
                # comme une panne.
                say(f"    {C.DIM}aucun changelog publié pour ce mod{C.END}")
                say("")
                continue
            for v in (fresh or list(logs))[-6:]:
                say(f"  {C.BOLD}{v}{C.END}")
                for line in logs.get(v, []):
                    # L'API rend le texte tel qu'il est saisi sur Nexus, donc
                    # avec ses entités HTML : sans ça, `Span<int>` s'affiche
                    # `Span&lt;int&gt;` et `A & B` devient `A &amp; B`.
                    say(f"    · {html.unescape(line)}")
            say("")
        say(f"{C.DIM}Rien n'a été inscrit. Après lecture : "
            f"--changelog-reviewed clé=version{C.END}")
        return 2 if missing else 0

    if pending:
        say(f"{C.DIM}[CHANGELOG]{C.END} {len(pending)} source(s) dont le journal des "
            f"modifications n'a pas été lu pour la version courante :")
        for key, version, seen in pending:
            depuis = f"lu jusqu'à {seen}" if seen else "jamais lu"
            say(f"    {key} — version {C.BOLD}{version}{C.END} ({depuis})")
        say(f"{C.DIM}    Rappel, pas un écart : `--fetch-changelogs` les affiche "
            f"(API Nexus v2, sans clé). Les lire, puis "
            f"`--changelog-reviewed clé=version`.{C.END}")
        say("")

    if drift:
        say(f"{C.YEL}[ÉCART]{C.END} {drift} source(s) ont bougé depuis la référence.")
        say("        Regarder ce qui a changé, décider, puis `--update` pour l'assumer.")
        return 1

    say(f"{C.GRN}[OK]{C.END} Aucune source n'a bougé "
        f"({len(observed)} relevée(s)).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
