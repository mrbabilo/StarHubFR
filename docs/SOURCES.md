# Sources externes de StarHubFR

> **Objet** — recenser tout ce dont l'app dépend hors de ce dépôt : les API
> qu'elle interroge en marche, les dumps qu'elle télécharge, les projets dont
> du code ou des idées ont été reprises. Et dire, pour chacune, **où elle est
> utilisée** et **comment vérifier qu'elle a bougé**.
>
> Relevé initial : **2026-09-04**. Toutes les valeurs chiffrées de ce document
> sont mesurées ce jour-là, pas estimées.
>
> ⚠️ Ce fichier est la **carte**. L'état courant, lui, se relève par
> `python3 check_sources.py` (référence dans `.sources-baseline.json`) — ne pas
> recopier de versions ici, elles pourriraient. Ce document porte les *rôles*
> et le *raisonnement*, le script porte les *valeurs*.

---

## 1. Comment vérifier

```bash
python3 check_sources.py            # relève et compare (sortie 1 s'il y a un écart)
python3 check_sources.py --report   # relève et affiche tout, sans juger
python3 check_sources.py --offline  # seulement les contrôles locaux
python3 check_sources.py --update   # assume l'état courant comme référence
python3 check_sources.py --fetch-changelogs  # va LIRE les journaux en retard (API v2, sans clé)
python3 check_sources.py --changelog-reviewed mod/x=1.2.3   # note qu'on a lu son journal
```

Même patron que `check_standards.py` / `.standards-baseline.json` : un relevé,
une référence, un `--update` explicite visible dans le diff. Une différence
de sens majeure : **un écart n'est pas une faute**. Une nouvelle version de
SMAPI n'est pas un bug, c'est une chose à aller regarder.

Les sources injoignables sont reportées séparément et **ne comptent pas comme
un écart** : une panne de réseau ne doit pas se lire comme « SMAPI a sorti une
version ». Et `--update` conserve la référence d'une source injoignable au lieu
de l'écraser par du vide.

### Les changelogs — pourquoi c'est une note, pas une sonde *(2026-09-14)*

Une version qui monte ne dit pas **ce qui a changé**, et c'est souvent le
changelog qui porte la conséquence pour notre code — le cas fondateur est MCM
2.1.0, dont le journal annonçait un `data/mod_history.json` écrit dans le dossier
du mod, que notre mise à jour supprime (devenu **A1-T7**).

**La page Nexus n'est pas lisible par un script** : `urllib` et `curl` — même
avec un `User-Agent` de navigateur — prennent un **403 Cloudflare**, et l'API v1
`/mods/{id}/changelogs.json` exige la clé du Trousseau. ⚠️ *Le paragraphe
concluait qu'aucun script ne lit un changelog Nexus ; faux depuis la mesure du
2026-09-25 : l'API v2 les rend sans clé (voir « La voie qui marche » ci-dessous).* L'ancien endpoint `Core/Libs/Common/Widgets/ModChangeLogs` a par
ailleurs disparu avec le passage de Nexus à Next.js.

> ⚠️ **Correction du 2026-09-14, le soir même** : une première version de ce
> paragraphe affirmait que la page `?tab=logs` « ne rend qu'un squelette » dans un
> vrai navigateur. **C'est faux**, et l'auteur l'a relevé. Elle est parfaitement
> lisible **sans compte** — les **33 changelogs** de MCM en ont été extraits. Deux
> erreurs de méthode se cumulaient : le DOM avait été lu **avant la fin du
> chargement** (le contenu arrive en AJAX ; un `wait_for` sur le numéro de version
> suffit), puis via `body.innerText`, **qui ne rend rien d'un conteneur masqué** —
> alors que les `<h3>Version …</h3>` étaient bien présents dans le document. Lire
> le DOM (`querySelectorAll('h3')`), jamais `innerText`, et attendre. Le suivi
> ci-dessous garde tout son sens — un agent lit la page, aucun script ne le peut —
> mais pour la bonne raison.

**GitHub ne sauve pas la mise non plus.** Sur les trois seules sources
`smapi-mod` qui déclarent un dépôt, `spacechase0/StardewValleyMods`,
`SinZ163/StardewMods` et `ZeroXPatch/Projects-for-Nexus-Mod` n'ont **aucune
release**, et sur les **100 tags** du premier, **aucun** ne nomme GMCM. Un étage
« notes de release » ne rendrait rien pour aucune d'elles.

**La voie qui marche : l'API v2, sans clé** *(F9, 2026-09-25)*.
`--fetch-changelogs` va chercher les journaux des sources en retard par
`POST https://api.nexusmods.com/v2/graphql` — `modFiles(modId, gameId: 1303)
{ version date changelogText }` — et les rend au format de l'ancienne v1,
`{version: [lignes]}`, du plus ancien au plus récent. Un journal identique
sur plusieurs fichiers d'une même version compte une fois, un journal
différent ajoute ses lignes neuves (règle d'A3-T7) ; un fichier sans journal
ne crée pas d'entrée.
Aucune clé, donc plus de Trousseau ni de `NEXUS_API_KEY` : la v1
(`changelogs.json`), qui les exigeait, et l'option `--use-keychain` sont
retirées. ⚠️ Un identifiant inconnu rend une liste **vide**, pas une erreur —
indiscernable d'un mod sans journal ; les identifiants viennent de nos propres
entrées, le cas ne se pose qu'à la saisie.

⚠️ **La commande n'inscrit rien.** Elle affiche ; c'est à la lecture de décider,
puis `--changelog-reviewed`. Poser le marqueur automatiquement rejouerait
exactement le piège de `--update` — dire « lu » d'un journal que personne n'a
ouvert.

Deux détails qui se voient à l'usage : le texte de l'API porte ses **entités
HTML** (sans `html.unescape`, `Span<int>` s'affiche `Span&lt;int&gt;`), et un mod
sans journal publié rend un objet vide — dit explicitement, plutôt qu'une ligne
muette qu'on lirait comme une panne.

Et l'on garde la mémoire de ce qu'on a lu : chaque source porte un
`changelog_reviewed` dans la référence ; le script compare la version relevée à
cette valeur et **rappelle** l'écart.

Trois propriétés, toutes vérifiées par sabotage le 2026-09-14 :

- le rappel **ne rend pas le script rouge** (sortie 0) — un changelog non lu
  n'est ni un écart de source ni une panne de script, et rougir en permanence
  tuerait le signal ;
- `--update` **ne peut pas** poser ce champ : il le recopie tel quel. C'était le
  vrai danger — le réflexe « la version a bougé → `--update` » aurait estampillé
  « changelog lu » sur un journal que personne n'a ouvert, et le rappel ne serait
  jamais reparti. Seul `--changelog-reviewed` l'écrit ;
- le champ est **exclu de la comparaison** : sans ça, prendre une note comptait
  comme un écart de la source (défaut trouvé par le test, pas par la relecture).

**Le script a été éprouvé par mutation** (2026-09-04) : nouvelle version de
SMAPI, retournement du piège `platform`, disparition d'un champ du dump,
modification d'une constante dans le code, référence corrompue — les cinq sont
attrapés, avec les bons codes de sortie (1 pour un écart, 2 pour une référence
illisible). `--update --only X` ne perd pas les autres clés. Ce dépôt a payé
assez cher des scripts qui rendaient `exit 0` sur un échec pour que ça se
vérifie plutôt que ça se suppose.

---

## 2. Contrats réseau vivants

Ce que l'app appelle pendant qu'elle tourne. Une rupture ici casse une
fonctionnalité chez l'utilisateur, souvent **en silence**.

### 2.1 smapi.io — API de mise à jour

| | |
|---|---|
| **Point d'entrée** | `POST https://smapi.io/api/v3.0/mods` |
| **Rôle** | le verdict de mise à jour **et** de compatibilité de tout le parc |
| **Code** | `StarHubTH/SmapiUpdateClient.swift`, `Models/SmapiUpdateRequest.swift`, `Models/SmapiUpdateResponse.swift` |
| **Clé requise** | non — gratuit, sans quota. C'est la voie principale ; Nexus n'est le filet que pour ce que smapi.io ne tranche pas |

**Son mode de panne est le silence.** Le service rend `HTTP 200` et une **liste
vide** quand un champ ne lui plaît pas. Quatre champs en sont capables, et les
trois premiers sont documentés dans `SmapiUpdateRequest.swift` :

1. `apiVersion` absent → aucune suggestion ;
2. `gameVersion` malformé (`"1.6.15."`, `"x.y.z"`) → lot entier vide ;
3. `installedVersion` inanalysable sur **une seule** entrée → les 150 du lot
   disparaissent ;
4. **`platform` sensible à la casse** — `"Mac"` répond, `"macOS"` et `"MacOS"`
   rendent une liste vide. Mesuré le 2026-09-04, et **jusque-là non
   documenté**. Le code envoie bien `"Mac"` ; c'est une mine, pas un défaut. Le
   contrôle de `check_sources.py` la surveille dans les deux sens.

Deux constantes figées, délibérément :

- `apiVersion = "4.1.10"` alors que SMAPI en est à 4.5.2. **Ce n'est pas du
  retard** : re-mesuré le 2026-09-04, `1.0.0`, `4.1.10` et `4.5.2` rendent les
  mêmes suggestions aux mêmes mods. La version installée, elle, est absente
  quand SMAPI a été posé hors de l'app.
- `defaultGameVersion = "1.6.15"` — conforme au jeu réellement installé
  (`SMAPI 4.5.2 with Stardew Valley 1.6.15 build 24356`).

Le chemin de version de l'URL n'est pas discriminant : `v2.0`, `v3.0` et `v4.0`
répondent tous à l'identique.

### 2.2 Pathoschild / SmapiCompatibilityList — le dump de compatibilité

| | |
|---|---|
| **URL** | `https://raw.githubusercontent.com/Pathoschild/SmapiCompatibilityList/develop/data/mods.jsonc` |
| **Rôle** | filet hors-ligne des verdicts, quand smapi.io est muet |
| **Code** | `StarHubTH/Models/PathoschildCompatibilityList.swift` |
| **Branche** | `develop` est la branche **par défaut** ; `main` n'existe pas (un lien vers `main` rend un 404 de 14 octets) |

⚠️ C'est du **JSONC** : commentaires de ligne et virgules traînantes. Et les
`//` abondent à l'intérieur des chaînes (chaque URL en porte) — une regex naïve
coupe au milieu d'un `https://` et rend le fichier illisible. Le décodeur Swift
et le `_strip_jsonc` du script traitent tous deux les chaînes à part.

**Ce qu'on n'exploite pas encore**, mesuré sur le dump (4 720 mods) puis croisé
avec le parc réel (1 090 identifiants, 292 connus du dump) :

| Champ | Dans le dump | Sur le parc | Décodé ? |
|---|---:|---:|---|
| `status` | 534 | 2 | ✅ |
| `brokeIn` | 1 109 | 8 | ✅ |
| `summary` | 334 | — | ✅ |
| `unofficialUpdate` | 67 | **5** | ❌ |
| `warnings` | 24 | **2** | ❌ |
| `abandonedReason` | 277 | 0 | ❌ |

Les cinq `unofficialUpdate` du parc sont des correctifs communautaires
installables (Bus Locations, Informant, SAAT ×2, Mod Update Menu) — voir X56.

### 2.2 ter SMAPI — `smapi-internal/metadata.json`, volet compatibilité *(A2-T5, 2026-10-07)*

Fichier **local** livré avec SMAPI (aucun réseau). JSONC : commentaires bloc/ligne,
virgules traînantes — lu par le parseur commun (`I18nLenientParser`). Section
`ModData` (188 entrées au 2026-10-07, SMAPI 4.15.9) ; chaque champ vit sous une
clé `"<borne> | Status"` qui ne s'applique que si la version installée est
**strictement inférieure** à la borne (`~1.13.11`) ; `"~"` sans borne = toujours.
Statuts : `AssumeBroken`, `Obsolete` (+ `OK` prévu par le format). Mesuré sur le
parc : 17 manifestes couverts, **0 signal réel, 14 faux positifs sans les
bornes** — d'où la clause obligatoire. Rang : smapi.io > dump Pathoschild >
ce fichier. Sémantique des bornes relevée dans le fichier lui-même et le
comportement de SMAPI (mod `AssumeBroken` en dessous de sa borne) ; code :
`Models/SmapiLocalMetadata.swift`, test sur fixture = copie du vrai fichier.

### 2.2 bis SMAPI — la liste noire des mods **malveillants**

| | |
|---|---|
| **URL** | `https://smapi.io/SMAPI.blacklist.json` |
| **Rôle** | les mods que SMAPI refuse de charger parce qu'ils sont piégés |
| **Code** | `StarHubTH/Models/SmapiBlacklist.swift` |
| **Relevé** | `smapi/blacklist` dans `check_sources.py` |

⚠️ **Ne pas confondre avec `mods.jsonc` (§2.2).** Celui-là porte les
*incompatibilités* ; celui-ci parle de **code hostile** — ses messages disent
« downloads malicious code from a remote server and runs it on your computer »,
et plusieurs entrées sont des **reuploads piégés de mods légitimes**, le cas
qu'un joueur ne distingue pas à l'œil sur Nexus.

Deux sections, relevées le 2026-09-15 (HTTP 200, 5 029 octets), re-relevées le
2026-09-23 :

| Section | Clé | Compte | Croisé au parc (1 112 manifestes) |
|---|---|---:|---|
| `Blacklist` | `Id` = `UniqueID` du manifeste | **16** *(9 le 2026-09-15)* | **0 correspondance** |
| `LooseFileBlacklist` | `Name` + `Hash` (MD5) | 1 | **0** — et aucun `.bat` du tout |

La hausse de septembre porte la liste à 16 : **10 entrées datées 2026-09**, dont
**4 d'un même auteur** (`StardewLabs.*`) — plus une campagne qu'un mod isolé,
toutes sur le même motif (« downloads malicious code from a remote server and
runs it on your computer »). Croisé au parc le 2026-09-23 : toujours
**0 correspondance**.

Trois décisions que ce document doit porter, parce qu'elles ne se déduisent pas
du code :

1. **Le croisement ignore la casse**, à l'inverse de §2.2 où la comparaison
   stricte a été mesurée sans effet. SMAPI compare les identifiants **sans** la
   casse : un reupload déclarant `opularenous.portablecommunitycenter` serait
   refusé par le jeu tout en passant pour sain chez nous. Une liste de sécurité
   doit être au moins aussi large que celle qu'elle relaie.
2. **Un document illisible rend `nil`, jamais une liste vide.** « Aucun mod
   malveillant » et « je n'ai pas su lire » ne sont pas la même chose, et les
   confondre afficherait un parc sain sur une ignorance. Même règle de cache
   qu'en §2.2 : on n'écrase le cache que par un corps qu'on sait décoder.
3. **Le `LooseFileBlacklist` est traité**, ce que sa forme rend abordable : le
   **nom** sert de grille de tri (un seul surveillé aujourd'hui), et seule
   l'**empreinte** condamne. Hacher le parc entier serait hors de question ;
   hacher les fichiers d'un nom donné ne coûte rien. Un fichier innocent qui
   porte le nom reste innocent.

⚠️ **Jamais de suppression automatique.** L'`UniqueID` est déclaratif — un mod
peut usurper celui d'un autre. On avertit, l'utilisateur agit.

⚠️ **Format en transition (SMAPI `d6f868e`, 2026-09-28).** SMAPI a retiré
`SMAPI.blacklist.json` de son dépôt : smapi.io le **génère** désormais à partir
d'une liste interne (`Pathoschild/StardewMalwareScanner.Data`,
`data/malware-blacklist.json`, branche `nightly` — dépôt **privé**, 404 pour
nous) par `MalwareBlacklistConverter`. Le document public garde ses deux
sections, mais la forme générée permet ce que notre décodeur ne lit pas :

- une entrée `Blacklist` **sans `Id`**, reconnue par la seule empreinte MD5 du
  DLL d'entrée (`EntryDllHash`) — SMAPI (`ModBlacklist.CheckMod`) la vérifie
  contre **tout** mod ; `SmapiBlacklist.decode` l'écarte en silence (garde
  `Id` non vide) ;
- une entrée `Id` + `EntryDllHash` : SMAPI exige **les deux** ; nous
  condamnerions sur l'`Id` seul (plus large, acceptable pour un avertissement) ;
- une entrée `LooseFileBlacklist` par **extension** seule (`".scr"`) ou nom
  seul : SMAPI teste chaque champ présent ; nous exigeons `Name` **et** `Hash`
  et l'écartons en silence.

Relevé le 2026-09-29 : la ressource servie est encore l'ancien JSONC commenté
(18 `Id`, aucun `EntryDllHash` ni `Extension`) — le convertisseur n'est pas
déployé. Aucun des 18 `Id` n'est au parc. **Lu depuis X116 (2026-09-29)** :
chaque champ est décodé et jugé selon les règles de SMAPI
(`SmapiBlacklistScan`) ; seules les entrées de fichier par empreinte seule
restent non vérifiées — comptées et dites au journal. Depuis X118, seuls
les mods changés depuis leur dernière vérification se relisent (registre
`smapi-blacklist-scan.json`, relecture complète si la liste change).

### 2.3 Nexus Mods — API v1 (REST)

| | |
|---|---|
| **Base** | `https://api.nexusmods.com/v1` |
| **Rôle** | fiche mod, fichiers, changelogs, quota, compte, téléchargement premium |
| **Code** | **un seul constructeur**, `Models/NexusRequestBuilder.makeRequest(path:apiKey:)`. Deux jeux d'en-têtes feraient voir deux clients distincts à Nexus |
| **Clé** | requise, dans le Trousseau (`KeychainSecret`) |
| **État** | v1 toujours servie, aucune date de retrait annoncée. Un `401` sans clé est la bonne réponse — c'est ce que le script relève |

v1 **ne sait pas chercher** : la recherche passe par GraphQL (§2.4).

**Approbation (A3-T8, 2026-10-07)** — `GET /user/endorsements.json`,
`POST /games/stardewvalley/mods/{id}/endorse.json` et `abstain.json` (chemins :
spécification officielle SwaggerHub `NexusMods/nexus-mods_public_api_params_in_form_data`
1.0, qui ne décrit pas les réponses). Corps et réponses : le client officiel
[`Nexus-Mods/node-nexus-api`](https://github.com/Nexus-Mods/node-nexus-api)
(`src/types.ts` `IEndorsement`, `IEndorseResponse`, `EndorsedStatus` ;
`src/Nexus.ts` `endorseMod`) — POST JSON `{"Version": …}`, une version qui
existe sur Nexus ; erreur lue dans `message` ou `error` ; `TOO_SOON_AFTER_DOWNLOAD`
(« 15 minutes ») et `NOT_DOWNLOADED_MOD` traduits par ce client, `IS_OWN_MOD`
présent dans Vortex et Stardrop (C#, GPL, lu, pas repris). La spécification
SwaggerHub décrit un champ de formulaire `version` : les deux clients envoient du
JSON, on suit le client officiel. **Mesuré le 2026-10-07** (mod 48694, approuvé
par l'auteur depuis l'app) : HTTP 200,
`{"message":"A request to endorse the mod was queued","status":"Endorsed"}`. Les
refus restent non mesurés ; la réponse brute de chaque geste part au journal, toute
autre forme remonte `unknown` avec son code.

**Nombre d'approbations d'un mod** — v1 `endorsement_count` (`IModInfo`, même
client officiel) ; v2 `mods { endorsements }`, mesuré sans clé le 2026-10-07 :
Content Patcher = 489 860.

**Par lots, sans clé (A3-T8 bis, 2026-10-07)** — v2
`legacyModsByDomain(ids: [{gameDomain, modId}], count:)` → `modId endorsements
updatedAt`. Mesuré : **80 mods au plus par réponse** quel que soit `count`
(20 sans), ~0,2 s, un id inconnu est absent sans erreur ; 933 mods du parc = 12
requêtes. Écarté en mesurant : `mods(filter:)` avec plusieurs `modId` (ET → 0
résultat ; `op: OR` → tout le catalogue). Code : `Models/NexusModStats.swift`,
`Stores/NexusModStatsRefresher.swift` (une fois par jour).

### 2.4 Nexus Mods — API v2 (GraphQL)

| | |
|---|---|
| **Point d'entrée** | `https://api.nexusmods.com/v2/graphql` |
| **Rôle** | la recherche de mods, la vitrine Découverte, le repli de la fiche (A3-T7 : description + `modFiles.changelogText`, **seul appel parti sans clé**) |
| **Code** | `StarHubTH/NexusSearchClient.swift`, `Models/NexusModDetailV2.swift` (fiche) ; lien « requis par » et relecture par lots : `Models/NexusTranslationLinks.swift`, `FrenchTranslationLookup.swift` (C5-T1) |
| **À savoir** | le filtre est un tag `French`, pas une catégorie. `ModsFilter` porte 27 champs, dont `categoryName` et `languageName` |
| **Sans jeton** | **faux, ce que disait cette ligne** (mesuré le 2026-09-24) : introspection, `mods(filter:…)` et `modRequirements` répondent sans clé, à condition d'envoyer un `User-Agent` — sans lui, Cloudflare rend 403. L'app garde la clé (quota, cohérence avec v1), sauf pour la fiche (A3-T7) |
| **Identifier un mod sans clé** | une seule requête `POST /v2/graphql` : `mods(filter: {gameId, modId})` pour la fiche + `modFiles(modId, gameId)` pour les fichiers, `User-Agent` obligatoire — éprouvé le 2026-11-26 à l'inscription de Valley Keepsake (fiche, 4 fichiers, journaux vides) |
| **Traductions d'un mod** | `modRequirements { modsRequiringThisMod(count:, offset:) { totalCount nodes { modId modName notes } } }` : les fiches qui déclarent le mod comme prérequis — les traductions en font partie, **sans champ de langue** (la langue se lit dans `modName`). La section « Translations » de la page web (langue → fiche) **n'est pas exposée** par le schéma (38 champs de `Mod`, aucun). Mesuré sur le parc : 176 mods traduisibles sans `fr.json`, 94 avec un id Nexus (87 distincts) ; **10** ont une traduction FR requérante, **toutes justes** ; la recherche nom + tag `French` en rend 11 dont **4 fausses**, et ses 7 justes sont déjà dans les 10. SVE (3753) : 756 requérants, 3 des 5 traductions FR de la page y figurent. ⚠️ **Le lien ne dit pas « traduction de ce mod »** : relu par l'app (Swift, API réelle), SVE rend 8 traductions FR liées dont 4 traduisent un **autre** mod qui requiert SVE, et le tag `French` seul fait passer pour traductions des mods écrits en français (3 requérants de T's Core). Règle livrée : tags `French`+`Translation` ou titre, puis « confirmée » seulement si le titre nomme le mod — sur le parc, 9 traductions liées, 8 confirmées. Les **packs** (17 candidats) n'ont jamais d'id Nexus au manifeste de tête : pour eux, recherche par nom seule |
| **Sonde** | aucune |

### 2.4 bis Nexus Mods — manifestes de fichiers *(A1-T11, 2026-09-27)*

| | |
|---|---|
| **Liste** | `modFiles(modId:, gameId: 1303) { fileId version uri date }` (GraphQL v2, **sans clé**) |
| **Format récent** | `https://mod-file-manifests.nexusmods.com/<uri>` quand l'`uri` est en `xx/yy/zz/<uuid>` — chemins **et SHA-256** de chaque fichier, empreinte de l'archive et de sa version reconditionnée |
| **Format ancien** | `https://file-metadata.nexusmods.com/file/nexus-files-s3-meta/1303/<modId>/<uri encodée>.json` quand l'`uri` est le nom du fichier stocké — arbre de **chemins seuls**, tailles arrondies (`578.6 kB`, unité non prouvée). Très vieux fichiers : 404 HTML. Lu par l'app depuis A1-T11 plan 2, **seulement** pour « Nettoyer les anciens fichiers » (`includeLegacy`), jamais pendant une mise à jour ; mesure du 2026-09-28 : seule référence de la version installée pour 58 % des mods Nexus du parc (585 sur 1 004) |
| **Rôle** | la mise à jour reconnaît les fichiers qu'un auteur a retirés (identiques à une ancienne version) ; le nettoyage (plan 2) lit aussi l'ancien format |
| **Code** | `StarHubTH/Models/NexusFileManifestFetcher.swift`, `NexusFileManifest.swift`, `NexusRequestBuilder.makeManifestRequest` |
| **Relevé** | `nexus/manifestes-fichiers` dans `check_sources.py` |

Mesuré le 2026-09-27 :

- manifeste Wildroot 1.4.2 (fichier 184199) contre l'archive réelle : 289
  fichiers des deux côtés, **0 empreinte différente** ; l'empreinte de
  l'archive gardée dans `NexusArchives/` est celle du manifeste ;
- sur 60 mods du parc tirés au hasard (761 avec un id Nexus), **version
  installée** : 27 % au format récent, 67 % à l'ancien, 7 % introuvables en
  chaînes (`1.1` contre `1.1.0` — `NexusUpdateChecker.compare` les retrouve) ;
  42 pages sur 60 n'ont aucun fichier récent ;
- ⚠️ **User-Agent** : celui de Python par défaut reçoit 403, celui de l'app
  et de `check_sources.py` 200 ;
- ⚠️ l'`uri` ancienne porte espaces et parenthèses : **l'encoder**. Un `curl`
  non encodé échoue avant connexion (`000`) — pris un moment pour un blocage
  du CDN, c'était le script.

### 2.5 DeepL — traduction de secours

| | |
|---|---|
| **Base** | `https://api-free.deepl.com` (plan gratuit) ou `https://api.deepl.com` |
| **Chemins** | `/v2/translate`, `/v2/usage` |
| **Code** | `Models/DeepLClient.swift`, `Models/DeepLDesktop.swift` |
| **Clé** | Trousseau, et le secours n'envoie rien sans **accord explicite** en plus de la clé |
| **Sonde** | aucune, volontairement — elle consommerait le quota de la clé |

### 2.6 IA locale — Ollama / LM Studio

| | |
|---|---|
| **Contrat** | `POST {base}/v1/chat/completions`, compatible OpenAI |
| **Bases admises** | loopback uniquement (`localhost:11434`, `127.0.0.1:1234`…), validé par `LocalLLMEndpoint.validate` |
| **Code** | `Models/LocalLLMClient.swift`, `Models/LocalLLMEndpoint.swift`, `Models/OllamaCapabilities.swift` |
| **Sur cette machine** | Ollama **0.33.3**, un modèle : `qwen2.5:7b` |
| **Sonde** | aucune — le service ne tourne pas toujours |

### 2.7 GitHub — releases

Deux usages, sans clé :

- `api.github.com/repos/Pathoschild/SMAPI/releases/latest` — l'installateur
  SMAPI (`SmapiInstaller.swift`) télécharge l'archive de la dernière release.
- `api.github.com/repos/AppleBoiy/stardew-thai-translations/releases?per_page=100`
  et `raw.githubusercontent.com/.../main/README.md` — le catalogue et les
  archives du hub thaï (`StarHubTHViewModel`).
- `api.github.com/repos/mrbabilo/StarHubFR/releases/latest` — la détection de
  mise à jour de l'app elle-même (`StarHubTHViewModel.checkForAppRelease`,
  décision en `Models/AppReleaseCheck.swift`). **Le fork, jamais l'upstream** :
  interroger AppleBoiy/StarHubTH proposerait ses releases, pas les nôtres.
  `/releases/latest` exclut déjà drafts et prereleases côté GitHub ; le contrôle
  est limité à une fois toutes les 24 h.

⚠️ Sans jeton, l'API GitHub plafonne à **60 requêtes/heure par IP**. Le script
passe par `gh` quand il est présent (5 000/h).

### 2.8 Steam

`steam://run/413150` pour lancer le jeu, et les fichiers locaux du client Steam
pour le nom et l'avatar du joueur. Pas d'API, pas de sonde.

---

## 3. Code et algorithmes repris

Ce qui n'est pas appelé en marche, mais dont du code vit chez nous. **Le crédit
est permanent, en tête de chaque fichier concerné.**

| Source | Licence | Ce qui a été repris | Où |
|---|---|---|---|
| [**lzxd** 0.2.6/0.2.7](https://codeberg.org/Lonami/lzxd) — Lonami | MIT **ou** Apache-2.0 | **translittération** Swift du décodeur LZX (train de bits, arbres canoniques, fenêtre) | `LzxdDecoder`, `LzxdWindow`, `LzxdTree`, `LzxdBitstream` |
| [**libmspack**](https://github.com/kyz/libmspack) — Stuart Caie | LGPL-2.1 | référence de lecture du format LZX (jamais de code copié) | idem |
| [**StardewXnbHack**](https://github.com/Pathoschild/StardewXnbHack) — Pathoschild | MIT | structure des `.xnb` du jeu | `XnbStringDictionaryReader` |
| [**SMAPI**](https://github.com/pathoschild/SMAPI) — Pathoschild | MIT | format du journal, schéma de manifeste, leniance JSON | `SmapiLogParser`, `SmapiDiagnostics`, `ManifestJSON` |
| **Newtonsoft.Json** (via la DLL du jeu) | MIT | **oracle exécuté**, pas lu : la vraie leniance JSON de SMAPI, mesurée en faisant tourner la DLL sous mono | `I18nLenientParser`, `ConfigJSONTree` |
| [**SMAPILogDoctor.py**](https://github.com/ZeroXPatch/Projects-for-Nexus-Mod) — ZeroXPatch | — | **l'idée** d'un diagnostic de journal SMAPI présenté au joueur | `SmapiDiagnostics` |
| [smapi.io/log](https://smapi.io/log/) | — | le découpage de référence du journal | `SmapiLogParser` |
| [**stardew-i18n-translator**](https://github.com/Nana1873/stardew-i18n-translator) — Nana1873 | — | jetons protégés (3 formes composées reprises), 6 garanties d'écriture | `TranslationTokenCheck`, `TranslationDocument` |
| [**stardew-save-editor**](https://github.com/colecrouter/stardew-save-editor) — colecrouter | — | référence de l'édition de sauvegardes ; **inventaire illustré** (B6) : découpe des planches par famille, tailles de meubles, couleurs de l'étoile de qualité — valeurs relevées dans `src/lib/ui/art/Sprite.svelte.ts` au commit `eecd0c2`, dépôt dit MIT (licence relevée le 2026-12-30) | `SaveManager`, `ItemSpriteRules`, `ItemQuality` |
| [**CJB Item Spawner / Cheats Menu**](https://github.com/CJBok/SDV-Mods) — CJBok | MIT | **règles** de génération d'objets (catégories, objets aromatisés, gros objets) relevées au commit `9bf8e95` ; rien de copié, tout réécrit en Swift | spec `docs/superpowers/specs/2026-12-30-b6-inventaire-illustre-design.md` (sélecteur d'objets neufs, plan 2) |
| **JP Item Spawner** — JP | — | **idées seulement** (présentation en grille et panneau) ; aucune règle ni code repris, licence non relevée | idem |
| **Content Patcher** — `ConfigSchema` | — | le schéma des options de config d'un mod ; les libellés, eux, vivent dans le i18n du pack (`config.<clé>.name`) | `ConfigJSONTree`, `ModConfigSchema` |
| **Content Patcher** — `content.json` (`Load`, `EditData` d'objets, `Include`) | 2.9.x | entrées d'objets et PNG des packs ; jetons simples seulement (mesure D0 2026-12-25) | `ContentPatcherObjects` |
| [**Profiler**](https://github.com/SinZ163/StardewMods/tree/main/Profiler) — SinZ | MIT | minuteurs de trame par postfix sur `DebugTimings.Start/Stop{Draw,Update}Timer`, pauses GC par `EventListener` du runtime .NET (`TimingMetrics.cs`, `GcEventListener.cs`) | `companion/StarHubFR.Probe/` (`FrameTimings.cs`, `GcPauses.cs`, licence dans `LICENSE-THIRD-PARTY.md`) |

⚠️ Le dépôt GitHub de **lzxd** est **archivé** (dernier commit :
« Migrate off GitHub », 2026-02-09) ; la suite est sur **Codeberg**. Les deux
hôtes répondent encore, les crédits en tête des fichiers Swift restent donc
valides — mais c'est Codeberg qu'il faut consulter pour toute divergence future.
Codeberg n'a pas d'API publique stable : cette source se suit **à la main**.

---

## 4. StarHubTH — l'amont

| | |
|---|---|
| **Dépôt** | `AppleBoiy/StarHubTH` |
| **Base commune** | `e38c4eb` (« Update CHANGELOG for version 1.0.9 ») |
| **État** | **figé depuis le 2026-07-27**, non archivé, 0 étoile |
| **Divergence** | **204 commits** présents chez l'amont et absents de chez nous, tous entre le 2026-07-23 et le 2026-07-27, dont **28 `fix:`** |

L'amont a bifurqué vers une **autre application** : réécriture en Swift 6 strict
(`LogStore`, `AppLauncher`, `FilePicker`, `ModInstaller`, `URLDispatcher`),
outillage XCUITest de capture d'écran, publication automatique sur Nexus. Notre
fork a gardé le monolithe et a évolué ailleurs. « Intégrer » l'amont veut donc
dire reprendre des **idées et des correctifs**, jamais des commits.

**Deux correctifs amont vérifiés le 2026-09-04**, les seuls qui touchent des
sous-systèmes que nous avons toujours :

- `6306958` *SmapiLogParser silently found zero updates against real SMAPI logs*
  — une ligne vide juste après « You can update N mods: » terminait le bloc.
  **Déjà intégré chez nous**, et `SmapiLogParser.swift:148-154` crédite le
  commit amont.
- `f488efe` *BBCode list parsing for `[list=1]`, `[list=a]`, `[li]`, headings*
  — **dépassé** : notre `DescriptionBlockParser` gère `[list…]` avec attributs,
  `[*]`, `[li]`, les titres par `[size]`/`[heading]` et l'imbrication, avec un
  vrai type `.list(items:ordered:)` là où l'amont produisait du texte à tirets.

Voir aussi la mémoire `audit-fix-commits-by-message-not-title` : **16 des
20 correctifs amont examinés avaient été écartés sur leur seul titre**, dont
deux qui valaient instruction. Ne pas trier ces 204 commits sur leur libellé.

---

## 5. Concurrents observés

| Projet | Nature | Ce qu'on en a tiré |
|---|---|---|
| [**Stardrop**](https://github.com/Floogen/Stardrop) — Floogen | C# / Avalonia, 269 ★, **très actif** | `docs/audit-stardrop.md` (2026-07-31) : smapi.io en direct plutôt que le dump, configs par profil, notes, `UpdateCautionMessage`. **Ne pas porter** SimpleObscure ni les jonctions de dossiers |
| [**JuniGrid**](https://www.nexusmods.com/stardewvalley/mods/53227) — MLD210 ([source](https://github.com/MLD-yu/JuniGrid)) | C# + interface WebView2, Windows seul, EN/ZH ; dépôt créé le 2026-09-02, v1.2.4 sur Nexus le 2026-10-01, 3 ★, **très actif** ; **GPL-3.0 depuis le 2026-10-21** : idées relevables, code non repris | [`audit-junigrid.md`](audit-junigrid.md) (2026-10-01) : **OAuth Nexus exigé pour une app publique** (politique API), reprise des téléchargements, étiquette neutre pour un remplacement déjà fait. **Ne pas porter** la réécriture du `Version` des manifestes ni le « zip présent = installé » |
| [**Stardrop - Native MacOS**](https://www.nexusmods.com/stardewvalley/mods/53356) — kautsaralbaa ([source](https://github.com/kxgcayh/Stardrop-NativeMac)) | port macOS natif de Stardrop en Swift 6/SwiftUI (`StardropMac/` dans le fork, sans .NET, Silicon + Intel) ; v1.11.0 paru sur Nexus et GitHub le 2026-10-04, **très actif** | **le concurrent sur notre créneau exact** (gestionnaire natif macOS) : profils, séparateurs, lancement SMAPI, clé API Nexus, éditeur de config, gestion `nxm://`, suppression à la corbeille. ⚠️ Dépôt sous **GPL-3.0** (héritée du parent Floogen/Stardrop) quand la page Nexus revendique « MIT » : ses idées se relèvent, son code ne se reprend pas sans trancher la licence. [Audité le 2026-10-04](audit-stardrop-nativemac.md) : réécriture SwiftUI d'un jour (~5 600 lignes, zéro test/signature), plus pauvre que son parent ; 4 idées prises (A1-T12, A3-T8, I-T20, I-T21) ; menace principale = la marque Stardrop et la migration en un clic de sa base C#. |
| [**StarHub**](https://github.com/JordanQD/StarHub) — JordanQD | **fork de StarHubFR lui-même** (parent `mrbabilo/StarHubFR`, issue #9 — refonte HIG, réponse du 2026-12-27 : PR ciblées demandées), **MIT** (copyright AppleBoiy conservé ; tout code repris garde la notice MIT) | audité en lecture seule le 2026-12-27 : source renommée `StarHub/`, projet Xcode, `Localizable.xcstrings` — **aucun commit portable tel quel**. Ce qu'on en tire = des idées et des vues SwiftUI reprises sous licence MIT : tables natives (sauvegardes, quarantaine, profils), toast d'installation, éditeur de config en `Form` groupé (les trois demandés en PR), idées inscrites **G-T4, G-T5, B7-T1** (`docs/ROADMAP.md`). **Ne jamais reprendre** : son réseau GraphQL Nexus hors `NexusRequestBuilder` — `fetchDetail`/`fetchRecommendations` (`NexusModDetailV2.swift:151,234` du fork) appellent v2/graphql en `URLRequest` brut, sans clé ni porte 429. Relevé : `fork/JordanQD` |
| [**ModTRANS**](https://www.nexusmods.com/stardewvalley/mods/53388) — auteur non relevé au passage du jour | traducteur de mods par IA **externe** (Windows seul, `.exe` autonome) : OpenRouter cloud, `i18n` + texte codé en dur de `content.json` + `manifest.json`, « AI Judge » ×2, auto-déploiement dans `Mods/` ; v1 du 2026-10-04, 0 endossement | [`audit-modtrans.md`](audit-modtrans.md) (2026-10-04) : concurrent indirect de l'axe C — cloud d'abord contre IA locale, juges LLM contre jetons vérifiés. **Rien à porter** : leur file des lignes refusées existe déjà chez nous (`.blocked(mismatches)`), leur centre (`content.json` en dur) = notre C3-T2 pesé et non engagé. **Ne pas porter** : clé API en clair, injection sans grammaire de jetons, traduction du manifeste |
| [**Morning Dew**](https://www.nexusmods.com/stardewvalley/mods/53612) — Nesryn Rose Juincy | gestionnaire **Windows seul** (WPF, .NET 8, `.exe` autonome de 66 Mo, sans dépôt ni licence déclarée) : bascule par préfixe point, lancement SMAPI, lecture du journal, mises à jour smapi.io + Nexus v1, jeux de mods, nettoyage en quarantaine ; v1.6.2 parue le 2026-10-08 | [`audit-morningdew.md`](audit-morningdew.md) (2026-10-09, décompilé, rien exécuté) : concurrent indirect, en dessous de nous sur tous les axes. **Idée à peser** : bascule groupée transactionnelle (retour automatique du lot au premier échec). **Ne pas porter** : conflits `Load` sans `Priority` (2 fausses erreurs sur 2, rejouées sur le parc), lecture JSON stricte et sensible à la casse avec échecs muets (25 fichiers), clé Nexus en clair |
| [**StardewOptimizer**](https://www.nexusmods.com/stardewvalley/mods/53663) — baiyu (page : dcbnmkdshjbnfas) | mod SMAPI de performances (`baiyu.StardewOptimizer` 1.0.0) : 14 modules sous un hub (budget de 25 % du temps d'image), auto-désactivation par UniqueID sur 9 mods connus ; publié le 2026-10-09, `UpdateKeys` vide | [`audit-stardewoptimizer.md`](audit-stardewoptimizer.md) (2026-10-09, décompilé, rien exécuté, en pause sur le parc) : aucun réseau ni chargement dynamique, Windows seul gardé. **Faux** : « risqué désactivé par défaut » — 6 modules sur 14 actifs, dont un GC complet bloquant et un frein sur les internes d'Automate. Recoupe A5-T7 sur `NPC.update` (module désactivé par défaut). Reprise de code d'autres auteurs **non établie** |
| [**Internationalization**](https://www.nexusmods.com/stardewvalley/mods/21317) — bcmpinc ([source](https://github.com/bcmpinc/StardewHack)) | éditeur de traductions i18n **en jeu** (`bcmpinc.Internationalization`) : serveur web local + navigateur, couverture rouge/jaune/vert, aperçu vivant par réflexion dans SMAPI ; né 2024-03, actif (14 commits 2026), 55 endossements. ⚠️ **LGPL-3.0** : idées relevables, code non repris sans trancher | [`audit-internationalization.md`](audit-internationalization.md) (2026-10-04) : complément en jeu de notre axe C. **Idée candidate** : greffe sur octets bruts à la sauvegarde (commentaires et format d'origine préservés — notre `OrderedJSONWriter` perd les commentaires). **Ne pas porter** : `OpenWrite` sans troncature, backup mono-génération silencieux dans le dossier du mod ; `UpdateKeys: Nexus:0` cassé chez eux — alertes SMAPI en jeu muettes, mais smapi.io résout par `UniqueID` (0.8.0 au relevé) |
| [**Nexus Mods App**](https://nexus-mods.github.io/NexusMods.App/developers/) | officiel, Rust/C# | documentation du protocole `nxm://` et des collections |
| [node-nexus-api](https://github.com/Nexus-Mods/node-nexus-api) | client officiel Node | forme des réponses de l'API v1 |
| [**hotkey hub**](https://www.nexusmods.com/stardewvalley/mods/53820) — tangsuanz | mod SMAPI en jeu (`tangsuan.Hotkeys` 0.1.0, paru le 2026-10-13, `UpdateKeys` vide, dépend de StardewUI 0.6.1+) | panneau des raccourcis de tous les mods installés, cherchable, un clic les déclenche (`Helper.Input.Press`) — recouvre l'axe C4 comme Keybind Radar. Décompilé le 2026-10-14 (5 467 lignes, en pause sur le parc, DLL identique au manifeste Nexus par SHA-256) : ni réseau ni Harmony, n'écrit que sa propre config ; **parcourt tout `Mods/` sur disque** (dossiers pointés exclus) et parse chaque `config.json` au `SaveLoaded`, sur le fil du jeu — un coût de chargement que la sonde attribuera ; rechargement à chaud StardewUI laissé actif ; réflexion sur les internes de GMCM (`ConfigManager`), gardée. **Mis à jour le 2026-10-24** (version Nexus « 1 », page relue le 2026-11-02) : l'auteur demande StardewUI Continued (Nexus 43861, même UniqueID que l'original, dit bogué) à la place de StardewUI ; depuis, smapi.io ne rend plus de version pour la clé `Nexus:53820` — nouvelle version non décompilée. Relevé : `mod/hotkey-hub` |
| [**Keybind Radar**](https://www.nexusmods.com/stardewvalley/mods/52710) — Wooa | mod SMAPI en jeu (`wooa.KeybindRadar`), 2026-09-22 | radar de raccourcis & conflits — recouvre l'axe C4. Décompilé : [`audit-keybind-radar-savesaver.md`](audit-keybind-radar-savesaver.md) — notre `KeybindScanner` est plus riche (118 raccourcis sans indice de nom que son heuristique rate) |
| [**Keybind Sheet**](https://www.nexusmods.com/stardewvalley/mods/54867) — bao7221 | mod SMAPI en jeu (`bao7221.KeybindSheet` 1.0.1, paru et mis à jour le 2026-10-31, MIT sans dépôt public), EN/ZH, GMCM optionnel | troisième panneau de raccourcis après Keybind Radar et hotkey hub — recouvre l'axe C4. **Décompilé le 2026-11-02** ([`audit-keybind-mods-2026-11-02.md`](audit-keybind-mods-2026-11-02.md), en pause sur le parc) : lit les JSON de tous les mods sur disque, dossiers en pause compris, et reconnaît un raccourci par sa valeur (le nom ne fait que classer) ; 26 contrôles vanilla et non 27 ; conflits sur la chaîne entière, sans contexte. Ni Harmony ni écriture hors de son dossier ; analyse synchrone à chaque ouverture. **Données non régénérables dans un fichier livré** : les notes saisies en jeu sont réécrites dans `assets/catalog.json` (classe §6, remplacé à la mise à jour). Régénérables à sa racine : `translation.cache.json`, `catalog.pack.json`, `catalog.pending.json`, `keybinds.csv`, `catalog.json.bak`. Clés d'API de traduction (DeepL, Google, OpenAI, DeepSeek) **en clair** dans son `config.json`. Relevé : `mod/keybind-sheet` |
| [**MLD's Keybind**](https://www.nexusmods.com/stardewvalley/mods/54946) — MLD210 (auteur de JuniGrid, plus haut) | mod SMAPI en jeu (`YuGe.KeybindAtlas` 0.2.0, DLL `KeybindAtlas.dll`, paru le 2026-11-02, `UpdateKeys` vide, sans licence ni dépôt), EN/ZH, GMCM non déclaré mais seule source des raccourcis de mods | le seul des panneaux observés qui **réécrit** les raccourcis (vanilla dans `default_options`, mods par les options GMCM puis le `Save` du mod) — recouvre la saisie de C4 côté jeu. **Décompilé le 2026-11-02** ([`audit-keybind-mods-2026-11-02.md`](audit-keybind-mods-2026-11-02.md)) : réflexion sur les internes de GMCM sans contrôle de version (noms présents dans GMCM 1.16.0) ; dès le premier F9, l'apprentissage des défauts peut appeler `Reset` puis `Save` d'un autre mod, contrairement au README ; une capture remplace toute une `KeybindList` par une seule combinaison (manette perdue) ; conflits sur la seule dernière touche. La copie jetable de la classe de config n'est que la première stratégie : son repli remet le mod entier à ses défauts. Idée à peser : les changements en attente (Annuler, Tout jeter, Appliquer). Relevé : `mod/mld-keybind` |
| [**Taum's Inventory Hotkeys**](https://www.nexusmods.com/stardewvalley/mods/54533) — Taum (envoi : glover3175) | mod SMAPI en jeu (`Taum.InventoryHotkeys` 1.0.3, **sans `UpdateKeys`** ; fichiers Nexus « 6 », « 7 », « 9 », dont deux DLL sous 1.0.3), GMCM **requis**, SMAPI 4.5.2+ ; étiqueté « AI Media » | autre sens du problème : non pas lister les raccourcis mais les **rejouer** depuis l'inventaire (jusqu'à 40 boutons par profil) — même mécanique que hotkey hub. **Décompilé le 2026-11-02** ([`audit-keybind-mods-2026-11-02.md`](audit-keybind-mods-2026-11-02.md)) : ne trie ni ne range rien, chaque bouton ferme le menu et simule les touches d'un autre mod. Son `config.json` copie les boutons du profil actif : `Tabs[].Keybinds` porte les touches **des autres mods**, que notre scanner prend pour les siennes (écartées comme catalogue au-delà de 8, fausses collisions à 8 ou moins). **Profils** dans `profiles/hotkeys-profile-N.json` de son dossier, réécrits en place par le mod, l'archive en livre des exemples aux mêmes chemins : le tri A1-T11 les a gardés aux deux dernières mises à jour (mesuré) ; seule une installation sans référence d'auteur les remplacerait. Incompatible avec Lookup Anything selon l'auteur. Relevé : `mod/taums-inventory-hotkeys` |
| [**Global Settings**](https://www.nexusmods.com/stardewvalley/mods/55454) — Yousv | mod SMAPI en jeu (`yousv.GlobalSettings` 1.0.0, paru le 2026-11-14), sans GMCM | refait le menu Options du jeu : recherche dans tous les onglets, réglages globaux partagés entre parties avec exclusions par save, rebinding des contrôles vanilla avec alertes de conflit en direct (exact et partiel), tweaks expérimentaux derrière un avertissement unique. **Même terrain que GCSR** (`FawazT.GlobalConfigSettingsRewrite`, Nexus 33653) déjà actif sur le parc — les deux n'ont jamais tourné ensemble : le parc le garde **en pause** (`.GlobalSettings`). Sans GMCM ni convention `config.*`, ses options échappent à la sonde D4-T7 comme à l'éditeur. Décompilé le jour de l'inscription — note datée ci-dessous. Relevé : `mod/global-settings` |
| [**Mod Profiles**](https://www.nexusmods.com/stardewvalley/mods/55509) — Cielestia (« Stardew Valley Mod Profile Manager » dans son manifeste) | mod SMAPI en jeu (`ModProfileManager` 1.0.0 — **UniqueID sans namespace**, `UpdateKeys` vide ; paru le 2026-11-14), GMCM requis | gestionnaire de profils **dans le jeu** : profils créés depuis le dossier `Mods/`, import de dossiers existants, bascule au redémarrage avec **sauvegarde du dossier Mods actif avant switch** — la manipulation de dossiers entiers que notre préfixe point évite (bascule par renommage atomique même-parent, retour arrière par l'état d'origine, jamais un backup déplacé). Lien Nexus déduit (auteur, sujet, date) ; smapi.io ne le couvre pas encore au relevé du 2026-11-18 — état relevé, pas alerte. En pause sur le parc (`.ModProfileManager`). Décompilé le jour de l'inscription — note datée ci-dessous. Relevé : `mod/profile-manager` |
| [**Translation Hub**](https://www.nexusmods.com/stardewvalley/mods/55410) — Hazel (4Moonnnn sur Nexus) | mod SMAPI en jeu (`Hazel.TranslationHub` 0.6.1 + pack compagnon `Hazel.TranslationHub.Data`, parus le 2026-11-12), étiqueté « AI-Generated Content », GMCM optionnel, 12 langues d'interface | **concurrent direct de l'axe C** : un dossier de traduction i18n déposé dans `Mods/TranslationHub/Inbox` est rattaché au bon mod automatiquement — `UniqueID` du manifeste → nom de dossier nettoyé (numéros Nexus et « Translation » ignorés) → **comparaison des clés avec chaque mod installé** — puis fusionné **en mémoire**, sans toucher aux fichiers du mod : survit aux mises à jour. Les lignes dont les jetons `{{…}}` divergent sont sautées ; deux traductions actives d'un même mod sont mises en pause ensemble ; commandes console `th_status`/`th_list`/`th_reload`/`th_import`. **Idées à peser** : la correspondance hors Nexus par clés (notre recherche d'identité interroge Nexus), la double-activation suspendue. En pause sur le parc (`.TranslationHub`, `.TranslationHubData`). Décompilé le jour de l'inscription — note datée ci-dessous. Relevé : `mod/translation-hub` |
| [**Valley Keepsake**](https://www.nexusmods.com/stardewvalley/mods/56037) — NatrollEXE (dépôt [SheilaEXE/Valley-Keepsake](https://github.com/SheilaEXE/Valley-Keepsake), sans licence) | **outil Windows autonome** (WinForms, .NET auto-contenu : exécutable unique de 116 Mo, pas un mod SMAPI ; `TradutorModsStardew` dans son assembly), 1.0.0 paru le 2026-11-25, interface pt-BR/en : bibliothèque miroir des **traductions i18n** hors `Mods/` (fichiers par locale, dossiers par locale, cartes de textes `content.<locale>.json`, dialogues), appariement vers les mods installés par **score** (chemin 250, nom 100, dernier segment d'UniqueID 92, jetons ≤ 65 ; « sûr » si ≥ 90 et avance ≥ 15), écrasement impossible (« déjà traduit » avant toute écriture), application avec sauvegarde puis retour arrière rejoué en sens inverse, **cartes de textes** qui échouent proprement si l'original a changé, et sauvegarde/restauration de `config.json` par `UniqueID` (la restauration sauve d'abord la config courante en daté) ; mises à jour par l'API GitHub du dépôt, aucun appel smapi.io ni Nexus | [décompilé le 2026-11-26](~/Outils/analyses/valleykeepsake-1.0.0/mecaniques.md) (extraction des assemblages du multi-exe par découpe PE, `ilspycmd`, rien exécuté) : idées à peser — score d'appariement avec seuil d'écart, garde anti-écrasement, config « sauve d'abord » ; il scanne `Mods/` **dossiers pointés compris**, donc proposera des traductions pour nos mods en pause. Pas sur le parc. Relevé : `mod/valley-keepsake`, `mod/valley-keepsake-src` |
| [**SaveSaver**](https://www.nexusmods.com/stardewvalley/mods/52709) — Sky | mod SMAPI en jeu (`Sky.SaveSaver`), 2026-09-22 | sanitation de sauvegardes au chargement (types orphelins, ErrorItems). Décompilé : même audit — ses backups vivent **dans son dossier de mod** (classe §6, et non régénérables) |
| [**MoonValley**](https://github.com/Vargking/MoonValley) — Vargking (月谷) | gestionnaire **Windows seul** (WinUI 3, .NET 10, x64), distribution GitHub seulement (release `Windows-x64` du 2026-11-24, un seul commit au relevé du 2026-11-26) : bibliothèque de mods **hors `Mods/`** (import ZIP/7z/RAR avec prévisualisation des packs, profils, versions multiples), **éditeur visuel de sauvegardes** (carte de ferme, objets, relations, champs XML avancés, backup avant écriture) et atelier de mods **sans code** (`.mvproject`, ZIP lisible par tout joueur SMAPI 4.5.2+, jeu 1.6.14+) ; contact QQ, **aucune licence déclarée** — idées relevables, code non repris | inscrit au cliquet le 2026-11-26 (`MoonValley`), rien tiré de lui encore ; recouvre notre `SaveManager` (édition de sauvegardes déjà chez nous : `updateSave`, conjoint, doublons) mais y ajoute l'**édition de carte** par objets posés — à confronter à `docs/DOMAINE.md` |
| [**Key List**](https://www.nexusmods.com/stardewvalley/mods/56754) — toantraned (« Key List - Quickly look up keyboard shortcuts ») | mod SMAPI en jeu, 1.1.0, paru le 2026-12-10 ; **absent du parc** (UniqueID non relevé) ; aucun journal publié | cinquième panneau de raccourcis observé après Keybind Radar, hotkey hub, Keybind Sheet et MLD's Keybind — recouvre l'axe C4 : raccourcis vanilla et des mods installés, description, mod d'origine, recherche et filtre, détection des doublons. Sa page prévient que la découverte dépend de ce que chaque mod expose. **Page seule lue** à l'inscription, non décompilé : rien à en tirer avant une lecture de la DLL. Relevé : `mod/key-list` |
| [**Yet Another Mod Menu**](https://www.nexusmods.com/stardewvalley/mods/56735) — Creeperkatze | mod SMAPI en jeu (`Creeperkatze.YetAnotherModMenu` 1.2.0, paru le 2026-12-10, mis à jour le 2026-12-13 ; `UpdateKeys` Nexus et CurseForge, GMCM optionnel ; étiqueté « AI Assisted ») | liste des mods installés **dans le jeu** : détails et liens de chaque mod, configuration, mises à jour disponibles — recouvre notre liste de mods et l'axe C4 côté jeu. D'après son journal : tri par nom, auteur ou date d'installation, **groupement des mods par dossier**, distinction mods C# / packs avec leur framework hôte, et **icônes de mods téléchargées puis gardées** (revérifiées une fois par semaine) — donc du réseau et des écritures, aux endroits que seule la DLL dira. En pause sur le parc (`.Yet Another Mod Menu`, posé le 2026-12-13). Non décompilé. Relevé : `mod/yet-another-mod-menu` |
| [**Stardew G-Core**](https://www.nexusmods.com/stardewvalley/mods/56699) — K4rthus (dépôt [Karthus3560/stardew-g-core](https://github.com/Karthus3560/stardew-g-core), sans licence) | mod SMAPI en jeu (`K4rthus.StardewGCore` 1.5.0, paru le 2026-12-09, mis à jour le 2026-12-13 ; `UpdateKeys` Nexus et GitHub), boîte à outils derrière F7 ; mods compagnons G Squad (Nexus 56913) et Outfit Perks (Nexus 56718) | triche, aides de ferme et de pêche, téléports, listes de progression. D'après son journal 1.5.0 : **générateur d'objets** (variantes aromatisées, sorties de machines), page Machines, **recherche d'un objet dans tous les coffres** et tri des coffres — à côté de notre catalogue d'objets et de notre lecture des coffres (B6), sans rapport avec eux. Même terrain que Control Panel (actif sur le parc) et CJB Cheats Menu (en pause). En pause sur le parc (`.StardewGCore`, posé le 2026-12-13). Dépôt créé le 2026-12-04, dernière release `g-core-1.2.0` : en retard sur Nexus. Non décompilé. Relevé : `mod/stardew-g-core` |
| Divers (RWELabs, thimadera, Zamiell, awesomestardew…) | — | inventaire de l'écosystème, cités dans `docs/audit-gestionnaires.md` |

### Trois mods de la deuxième semaine de décembre, inscrits aux sondes *(2026-12-13)*

Inscrits à la demande de l'auteur sur leurs pages Nexus : Key List (56754),
Yet Another Mod Menu (56735) et Stardew G-Core (56699), parus du 9 au 10
décembre. Les deux derniers sont **sur le parc, en pause**, posés le jour même
(`.Yet Another Mod Menu`, `.StardewGCore` — manifestes lus sur le disque) ;
Key List n'y est pas, son UniqueID n'est pas relevé. Translation Hub (55410),
cité dans la même liste, était déjà suivi depuis le 2026-11-18.

**Contrairement aux trois du 18 novembre, rien n'est décompilé.** Les lignes
du tableau ci-dessus disent ce que leurs pages, leurs manifestes et leurs
journaux Nexus annoncent, pas ce que leurs DLL font. À établir à la première
lecture : où Yet Another Mod Menu prend ses icônes et ses mises à jour, et ce
qu'il écrit hors de son dossier ; ce que G-Core écrit dans une partie (objets
créés, machines finies, coffres triés). smapi.io résout déjà les trois versions
(1.1.0, 1.2.0, 1.5.0), identiques à Nexus. Key List n'a publié aucun journal ;
les journaux des deux autres sont lus jusqu'à 1.2.0 et 1.5.0.

### Trois mods parus la même semaine, inscrits aux sondes et décompilés *(2026-11-18)*

Global Settings (Nexus 55454), Mod Profiles (Nexus 55509) et Translation Hub
(Nexus 55410) sont parus à trois jours d'écart (12–14 novembre 2026) et sont
**installés sur le parc, en pause** (`.GlobalSettings`, `.ModProfileManager`,
`.TranslationHub` + `.TranslationHubData` — manifestes lus sur le disque le
jour de l'inscription). Les trois DLL ont été **décompilées le jour même**
(copies hors dépôt dans `~/Outils/analyses/*-smapi/`, `ilspycmd`, rien
exécuté ; notes de mécaniques à côté de chaque copie). Tant qu'ils sont en
pause, aucune mesure ni aucun verdict de l'app ne les voit. Résultats :

| Mod | Surface dangereuse | Mécaniques et verdict |
|---|---|---|
| Global Settings 1.0.0 | **aucune** : réseau, processus, chargement de code, suppressions — zéro ; écritures limitées à son `config.json` | 14 patchs Harmony **vanilla seulement** (Game1, TitleMenu, LoadGameMenu, Utility). Les réglages globaux vivent dans son `config.json` (amorcé depuis les options courantes au premier lancement) et sont **recopiés en continu dans `Game1.options`** (~32 ticks), sauf save exclue ou menu Options ouvert ; audio appliqué dès le titre. Lit les dossiers de saves **en lecture seule** (désérialisation partielle du joueur) pour les exclusions. Touches : rebinding vanilla + conflits **exact/partiel entre ses propres rangées**, modificateur seul non heurtant. **Ne jamais activer en même temps que GCSR** (actif sur le parc) : les deux réécrivent `Game1.options` |
| Mod Profiles 1.0.0 | **processus** : deux lancements `powershell.exe` en dur ; **écrit deux scripts `.ps1` dans le dossier du jeu à chaque lancement** (contenu fixe) ; **aucun réseau**, pas de Harmony | La bascule (« Prepare Switch », bouton GMCM) génère et lance un script qui attend la fin des processus du jeu, **copie tout `Mods/` en backup horodaté** (à côté de `Mods/`, donc dans le bundle sur macOS), puis **supprime l'intégralité du contenu de `Mods/`** — **dossiers pointés compris** — et recopie le profil, se réinstallant depuis TEMP si besoin. Aucun retour arrière automatisé ; backup en copie (double l'espace). Sur macOS la bascule échoue proprement (`powershell.exe` absent, message au journal) mais les effets d'entrée sont réels : scripts écrits dans le bundle et **copie complète du parc dans `ModProfiles/Default`** au premier lancement. **Rester en pause, déconseillé sur mac** — et c'est le contraste le plus net avec notre renommage atomique même-parent |
| Translation Hub 0.6.1 | **aucune** : réseau, processus — zéro ; écritures **atomiques** (étape + renommage) confinées à **trois racines approuvées**, chemins résolus hors racines refusés (même méfiance anti-symlink que notre §4.9) | Les traductions vivent dans le **pack compagnon** `TranslationHubData/Translations/` (nom canonique = id Nexus de la traduction + cible nettoyée + id Nexus cible ; `pack.json` porte la **preuve du lien** parmi cinq niveaux : manifeste, confirmation GMCM, identifiant exact, nom+clés, empreinte de clés) — la mise à jour du mod n'efface pas les traductions. La fusion se fait par un **postfixe Harmony priorité 0 sur l'interne SMAPI qui lit les i18n** : signature vérifiée à l'accroche (échec propre = inertie, même classe de couplage que nos accroches de sonde, méthode différente — cohabitation sans collision), dictionnaire recopié, superposition activée, **rendu à SMAPI** : jamais le disque. Une clé n'entre que si l'**ensemble de ses jetons `{{…}}`** (casse et ordre indifférents) égale celui de l'original — sinon rejetée et comptée ; compteurs par locale (appliquées/rejetées/manquantes). **Deux packs sur une même cible+locale = tous suspendus** jusqu'à dédoublonnage. Idées inscrites en **C7-T1 à C7-T3** (`docs/ROADMAP.md`) : la preuve du lien hors Nexus par empreinte de clés, la suspension par double activation, les compteurs par locale — **C7-T1 livrée le 2026-11-19** |

Rien de bloquant en pause : le parc ne les voit pas, et aucune des trois DLL
ne touche aux fichiers que l'app lit ou écrit (Translation Hub ne fusionne
que ses propres packs en mémoire ; Mod Profiles ne s'exécute pas hors
Windows pour la bascule ; Global Settings n'écrit que chez lui).

### Relevé du 2026-11-18 — huit écarts, le parc rattrapé

`check_sources.py` : 8 sources bougées. Journaux lus par `--fetch-changelogs`,
notes de release et commits lus par l'API GitHub. Entre le relevé du 2026-11-11
et celui-ci, **le parc a été mis à jour par l'app de bout en bout** :
UltraSmooth 2.9.2, PureBinarySave 2.0.6 et Modern Config Menu 2.4.3 y sont
**actifs**, Radiance 2.4.9 en pause — les quatre écarts de version reflètent
cet état, pas une avance de Nexus. Les trois mods inscrits le matin même sont
décompilés (section au-dessus). Rien exécuté. Les deltas UltraSmooth 2.8.4 →
2.9.2 et PureBinarySave 1.0.10 → 2.0.6 sont **à décompiler depuis le parc**
(où les DLL neuves sont déjà posées) — jusqu'alors, verdicts ci-dessous portés
par les seuls journaux.

| Source | Écart | Décision |
|---|---|---|
| `mod/ultrasmooth` | 2.8.4 → **2.9.2** (parc déjà à jour, actif) | journaux lus de 2.8.5 à 2.9.2. **`us_trace` s'enrichit (2.8.10)** : chaque pic > 25 ms emporte désormais un découpage `Update / Draw / Present+externe / GC (Gen0–Gen2)` — le format que D2-T2 doit lire gagne des champs, son parseur devra les accepter. **2.9.0 : filtrage d'assets et de conditions Content Patcher « zéro allocation »** — nouveau terrain CP interne chez eux, donc **catalogue A5-T7 à remesurer sur la 2.9.2** (méthodes possiblement communes avec Stardropium, dont le module CP est voisin) ; la ligne `us_frameworks` dit les skips de pré-filtre. 2.8.8–2.9.1 : compat pures (Fast Animations à 144+ FPS, graines Cornucopia chez Pierre, Clear Glasses/SpriteMaster, GPU hors focus) ; l'étalement des lieux (`LocationTimeSlicing`, X139) reste au menu de leurs correctifs. **À décompiler** |
| ↳ X139 | pas de changement annoncé | l'option d'étalement est toujours là (un correctif 2.8.x l'empêche d'être éteinte par une copie de config) : la capture de confirmation demandée par X139 reste de mise |
| `mod/pure-binary-save` | 1.0.10 → **2.0.6**, saut de version majeure (parc déjà à jour, **actif**) | journaux lus de 2.0.1 à 2.0.6 — **la série rejoint directement X138** : la **2.0.4** pose un suivi de synchro (`.bin.sync`) — un XML **restauré ou modifié hors du mod** invalide désormais le cache binaire et re-migre proprement **sans écraser le XML restauré** ; la 2.0.5 ajoute des contrôles d'intégrité du Centre communautaire et du Musée avec sauvegarde automatique en cas de perte, et la 2.0.1 un repli du menu de chargement vers le XML vanilla pour une partie touchée hors du mod. Si la garde tient en décompilation, **le scénario X138 (écriture de l'app écrasée par le `.bin` périmé) est traité en amont** — l'alerte de l'app resterait comme filet, à re-trancher après lecture de la DLL. **2.0.2 protège `spacecore-serialization.json`** d'un écrasement par le backup XML en tâche de fond (SpaceCore est actif sur le parc) ; **2.0.3 passe la priorité de chargement des caches d'`Exclusive` à `Low`** — les assets de packs CP (East Scarp cité) ne rentrent plus en conflit SMAPI ; 2.0.6 : support Android et préchargements coupés là-bas. **À décompiler en priorité** |
| `mod/radiance` | 2.4.7 → **2.4.9** (parc déjà à jour, en pause) | journaux lus : correctifs de rendu purs — reflets manquants avec Vibrant Pastoral et Elle's Town Buildings, pluie CPU 1,8 → 0,2 ms par image, zoom extrême (il s'efface au-delà d'une borne), mines/Écran du nombre d'étage Android. Aucune nouvelle surface diagnostique : `radiance_report` inchangé côté journal ; remesure du catalogue au prochain passage seulement |
| `mod/modern-config-menu` | 2.4.1 → **2.4.3** (parc déjà à jour, actif) | journaux lus : rendu des polices uniquement — flou retiré (filtre de glyphe supprimé, rasterisation 1:1) puis netteté à 4K et échelle d'UI > 150 %, pixel look conservé à 100 % avec `UseVanillaFont`. Aucune clé `config.*` neuve annoncée, convention intacte ; les captures i18n de la sonde seront à rejouer à l'occasion |
| `smapi/blacklist` | 21 → **22 mods** | croisé au parc le jour même : **0 correspondance** sur les 22 identifiants (1 116+ manifestes, casse ignorée). Les campagnes connues s'épaississent — `StardewLabs.*` en compte désormais 5, et `Liar.*` porte **trois orthographes du même piège** (`TheHollowHarvest`, `Hollow Harvest`, `HollowHarwest`) : le croisement insensible à la casse et exact sur l'`UniqueID` reste le bon calibre. Les entrées à empreinte seule restent non vérifiables depuis l'app — comptées et dites au journal, comme X116 le prévoit |
| `JuniGrid` | v1.3.2 → **v1.3.5** (v1.3.3 et v1.3.4 le même jour), commits au 2026-11-17 | notes lues (GPL-3.0 : idées seulement). **Leur correctif 1.3.5 rejoint notre piège §4.9** : leur chemin de saves ne résolvait pas les liens symboliques (`%APPDATA%` déplacé par `mklink /D` vers un autre volume) — trois renommages ratés puis une copie trans-volumes de 27 s par save ; ils résoluent désormais le chemin réel segment par segment et choisissent le volume sur cette vérité. Le reste : icônes de catégories personnalisées, corrections de glisser-déposer et de catégories perdues, journal aligné sur le ton SMAPI. Rien à prendre |
| `save-editor` | `ecf6f27` → `74a6e44`, ~20 commits | la V2 continue : **modèles de parties typés générés depuis XnbHack** (sous-module épinglé, assets d'éditeur régénérés), générateur de schéma d'effets depuis un catalogue JSON, migration SvelteKit 3, outil dédié de dépaquetage. Notre glossaire vient déjà de XnbHack (`XnbStringDictionaryReader`) : même source, démarche parallèle — rien à reprendre |
| `fork/StarHubFR` | v1.73.1 → **v1.74.1**, commits au 2026-11-18 | nos propres publications et commits (surveillance des sources, inscription puis décompilation des trois mods neufs) |
| `mod/global-settings` | journal jamais lu | aucun journal publié pour la 1.0.0 |
| `mod/translation-hub` | journal jamais lu | aucun journal publié pour la 0.6.1 |

**À suivre de près** : ~~la garde `.bin.sync` de PureBinarySave 2.0.6 (X138) et
l'extension d'`us_trace` (D2-T2) — les deux se tranchent par décompilation des
DLL déjà posées sur le parc, pas par le journal seul.~~ **Tranché le jour
même**, décompilation faite : la garde est réelle et stricte (voir
[`audit-ultrasmooth-2.9.2.md`](audit-ultrasmooth-2.9.2.md)) — le scénario
X138 est traité en amont, l'alerte de l'app reste posée comme filet jusqu'à
validation en jeu ; `us_trace` gagne un quatrième type de pic
(`10-Minute In-Game Clock Tick`) et le `Details` du pic de rendu porte le
découpage Update/Draw/Present/GC — à accepter par le parseur D2 quand le
chantier D2 rouvrira. Catalogue A5-T7 remesuré : aucune paire ne change,
versions passées à 2.9.2 / 2.4.9 dans `PerformanceOverlap.swift`.

### Relevé du 2026-11-26 — sept écarts, deux concurrents inscrits

Relevé lancé à la demande de l'auteur, huit jours après celui du 18 novembre.
Journaux lus par `--fetch-changelogs` (notes de release des dépôts par l'API
GitHub). Deux sources inscrites le jour même à leur état courant, sans écart :
`MoonValley` (gestionnaire concurrent Windows, §5) et `mod/valley-keepsake` +
`mod/valley-keepsake-src` (outil de traductions décompilé le jour même, §5).

| Source | Écart | Décision |
|---|---|---|
| `fork/StarHubFR` | dernier commit poussé 5bbbed4 → d0806d3 (nos C7-T2 du 2026-11-19) | nous-mêmes ; `--update` |
| `JuniGrid` | v1.3.5 → **v1.3.7** (trois releases du 21 au 24 nov., journaux en chinois lus) : **ajout d'une gestion de sauvegardes**, bascule de mods qui vidait les catégories corrigée, erreurs réseau/mandateur dites clairement et auto-guéries, chemin `Saves` déplacé par `mklink` enfin respecté | le concurrent WebView2 empiète à son tour sur les sauvegardes — idées relevables, rien à porter ; §5 reste la carte |
| `mod/modern-config-menu` | 2.4.3 → **2.5.2** : refonte UI complète, rampe d'échelle 150 → 250 %, clavier virtuel de rebind, navigation manette | corpus de l'éditeur (115 clés) à remesurer quand le parc passera en 2.5.x ; aucune clé annoncée hors la borne d'échelle (2.4.4) |
| `mod/pure-binary-save` | 2.0.6 → **2.0.8** : 2.0.7 mode sûr mobile/émulateur (**nouvelle clé config**), 2.0.8 notification HUD de fin d'écriture XML (**nouvelle clé**, off par défaut) | la garde X138/AutoHeal **non touchée** au journal ; deux clés qui rejoindront le corpus à la mise à jour du parc, delta à décompiler depuis le parc comme les précédents |
| `mod/radiance` | 2.4.9 → **2.5.1** : 2.5.0 refait le menu F6 (recherche par mots vus, « Measure this machine » ~30 s) et **écrit les à-coups ≥ 50 ms au journal SMAPI** (durée, lieu, part de Radiance et de son module, GC) ; 2.5.1 borne le « wide glow » aux lampes de nuit | surface de journal neuve pour le chantier **D2** — le parseur devra accepter ces lignes ; en pause sur le parc, delta à décompiler au moment de sa mise à jour |
| `mod/ultrasmooth` | 2.9.2 → **2.9.6** : gel au coucher en co-op sur écrans rapides, préchauffe SpaceCore au menu de chargement, compat Clear Monocle, fondus qui attendent les dialogues (scènes de voyage Downtown Zuzu), conditions CP plus fidèles aux cas limites | `us_trace` inchangé au journal ; conditions revues → **catalogue A5-T7 à remesurer sur la 2.9.6** (actif sur le parc), delta à décompiler depuis le parc |
| `save-editor` | 5 commits (23–24 nov.) : panneaux V2 routés via SvelteKit, export en Effect avec retour de récupération, session qui survit au teardown, calendrier documenté | notre crédit §3 reste exact (référence d'idées dans `SaveManager`) ; refonte web, rien à reprendre de suite |

Journaux estampillés « lus » le jour même : les quatre mods ci-dessus, plus
`global-settings` 1.0.0, `translation-hub` 0.6.1 et `valley-keepsake` 1.0.0 —
ces trois-là **n'ont publié aucun journal** (contrôlé par `--fetch-changelogs`,
rien à lire).

**Deltas décompilés le soir même** (le parc portait déjà les quatre
versions) : [`audit-ultrasmooth-2.9.6.md`](audit-ultrasmooth-2.9.6.md).
Catalogue A5-T7 : cibles de patch d'UltraSmooth 2.9.6 et de Radiance 2.5.1
**identiques** à 2.9.2 / 2.4.9, aucune paire ne bouge, versions passées dans
`PerformanceOverlap.swift`. Radiance : la ligne `Stutter:` (niveau TRACE,
seuil 50 ms, une ligne par 10 s au plus, trois segments facultatifs) est
relevée pour D2. PureBinarySave 2.0.8 : `MobileCompatibilityMode` et
`NotifyOnXmlMirrorComplete`, garde X138 intacte. Modern Config Menu 2.5.2 :
API inchangée, une clé `VirtualKeyboardSize` ; sur le parc, son `fr.json`
a **43 clés de retard** (180 sur 223) et celui d'UltraSmooth **127** (230
sur 351 `config.*`).

### Relevé du 2026-12-27 — treize écarts, une liste noire triplée

Journaux lus par `--fetch-changelogs`, puis `--changelog-reviewed` et un seul
`--update` (commit `da1dd4c8`).

| Source | Écart | Décision |
|---|---|---|
| `smapi/blacklist` | 22 → **64 mods** (`Id` + `Message` partout, aucune entrée sans `Id`, une seule entrée de fichier : `Auto_Alchemistry.bat`) | contrat inchangé, décodeur inchangé ; croisé au parc le jour même : **0 correspondance** sur les 64 identifiants (1 317 manifestes, casse ignorée), `Auto_Alchemistry.bat` absent. Rien à porter dans l'app : la liste se télécharge à l'exécution (cache d'une heure), le prochain lancement sert déjà les 64 |
| `mod/pure-binary-save` | 2.0.8 → **2.0.14** | caches d'assets et de cartes (langues non anglaises, fil de chargement, `Data/TriggerActions`), fermeture du jeu, cadeaux de PNJ. **Garde `.bin.sync` et copie du XML non touchées** : `PureBinarySave+File.swift` et `+Editing.swift` restent valables |
| `mod/ultrasmooth` | 2.9.6 → **2.9.23** | compat et performances ; Fast Warp passe sur la page principale, trois bascules neuves — corpus `config.*` de l'éditeur **recompté le jour même sur la 2.9.23 : 359 clés** (138 `.name`, 158 `.tooltip`, 11 `.button`, 34 de section, 10 `.choice`, 8 hors gabarit dont `config.coopNet.gmcmGuide`), contre 351 à la 2.9.6 ; son `fr.json` en a 230, soit **135 de retard** (121 à la 2.9.6) |
| `mod/radiance` | 2.5.1 → **2.5.2** | F7 laissé à QuickSave quand il est installé — à garder pour la détection de conflits de raccourcis (C4) |
| `mod/stardew-g-core` | 1.5.0 → **1.14.0** | sans rapport avec nos zones ; se met en retrait de Radiance, F7 ne coupe plus Radiance |
| `mod/stardropium` | 0.3.0 → **0.4.0** | journal Nexus muet au-delà de 0.2.2-beta, **non marqué lu**. Le commit 0.4.0 (`42a8bc0`, 54 fichiers) ajoute `HarmonyConflictGuard` et une dizaine de modules (Content Patcher, chargeur de données, menu de fabrication, allocations, recherche de personnages) : catalogue A5-T7 **remesuré le jour même** sur les sources du commit (A5-T11, [`audit-stardropium-0.4.0.md`](audit-stardropium-0.4.0.md)) : UltraSmooth × Stardropium 21 → **23** méthodes, DLL 0.4.0 à relire quand le parc la porte |
| `mod/stardropium-src` | `121b839` → `42a8bc0` | les deux commits sont 0.3.2-alpha (2026-12-05) et 0.4.0 (2026-12-27) |
| `mod/translation-hub`, `mod/yet-another-mod-menu` | 0.6.1 → 0.6.2, 1.2.0 → 1.2.1 | aucun journal publié pour le premier ; le second corrige un bouton de l'écran-titre |
| `save-editor` | `af312d7` → `a428a3e` | interface (consolidation, toasts, export) et bundle 1.6.15 épinglé ; rien pour B6-T9 |
| `JuniGrid`, `fork/StarHubFR`, `fork/JordanQD` | v1.3.8 ; v1.75.0 ; inscription | concurrent relevé pour ses idées ; nos propres publications ; fork du jour (§5) |

### Ce que Stardrop a livré depuis notre audit

Notre audit date du **2026-07-31** ; Stardrop a poussé jusqu'au **2026-09-01**
et sorti `v1.10.0-beta.2`. Les changements qui touchent nos zones :

1. **`Enable / Disable All Mods` n'agit plus que sur les mods visibles dans la
   grille** (2026-09-01, `c630c11`). Leur règle : *« Bulk actions run through
   this so that what the user is looking at is what they act on »* — filtre de
   source, recherche, filtres actif/inactif et mods masqués, sous une règle
   unique, évaluée sur l'état courant et non relue de la vue. Chez nous,
   repris le **2026-09-04** (X57) : la règle de cadrage vit dans le
   ViewModel, et la liste comme la bascule en dérivent.
2. **Enregistrement du protocole NXM durci** (2026-08-31). Nous avons aussi un
   gestionnaire `nxm://` ; à comparer.
3. **Notifications de mise à jour qui n'arrivaient qu'après redémarrage**
   (2026-08-31) — corrigé chez eux ; symptôme voisin de notre X52.
4. **Ignorer une version, de façon réversible et visible** (2026-08-28). Nous
   avons l'équivalent — « Je l'ai déjà » (X12) avec `revealAffirmedUpdate` pour
   revenir en arrière : rien à reprendre, mais bon à savoir aligné.
5. **« Collection Installed Mods Path »** (2026-08-31) — les collections Nexus,
   que nous ne gérons pas du tout.
6. **v1.10.3** (2026-09-15, notes lues le 2026-09-23) : groupement de mods
   localisé, réparation de téléchargements de **collections** (caractères
   invalides) et de la colonne Enabled — UI de grille et collections ; rien à
   porter chez nous.

### JuniGrid — relevé du 2026-10-01

Lu depuis la description Nexus (API GraphQL v2, `legacyMods`, sans clé) et
les métadonnées du dépôt ; **code audité le même jour** :
[`audit-junigrid.md`](audit-junigrid.md). Ce qui touche nos axes :

| JuniGrid | Chez nous |
|---|---|
| Connexion Nexus par **OAuth** (application enregistrée) : aucune clé API à coller | clé API personnelle (`NexusAccountStore`). Piste ouverte, pas une dette : l'OAuth exige d'enregistrer l'app auprès de Nexus |
| Mise à jour jugée contre le **fichier installé** (file ID + version), pas le seul manifeste | aligné — manifestes de fichiers et triage (A1-T11, §2.4 bis) |
| Statut « plus maintenu » avec lien vers la **vraie** version de remplacement, silence si on l'a déjà | aligné — `unofficialUpdate` (X56) et `CompatibilityResolution` (le verdict smapi.io ignore la version installée) |
| Avis dédié pour une dépendance **installée mais désactivée** | aligné — `ModDependencyStatus`, `ModAnomaly` |
| Traductions en **surcouche** : chaque fichier remplacé sauvegardé, bascule et restauration fichier par fichier | voisin — hub FR en place avec fichier compagnon (C3) ; la restauration **par fichier** est à comparer avant tout portage |
| Installation de SMAPI depuis Nexus, **boîte de commandes** vers la console du jeu en cours | installateur SMAPI oui ; envoi de commandes console, non |
| Outils de portraits (packs saisonniers) | hors périmètre |

Embarque DepotDownloader (GPL v2), WebView2, XNA 4.0 redistribuable et le
runtime .NET : rien de cela ne nous concerne (macOS, pas de Steam en direct).

### Deux mods qui recouvrent nos axes — Keybind Radar et SaveSaver *(2026-09-23)*

Tous deux parus le 2026-09-22, tous deux **en pause sur le parc**, décompilés
et audités dans [`audit-keybind-radar-savesaver.md`](audit-keybind-radar-savesaver.md).
Ce qu'il faut en retenir ici, au-delà du verdict de l'audit :

- **SaveSaver ne déclare aucun `UpdateKeys`** : ni SMAPI, ni smapi.io, ni notre
  vérificateur ne sauront qu'une mise à jour existe. La sonde
  `mod/savesaver` restera muette — état relevé, pas alerte.
- **Ses backups de sauvegardes vivent dans son dossier de mod** — la classe
  « données runtime dans le dossier » du §6 (cas MCM), aggravée : une
  sauvegarde n'est pas régénérable. Notre `.overwriteWithBackup` détruirait le
  dossier à une mise à jour ; le snapshot `beforeUpdate` le conserve, à
  surveiller pareil.
- **L'empreinte des mods dans les saves ne passe pas seulement par des types
  C#** (ce que SaveSaver voit) : mesuré sur la sauvegarde maison Zofia,
  457 identifiants namespacés — ~133 nœuds `Lumisteria.MtVapius` dont le mod
  est **absent du parc**, 757 objets `Morghoula.Alchemistry` dont le mod est
  **en pause**. Notre bascule pause crée donc le scénario SaveSaver sans le
  dire ; l'idée d'intégration n° 1 de l'audit en découle.

### Trois deltas décompilés — Keybind Radar 1.0.1, UltraSmooth 2.3.6, Radiance 2.2.0 *(2026-09-24)*

Nouvelle DLL prise dans le dossier du jeu, ancienne dans le backup
d'installation de l'app (`Backups/ModInstalls/backups/<date>_install_backup/`),
les deux passées à `ilspycmd` et comparées. **Contrôle de sécurité** (réseau,
process, chargement de code, `DllImport`) : aucun motif nouveau dans les trois
deltas. Les motifs préexistants sont bénins : UltraSmooth règle le tampon des
sockets du multijoueur (`CoopSocketBufferSizeKb`) et interroge l'affichage
(`SDL2`, `user32` sous Windows).

- **Keybind Radar 1.0.1** — le signal en direct accepte désormais les boutons
  **manette** en plus du clavier (`IsLiveConflictButton` : `TryGetKeyboard` ou
  `TryGetController`) ; un modificateur seul n'alerte pas. La comparaison
  porte sur **toutes** les entrées du radar, pas les seules collisions,
  l'entrée en cours d'édition exclue, égalité exacte d'ensembles par
  alternative (`EntryUsesButtons`) — la même sémantique que C4-T12, à ceci
  près que les autres réglages du même mod comptent chez eux (écarté chez
  nous, 2026-09-24). Toujours accroché à GMCM par son namespace
  (`GenericModConfigMenu`) et seulement quand GMCM a été ouvert **depuis le
  radar** (`RadarToRestore`) : mort avec Modern Config Menu, comme en 1.0.0.
  Ajouts : bouton Refresh, `RefreshMod` après retour de GMCM, coupe-circuit
  sur erreurs répétées.
- **UltraSmooth 2.3.6** — le patch Harmony `Game1.DrawWorld` (« 5-Axis
  telemetry boundary » : dos, bâtiments, entités, devant, flush) n'est plus
  posé ; la ligne de journal correspondante disparaît. **Les cinq sections du
  rapport `us_trace` sont identiques** à la 2.3.5 : D2-T2 n'est pas touché.
  Clés `config.*` (194) et feuilles de `config.json` (66) inchangées.
- **Radiance 2.2.0** — +19 libellés `config.*`, dont des libellés **par
  valeur** de liste (`config.sheetupscalekernel.epx|mmpx|mmpxedgeguarded|xbr`)
  que notre `ConfigLabelResolver` ne lit pas (il ne connaît que
  `name|description|tooltip|…`) : la liste s'afficherait en jetons bruts. Le
  `config.json` du parc (282 feuilles) n'a pas encore été réécrit par la
  2.2.0 — les options neuves n'apparaîtront qu'après un lancement du jeu. Le
  rapport `radiance_report` gagne une ligne (« memory asked of the collector
  per frame, KB »), format autrement stable.

### Stardropium — un mod de performances qui patche les autres *(2026-09-25)*

Paru le 2026-09-25 (Nexus 52803, sources sur GitHub), **en pause sur le
parc**, audité dans [`audit-stardropium.md`](audit-stardropium.md). À retenir
ici :

- **Sans `UpdateKeys`**, comme SaveSaver : smapi.io le connaît quand on lui
  passe l'identifiant (0.1.1 relevé), SMAPI et notre vérificateur non.
- **Couplage de versions non déclaré** : 16 modules patchent des types
  internes d'autres mods par leur nom ; un type disparu éteint le module sans
  journal. Sonde `mod/stardropium-src` : suivre les **commits** — le premier
  correctif, le jour de la parution, a retiré un module entier.
- **7 méthodes patchées en commun avec UltraSmooth** (culling des
  `TerrainFeature`, `getTimeOfDayString`, `NPC.update`) et le même réglage
  du tampon réseau : premier cas mesuré de deux mods de performance actifs
  qui se recouvrent au niveau Harmony.
- **Il saute des écritures de Farm Type Manager** (`_SaveData.save` quand
  `SavedObjects` est vide, alors que le fichier porte aussi `LNOSCounter`) :
  l'état de la veille reste sur le disque.
- **Ligne de journal quotidienne** `[Morning Memory Optimizer (Background)]
  RAM: a MB -> b MB (Managed Heap: …)` : candidate pour D2.

### Relevé du 2026-09-25 — quatre mods, Stardrop

Les changelogs ci-dessous viennent de l'**API Nexus v2 sans clé** :
`modFiles(modId, gameId: 1303) { version date changelogText }` rend le
journal de chaque fichier. Le §1 disait qu'aucun script ne lit les
changelogs Nexus ; c'est faux pour la v2 (mesuré sur les quatre mods) —
`--fetch-changelogs` passe par elle depuis F9.

- **Modern Config Menu 2.1.7** — installé sur le parc, **décompilé et
  comparé** à la 2.1.6 du backup d'installation : 7 fichiers d'interface
  (bouton `[×]` dans la recherche, retour arrière des claviers virtuels).
  Aucune E/S, aucun réseau, aucune ligne de journal ajoutée ; `i18n/` et
  `data/` identiques.
- **UltraSmooth 2.3.7** — installé sur le parc, **décompilé et comparé** à
  la 2.3.6 du backup d'installation (2026-09-26). « Stripped out all tick
  stage profilers and telemetry logging » vise `EnableRenderTelemetry` et
  quelques clés de réglage retirées du `config.json`, **pas `us_trace`** :
  `LagTraceRecorder` est toujours là, même nom de fichier
  (`UltraSmooth_TraceReport_*.txt` dans le dossier du mod), mêmes sections.
  Un seul changement de format : la ligne `Game Time: … | Location: …` de
  chaque pic peut finir par ` | Menu: <menu>` et/ou ` | Weather: <météo>`. Le
  parseur de D2-T2 doit accepter ces suffixes optionnels. Aucune nouvelle E/S
  ni réseau. Nouveautés : `JitPrewarmer` et `SafeWindowMemoryManager` (actifs
  par défaut), et une section Experimental (`EnableExperimentalFeatures`,
  **désactivée par défaut**) qui ne pose ses patches qu'une fois activée :
  `GameLocation.passTimeForObjects`, `performTenMinuteUpdate`, `timeUpdate`,
  `Object.minutesElapsed`, `MinutesUntilReady`, `checkForAction`,
  `PathFindController.findPathForNPCSchedules` (à compter pour A5-T7). i18n :
  +36 clés `config.*` (194 → 230), et le `fr.json` de l'auteur (inchangé) en
  laisse maintenant 113 sans traduction, contre 77. Le `config.json` du parc
  ne sera réécrit qu'au prochain lancement du jeu.
- **Radiance 2.2.1** — changelog seul, pas encore installé : réglages neufs
  (herbe au vent, ombres aux pieds), traduction chinoise complétée ; rien qui
  touche nos lecteurs.
- **Event Studio 1.0.0-rc.1/rc.2** — changelog seul, en pause sur le parc :
  ses exports Content Patcher rangent désormais les évènements dans
  `events/<lieu>.json` appelés par `Include` — la forme que suit A5-T4.
- **Stardrop** — `pushed_at` a bougé sans code : dernier commit le
  2026-09-23 (v1.10.4 : dossier de collection créé au démarrage, traduction
  chinoise). Rien pour nous.

---

### Relevé du 2026-09-29 — six mods, SMAPI, la liste noire

Changelogs lus par `--fetch-changelogs` ; les quatre DLL fermées **décompilées
et comparées** à la version précédente du backup d'installation. Aucune
nouvelle surface réseau, process, chargement de code ni suppression de
fichier dans les cinq DLL (motif `HttpClient|Process.Start|Assembly.Load|
DllImport|File.Delete…` compté avant/après) ; seul ajout : Modern Config Menu
lit quatre variables d'environnement (`CINDERBOX`, `ANDROID_ROOT`,
`ANDROID_DATA`, `SteamDeck`) pour détecter la plateforme.

- **UltraSmooth 2.3.8 → 2.3.9** — 3 fichiers (`ProfilerEngine`,
  `HighFpsPacingEngine`, `DialoguePacingEngine`), 70 cibles Harmony avant et
  après. **Touche D4-T4** : en mode `Enhanced60` sur un écran ≤ 60 Hz, il passe
  le jeu en **pas variable** (`IsFixedTimeStep = false`) ; au-delà de 60 Hz il
  garde le pas fixe à 60. En pas variable, les ticks SMAPI suivent les trames :
  la conversion ms/s → ms par tick de `ProbeAnalysis` (÷ 60) n'est exacte
  qu'à 60 ticks/s — la cadence mesurée (`Tick.Count / WallSeconds`) serait
  juste (**X117**). Nouvelle ligne de journal : `UltraSmooth: 60 FPS Enhanced mode active
  on <Hz>Hz display (…)`. i18n inchangé (230 `config.*`, 113 sans `fr`).
- **UltraSmooth 2.3.9 → 2.4.0** *(2026-09-29)* — 5 fichiers (`HighFpsPacingEngine`,
  `DialoguePacingEngine`, `MinigamePacingEngine`, `ProjectileOptimizer`,
  `UiOverlaySmoother`) : le temps fixe de 16,6667 ms des mises à jour cadencées
  devient `GetPacedGameTime(time)`, actif seulement en pas variable. `ModConfig`
  inchangé ; surfaces réseau / processus / chargement de code / suppression
  identiques. Pourquoi il fait chuter les FPS du parc (spirale de rattrapage,
  ~15 ms ajoutées au dessin) et l'option « Profilateur » mal traduite :
  [`audit-ultrasmooth-2.4.0.md`](audit-ultrasmooth-2.4.0.md).
- **Modern Config Menu 2.1.8 → 2.2.1** — 13 fichiers d'interface, deux neufs
  (`VirtualKeyboardMode`, `ModernVirtualKeyboardModal`). Deux réglages neufs
  dans son `config.json` : `VirtualKeyboard` (Auto/Always/Never) et
  `FullscreenMode`. i18n 187 → 196 clés, 16 sans `fr`.
- **Modern Config Menu 2.2.1 → 2.2.4** *(2026-10-01, décompilé et diffé, 795 lignes)* —
  10 fichiers, aucun neuf ; aucune API réseau, processus, fichier ou
  chargement de code nouvelle. **Raccourcis** : le format écrit ne change pas
  (`KeybindList` de SMAPI), mais un modificateur n'est plus validé seul — MCM
  écrit désormais de vraies combinaisons (`LeftControl + R`), que
  `KeybindGrammar` lit déjà (tests `LeftControl + F8`/`+ H`). Retour arrière
  touche par touche (Retour/Suppr). Redirection GMCM en priorité 800
  (`OpenListMenu`/`OpenModMenu`). Réglage neuf `SeamlessTouchNavigation`
  (défaut `false`, tactile seulement). i18n de l'archive 196 → 198 clés.
- **Radiance 2.2.2 → 2.2.3** — 18 fichiers, trois neufs (`ArtReloads`,
  `BoundTargets`, `SettingsLog`). **Ligne de journal à parser (D2)** :
  `settings (<moment>): <N> changed from default: clé:valeur, …`, au niveau
  **Trace** (fichier journal seulement), au chargement d'une partie et à la
  fermeture de ses réglages — l'état de Radiance derrière un journal envoyé.
  i18n 1 105 → 1 109 (554 → 556 `config.*`), 133 sans `fr`.
- **Stardropium 0.1.4-beta → 0.1.5-Alpha-Hotfix1** — module
  `WaterTileOptimization` retiré (patch de `GameLocation.isWaterTile`), et le
  patch de l'interne Content Patcher `ContextualState.MergeFrom` supprimé
  (48 → 47 cibles). Ni l'un ni l'autre ne figure au catalogue A5-T7 : rien à
  corriger.
- **Stardropium 0.1.5-Alpha-Hotfix1 → 0.2.0-beta** *(2026-10-01)* — détail et
  verdict : [`audit-stardropium.md`](audit-stardropium.md) § 6. **Défaut sur le
  parc** : la réécriture de `GameLocation.passTimeForObjects` (active par
  défaut) n'appelle plus `minutesElapsed` sur un objet simple sans
  `heldObject` hors de 4 identifiants vanilla — le postfix de Sword and
  Sorcery qui fait expirer `DN.SnS_WallOfForce` ne tourne plus.
  Avant de réactiver : `EnableTenMinuteObjectPassTimeOptimization: false`.
- **Event Studio rc.3 → rc.4** — pas de backup de la rc.3 (installée hors
  app) : audit de la rc.4 seule, **aucune** occurrence du motif. Changelog :
  alignement des sprites HD dans l'éditeur.
- **UI Framework 1.8.0 → 1.8.1** — source ouverte, 6 commits : `MenuHost`
  libère ses menus quand un autre mod ouvre le sien par-dessus ; le manifeste
  porte enfin `UpdateKeys: ["Nexus:52945"]` (smapi.io et notre vérificateur
  le suivent désormais).
- **SMAPI `f090df0 → d6f868e`** — un commit : migration de la liste noire
  (voir §2.2 bis).

### Relevé du 2026-10-01 — trois mods, deux dépôts

Les trois DLL ont été décompilées et comparées à la version précédente du
backup d'installation. Aucune nouvelle surface réseau, processus, chargement
de code ni suppression de fichier (motif compté avant/après).

- **UltraSmooth 2.4.0 → 2.4.1** — 11 fichiers neufs, `Experimental.Pathfinding`
  retiré, 14 réglages neufs. **Défaut grave, actif par défaut** :
  `EnableParallelDayUpdate` lance `GameLocation.DayUpdate` sur plusieurs fils.
  Le corps propre de `Town`, `Forest`, `Beach`, `Farm`… s'exécute alors deux
  fois par nuit (la rénovation de Pam arrive deux fois plus vite,
  `VisitsUntilY1Guarantee` est décrémenté deux fois dans la sauvegarde).
  Jamais exécuté sur le parc : le mod est en pause. Avant de le réactiver :
  `"EnableParallelDayUpdate": false` (clé écrite dans le `config.json` du parc
  le 2026-10-01, sauvegarde `config.json.bak-2026-10-01`) — **obsolète depuis
  la 2.4.5** : la clé est false d'usine, verdict GO,
  [`audit-ultrasmooth-2.4.5.md`](audit-ultrasmooth-2.4.5.md). Catalogue A5-T7
  mis à jour : `LightSource.Draw` et `findPathForNPCSchedules` (patch
  toujours posé, `EnableRouteCache` vrai par défaut) passent dans les
  méthodes communes avec Stardropium, mesurées sur 2.4.1 et 0.2.0-beta.
  Détail, autres optimiseurs (préchauffage de saison hors du fil du jeu,
  hibernation d'Automate) : [`audit-ultrasmooth-2.4.1.md`](audit-ultrasmooth-2.4.1.md).
- **UltraSmooth 2.4.4 → 2.4.5** — 7 fichiers. La boucle sub-tick (cause des
  CTD de récolte de la lignée 2.4.x) est retirée, `EnableSmartSchedule` et
  `EnableFurnitureCulling` passent false d'usine comme
  `EnableParallelDayUpdate` et `EnableSpaceCorePrewarm` : le réglage posé à
  la main le 2026-09-26 est devenu l'état d'usine. Surfaces dangereuses
  identiques. Verdict **GO** ; le préchauffage SpaceCore reste le même code,
  seulement désarmé — ne jamais forcer les cinq clés. Détail :
  [`audit-ultrasmooth-2.4.5.md`](audit-ultrasmooth-2.4.5.md).
- **UltraSmooth 2.4.6 → 2.4.9** *(2026-10-07)* — delta décompilé avec les DLL
  Content Patcher 2.9.1 et SpaceCore 1.28.4 du parc. Tableaux `object[]`
  incompatibles avec l'appel CP typé : repli silencieux et travail supplémentaire.
  Nouveau parcours de sauvegarde partagé avec Stardropium, sans garde de
  coexistence identifié. **Garder en pause** pour les prochaines mesures ;
  aucune corruption ni incompatibilité globale SLO démontrée. Le GO 2.4.5 ne
  couvre pas cette version/configuration. Détail et limites :
  [`audit-ultrasmooth-2.4.9.md`](audit-ultrasmooth-2.4.9.md).
- **Stardropium 0.2.0-beta → 0.2.2-beta** — 40 fichiers. Caméra, trim mémoire
  Mac pendant les fondus, sortie du mode basse latence au titre, replanification
  complète des lieux dynamiques à la sauvegarde (équivalent SpaceCore) : de
  vrais correctifs, aucune surface nouvelle, le module d'écrasement CP n'est
  pas revenu. Deux 🟡 : cache d'images sans invalidation taille+mtime, patch
  « SaveSaver » sur-large (inerte, SaveSaver absent du parc). Verdict
  **GARDER ACTUEL** — mais noter que le mod est **en pause** sur le parc
  (`.Stardropium`), état qui avait dérivé du « actif » porté jusque-là.
  Détail : [`audit-stardropium-0.2.2.md`](audit-stardropium-0.2.2.md).
- **Stardropium 0.2.2-beta — D2-T5** *(2026-10-07)* — activation et session
  réalisées ensuite par l'utilisateur, UltraSmooth restant en pause. Deux
  lignes mémoire matinales confirment le contrat du parseur
  `StardropiumMemoryReport` ; valeurs en Mio malgré le libellé `MB` du mod,
  variations signées, source `INFO Stardropium` vérifiée. Pas de gain mémoire
  résidente observé sur ces nettoyages et aucun message de profil basse mémoire.
  [Mesure réelle, extraits et limites](mesure-stardropium-2026-10-07.md).
  Préparation guidée : `Arshia1381.Stardropium`, Nexus **52803** (manifest installé),
  version minimale **0.2.2**, suffixe `-beta` reconnu. Les deux seules options
  forcées sont `EnableMemoryOptimization` et `AutoTrimWorkingSetOnNewDay` ;
  `MemoryOptimizationModule.OnDayStarted` et `TrimMemory(isOvernight: true)`
  de la DLL confirment que le relevé INFO ne nécessite pas `EnableLiveDiagnostics`.
  Aucun profil basse mémoire ni autre optimiseur forcé. Snapshot et rapport
  distincts dans `StardropiumDiagnostic/` ; fermeture du jeu requise pour restaurer.
- **Stardropium 0.2.2-beta → 0.2.9-alpha** *(2026-10-10)* — sept versions sans
  changelog sur Nexus ; delta décompilé contre le backup d'installation. Sept
  modules neufs, tous sur le code interne d'autres mods (Automate, Dynamic Map
  Tiles, Fashion Sense, GMCM, Nature in the Valley, Ornithologist's Guild,
  SMAPI), actifs par défaut ; `reloadMap` préfixée ; surfaces inchangées.
  Clés D2-T5, ligne mémoire et défaut Sword and Sorcery intacts. Au passage,
  le catalogue A5-T7 corrigé : `passTimeForObjects` est partagée **par défaut**
  avec UltraSmooth depuis sa 2.4.9. Détail :
  [`audit-stardropium-0.2.9.md`](audit-stardropium-0.2.9.md).
- **UltraSmooth 2.4.15 → 2.4.16** *(2026-10-10)* — 14 fichiers, patches
  inchangés (165). Repli du limiteur de sons ; mise à jour parallèle des lieux
  coupée en multijoueur. Les deux chemins de D2-T6 sont intacts.
- **JuniGrid `86dca38 → 57b26b5`** — un commit : le README retire le lien vers
  l'édition anglaise `JuniGrid-en`. Rien.
- **save-editor `0d57537 → 2432d4e`** — tooltip d'inventaire dans l'éditeur web
  (4 fichiers Svelte, pure UI) ; format de sauvegarde intact. Rien à prendre.
- **i18n-translator `1f1a622 → 65420b2`** — expérience opt-in de lots ChatGPT
  **parallèles bornés** (`chatgpt/parallel_probe.rs`, 571 lignes : 4 lots × 75
  éléments, taxonomie de reprises transient/structure, scission de lot,
  phases de réparation jetons puis terminologie, métriques par phase) —
  motif à relire le jour où le hub FR fera appel à un LLM. Distribution de
  ZIP (chemins Vortex/MO2, FOMOD retiré) : leur canal, pas le nôtre.
- **UI Framework `432fb6a → b33ac8d`** — 51 fichiers, tous dans
  `UIFrameworkDesigner/` : le concepteur web des menus JSON (autosave, liens
  de partage, aperçu ScrollView/List/DataGrid, expressions `model.*`,
  validation). Le schéma côté jeu n'a pas bougé d'un octet dans la passe —
  mais le format de menus a désormais un outillage complet ;
  `fieldShapes.ts`/`dataFormat.ts` valent spécification de facto pour la
  tâche en attente « second front de config » (§ mod/ui-framework).
- **Modern Config Menu 2.2.4 → 2.2.5** — 9 fichiers, aucun neuf.
  Le bouton `[+]` écrit des raccourcis alternatifs séparés par une virgule
  (`F8, ControllerBack`) : `KeybindParser` les lit déjà (test `"F8, K"`).
  Réglage neuf `UseVanillaFont`. i18n 198 → 201 clés, 21 sans `fr`.
- **Keybind Radar 1.0.1 → 1.0.2** — sans changelog sur Nexus. Un fichier :
  le bouton d'ouverture de GMCM est grisé sur l'écran titre (clé i18n
  `gmcm.open.button.title-unavailable`).
- **i18n-translator `8322bac → 1f1a622`** — un commit : liste des modèles
  ChatGPT dans les réglages. Jetons protégés et garanties d'écriture
  inchangés.
- **UI Framework (source) `57b4888 → 432fb6a`** — `UIFrameworkDesigner`, un
  éditeur web de menus avec générateur de métadonnées : une future source du
  schéma `Bind`. Rien ne change dans le `Bind` de `StardewUIFramework/Data`.

### La visionneuse de Profiler — `stardew.361zn.is` *(2026-09-29)*

« Stardew Utilities », de SinZ (l'auteur de **Profiler**) : une application
React **entièrement locale**. On glisse un journal SMAPI sur la page, elle le
lit dans le navigateur (`File.stream()`), sans rien envoyer. Aucune API, aucun
paramètre d'URL pour lui passer un journal : **inexploitable comme service**
par l'app — au mieux un lien « ouvrir l'analyseur » et le journal montré dans
le Finder, à glisser à la main.

Ce que son code (`js/main.js`, relu le 2026-09-29) établit :
- elle garde les messages `ModName === "Profiler"`, niveau **TRACE**, qui
  commencent par `[RawLog] ` ; le reste de la ligne est un JSON :
  `OccuredAt`, `Metadata { Type: "Duration", ModId, EventType, Details,
  Duration, InnerDetails[] }` — `InnerDetails` porte les appels imbriqués,
  même forme, récursive. C'est la forme que **D1-T2** doit parser ;
- elle lit aussi le format JSON des journaux partagés par smapi.io (le
  fichier commence par `{"IsValid":true`) ;
- trois onglets : « Log Viewer », « Profiler Analysis (Column Chart) » (barres
  imbriquées sur l'axe du temps), « Log Graphs » annoncé, pas livré.

Pour nous : **pas une source de la mesure guidée** (sous-projet D5-A) —
Profiler et la sonde s'excluent dans une même session (incompatibilité connue,
`KnownIncompatibilities`), et la sonde mesure déjà le coût par mod et par
événement, sans le seuil de Profiler.

**Session Profiler seul du 2026-09-29 (22:49, sonde en pause, 140 mods +
146 packs)** — journal conservé sous
`~/Library/Application Support/StarHubFR/ProfilerLogs/SMAPI-profiler-seul-2026-09-29.txt`
(celui du 2026-09-26 cité par D1-T2 a disparu du disque). Ce qu'elle établit :
- Profiler **ne chronomètre pas l'`Entry`** des mods : son `Init` arrive à la
  fin de la phase « Launching mods » (22:49:31 → 22:49:53, 22 s d'`Entry`
  cumulés), qu'il ne voit donc pas. Cette phase ne se lit qu'en bloc, à la
  seconde, par les horodatages SMAPI ;
- il pose des jalons de phase en `INFO` : `[t ms][Fast|Slow] Game Launched`,
  `LoadStageChanged A -> B` (None → SaveParsed → … → Ready), `Save Loaded`,
  `Day Started`, `Warped` — `Fast` au début des gestionnaires, `Slow` après
  le dernier ;
- ses `[RawLog]` imbriquent, sous les événements SMAPI, des nœuds
  `ApplyLoad` / `ApplyEdit` attribués **au pack de contenu** (`ModId` du
  pack, pas `Pathoschild.ContentPatcher`) : 5 727 nœuds sur la session. Le
  coût par pack pendant un chargement est donc lisible ;
- chiffres (temps propre, enfants soustraits) : lancement 51,7 s de
  gestionnaires, dont **Content Patcher 30,8 s** (27,3 s sur son premier
  `UpdateTicked`, qui ne se ventile pas par pack) ; chargement de sauvegarde
  63,0 s, dont **AutoForager 10,6 s** (≈ 1,1 s à chaque `Content.AssetReady`,
  9 fois), SVE 7,4 s en `ApplyLoad`, FTM 3,0 s au `DayStarted`. Ce sont des
  **minorants** : `config.json` de Profiler ne journalise un appel de tête
  qu'à partir de 5 ms (`LoggerDurationOuterThreshold`) et un appel imbriqué
  qu'à partir de 0,1 ms (`LoggerDurationInnerThreshold`). Piège de lecture,
  relevé en écrivant un lecteur Swift abandonné le 2026-10-03 (la sonde fait
  le même travail sans seuil) : un enfant d'`InnerDetails` a la forme
  `{OccuredAt, Metadata}` — lu à plat, son temps compte deux fois (57,3 s au
  lieu de 51,7 s au lancement). Borne « chargement » au `Day Started` (Slow) :
  61,4 s ; les 63,0 s ci-dessus couraient jusqu'au premier `Warped`. En chargement, où
  les gros appels dominent, l'écart est faible ; en jeu, il est complet.

**Le code source de Profiler** (SinZ163/StardewMods relu le 2026-09-29 ;
installé : **2.0.0**, dépôt : 3.0-alpha5 du 2025-09-30) :

- **Instrumentation** : un transpileur Harmony sur
  `ManagedEvent<TimeChangedEventArgs>.Raise` (les deux surcharges) — et c'est
  tout. Comme le corps générique de `Raise` est **partagé par le JIT** entre
  toutes les instanciations (types référence), ce patch unique chronomètre
  **tous** les événements SMAPI : chaque gestionnaire est enveloppé
  `Stopwatch` au `Push`/`TryPop` de la pile de `ProfilerAPI`, `ModId` vient
  du `SourceMod` du délégué. Élégant et fragile : si SMAPI déplace ou
  spécialise `Raise`, toute la mesure disparaît en silence ;
- **Écriture** : au `Pop` d'un événement racine, ligne TRACE
  `[RawLog] {OccuredAt, Metadata}` si la durée ≥ 5 ms ; sinon rejetée. Les
  enfants s'accrochent au `InnerDetails` du parent s'ils durent ≥ 0,1 ms
  (le flag `important` des événements `Trace` force l'écriture). Racine
  rejetée = **toute sa descendance perdue** : un appel englobant court
  masque des enfants qu'il contient ;
- **Seuils de lecture** (`[BigLoop]` n'est qu'un résumé) :
  `EventThreshold` 10 ms → ligne DEBUG par gestionnaire ;
  `BigLoopThreshold` 100 ms → résumé `[BigLoop]` ;
  `LoggerDuration*Threshold` → ce qui entre dans les `[RawLog]`.
  La **2.0.0 installée n'a aucun garde-fou de désynchronisation** (la pile
  qui déraille corrompt le nesting en silence ; le drain d'erreur
  « desync » n'existe qu'à partir de 2.1-alpha3) ni de flush de fin de
  session (les `Push` restés ouverts à la sortie sont perdus) — la session
  du 2026-09-29 ne montre aucune trace de déraillement ;
- **La 3.0-alpha5 ajoute** `TimingMetrics` (postfixes sur
  `DebugTimings.Start/Stop{Draw,Update}Timer` → `[RawMetrics]`
  `DrawTime`/`UpdateTime` par trame, `ModId` « Stardew Valley ») et
  `GcEventListener` (`EventListener` .NET sur le mot-clé GC → pauses en
  `[RawWaterfall]`, `ModId` « $CLR ») — les deux fonctions dont la sonde
  s'est inspirée (§3) et qui motivent l'incompatibilité déclarée avec elle.
  Ne pas mettre à jour Profiler pour D5-B : la 2.0.0 suffit et n'entre pas
  en collision avec la sonde ;
- **Jalons de phase** (`PlayerLogger`, double abonnement priorité
  max/min → paires `INFO [t][Fast]` / `[t][Slow]`) : `Game Launched`,
  `LoadStageChanged A -> B`, `Save Loaded`, `Day Started`, `Warped A -> B`.
  La session du 2026-09-29, 140 mods + 146 packs :
  `Launching mods` 22 s (l'`Entry`, invisible de Profiler — son `Init`
  tombe à la toute fin) ; `Game Launched` 4,6 s de gestionnaires ;
  clic → `SaveParsed` **≈ 11 s** (clic à 22:51:12, `gameMode` passé à
  `loadingMode (6)` puis `getLoadEnumerator` ; les 87 s entre `Game Launched`
  et `SaveParsed` comptent le temps passé au menu) ;
  `SaveParsed → SaveAddedLocations` **41,5 s** (le plus gros bloc natif) ;
  `→ SaveLoadedLocations` 12,1 s (les `ApplyLoad` de Content Patcher) ;
  `Loaded → Ready` 3,0 s ; `Save Loaded` 152,7 s après le lancement des
  gestionnaires ; `Day Started` +10,4 s ; premier warp
  FarmHouse → Farm +18,6 s. Ces spans sont la cible de D5-B : les
  reproduire sans Profiler, avec la sonde et les horodatages SMAPI.

**Deux coutures qu'utilise la sonde 0.6.0 (D5-B)** *(2026-09-30)* :
- Content Patcher 2.9.1 : `PatchManager.ApplyLoad<T>`/`ApplyEdits<T>`
  enveloppent chaque patch dans `Profiler?.RecordSection(packId,
  "ApplyLoad"|"ApplyEdit", path)` ; le champ `private readonly
  ProfilerIntegration? Profiler` est null sans `SinZ.Profiler`. La sonde le
  pose pendant les chargements et répond à `RecordSection`. Si Content
  Patcher renomme ce champ ou cette méthode : `PackSeam: missing` dans
  `loads.jsonl`, dit à l'écran.
- SMAPI 4.5.2 : `GameContentManager.ApplyLoader<T>`/`ApplyEditors<T>`
  entourent chaque rappel `LoadFrom`/`Edit` d'un
  `HeuristicModsRunningCode.Push`/`TryPop`, comme `ManagedEvent.Raise`.
  Garde : `AssetHook`.
  La boucle d'`Entry` de `SCore.LoadMods` : **sonde 0.8.0** — postfix posés
  dans le **constructeur** du mod (créé pendant la boucle de chargement,
  avant toute la boucle de démarrage) sur `SCore.ReloadTranslations
  (IEnumerable<IModMetadata>)` (départ) et `ModMetadata.SetApi` (fin de
  `Entry` + `GetApi` de chaque mod). Porte du 2026-10-01 : 1 et 140 appels
  sur 140 mods de code. Le jeu fixe `TieredCompilation: false`
  (`StardewModdingAPI.runtimeconfig.json`) : une petite méthode intégrée
  avant la sonde ne tirerait jamais — d'où ces deux accroches, pas
  `ModRegistry.Add`. Garde : `EntryHook`. **Deux limites de l'étape 1** :
  (1) un mod qui démarre **avant** la sonde a un coût `entry` **inclusif** —
  `ModCosts` n'est pas encore armé, les gestionnaires d'autres mods qui
  tournent pendant son `Entry` (un `AssetRequested` de Content Patcher, par
  exemple) lui sont imputés ; **levée quand la sonde est chargée en premier**
  (consentement, étape 2). (2) Le démarrage de la sonde elle-même est compté
  dans `EntryLoopMs` mais n'a pas de ligne : la somme des `entry` + coûts
  attribués reste en dessous de la boucle d'au moins ce temps-là.
  **Sonde 0.9.0** : prefix/postfix sur `SCore.TryLoadMod` (durée directe,
  `__result == false` = échec nommé « Load (échec) ») ; position lue dans
  `ModRegistry.GetAll()` (ordre de chargement) → `ProbeLoadsFirst`.
  `smapi-internal/config.user.json` : `ModsToLoadEarly` fusionné par
  `JsonConvert.PopulateObject` ; identifiant listé mais absent → WARN SMAPI à
  chaque lancement (`SCore.cs:401`) — l'app le retire quand la sonde est en
  pause, et n'écrit jamais sans consentement (copie
  `config.user.json.starhubfr.bak`). Garde : `ModLoadHook`.
  **Corrigé en 0.6.2** : transpiler ces deux méthodes **génériques** n'a
  rien attribué (deux sessions, zéro rappel) — Harmony ne détourne que
  l'instanciation `<object>`, les appels réels passent par le corps
  partagé. La sonde postfixe désormais `SCore.RequestAssetOperations`
  (non générique) et enveloppe les délégués `GetData`/`ApplyEdit` des
  opérations neuves de chaque requête. Validé en jeu le 2026-09-30 :
  ≈ 8 600 rappels vus par session, aucun hors du fil du jeu.

**Benchmark automatique (sonde 0.7.0)** *(2026-09-30)* :
- `benchmark-plan.json` (`Version`, `RunId`, `SaveName`, `ExpiresAt`),
  écrit **et effacé** par l'app seule ; la sonde ignore un plan illisible,
  d'une autre version ou expiré (10 min) — un lancement manuel n'est jamais
  détourné. Lignes `loads.jsonl` marquées `BenchmarkRun`.
- Chargement : `SaveGame.Load(slot)` puis `Game1.exitActiveMenu()` = le
  corps de `LoadGameMenu.SaveFileSlot.Activate` (1.6.15 décompilé). Sortie :
  `Game1.quit = true`, lu par `Game1._update`.
- Piège : `_update` rend la main **avant** `if (quit) Exit()` et avant
  l'avance du chargement quand la fenêtre est inactive et
  `options.pauseWhenOutOfFocus` vrai (défaut). La sonde le réaffirme à
  faux à chaque tick sous plan ; rien n'est persisté (`SaveGame` écrit
  `default_options` depuis les options de la sauvegarde, et une affectation
  directe ne marque pas `optionsDirty`).
- Jeu 1.6.15 : `SaveGame.Load(string)` public static pose
  `Game1.currentLoader = getLoadEnumerator(filename)` — c'est `S0`.

### Deux mods de temps de chargement décompilés — FastLoads 1.0.3 et Loading Optimizer 1.0.0 *(2026-09-29)*

Contribution au chantier **D5-B** : ce que deux mods dédiés au temps de
chargement font au jeu, et ce qu'on en retient pour nos mesures.

**FastLoads** (spajus, 1.0.3, [Nexus 19454](https://www.nexusmods.com/stardewvalley/mods/19454)
· `spajus.fastloads` · [source](https://github.com/spajus/stardew-valley-fast-loads),
dernier commit 2023-12) : 242 lignes, trois patches Harmony sur `NPC`.
`populateRoutesFromLocationToLocationList` est hashé dans un `HashSet<long>`
au postfix ; `doesRoutesListContain` est **remplacé** par un test O(1) sur ce
hash (l'original scannait la liste complète avec une égalité profonde par
candidat) ; `exploreWarpPoints` est **remplacé** par une reprise qui
dédoublonne au fil de l'eau. Preuve historique que le chargement d'une partie
passait un temps considérable à recalculer les routes de PNJ — et l'étiquette
Nexus « Broken in Version 1.6 » avec le mot de l'auteur (« le problème semble
corrigé dans le jeu ») disent que **1.6 a corrigé ce coût**. Le jeu du parc est
en 1.6.15 : **à ne jamais installer** — ses deux remplacements complets de
méthodes privées divergeraient du jeu. Sa valeur pour nous : D5-B ne doit pas
chercher ce coût sur 1.6, et son option `DetectCollisions` documente le risque
d'un index par hash (une collision rend une route fausse en silence). Aucune
clé `config.*` (libellés GMCM bruts).

**Stardew Loading Optimizer** (neoiw, 1.0.0 — décompilé depuis le parc,
`.StardewLoadingOptimizer/`, où il est **en pause**) : ~20 600 lignes
décompilées, dix services. Sur 1.6.15 :

Contrat D2-T4 ajouté le 2026-10-07 : page Nexus **50153**, UniqueID
`neoiw.StardewLoadingOptimizer`, version minimale 1.0.0. La session guidée ne
modifie temporairement que `EnableDetailedDiagnostics=true` et
`EnablePerformanceMeasurement=true`, puis restaure les octets d'origine. Son
rapport ne retient qu'une session Probe postérieure au lancement dont
l'inventaire contient SLO et `mrbabilo.StarHubFR.Probe`; le SHA-256 de config
doit être celui écrit par l'app, ou une normalisation attestée par la ligne
`[OPTIMIZER CONFIG]`. Cette corrélation évite d'attribuer au nouvel essai des
fichiers plus anciens.

- `SaveFileSlot` ctor postfix : `ActivateDelay = 0` — supprime le délai
  artificiel du menu de chargement de sauvegarde (−2,17 s revendiqués par le
  README) ; la chaîne de `SaveGame.Load` reste au jeu ;
- `TMXFormat.Load(Stream)` prefix/postfix : cache disque **des maps
  compilées** (`map-cache-v2`), clé `Longueur + LastWriteTime` du `.tmx`
  source, et réparation `UpdateDisplaySize` après un hit ;
- `ModContentManager.LoadRawImageData` (méthode interne de SMAPI) : cache
  des **images décodées** (BGRA) avec budget mémoire (384 Mo par défaut),
  décodage sur thread d'arrière-plan, jointure runtime bornée à 500 ms ;
- prélecture de fichiers (`.tmx/.tbin/.png/.json`) en arrière-plan après
  `SaveLoaded`, 24 Mo/s plafonnée à 256 Mo — **cache OS**, le jeu n'est pas
  modifié ;
- tilesheets différées pendant `loadForNewGame`, réchauffées 3 s plus tard ;
- SpaceCore : initialisation des sérialiseurs **parallélisée** + fast-path qui
  **réécrit en IL** les appels `DeserializeProxy<T>` de SpaceCore quand le
  sidecar (`spacecore-serialization.json`) confirme « aucune donnée custom » —
  le patch le plus fragile du mod : il dépend des internes d'un mod mis à
  jour souvent, et touche la lecture des sauvegardes (même famille de risque
  que le préchauffage SpaceCore d'UltraSmooth qui figeait l'enregistrement
  des types) ;
- warps accélérés (`ScreenFade.UpdateFadeAlpha`, multiplicateur 6,5×) ;
- **son propre profileur de chargement** : `NativeTimingProbe` instrumente
  ~30 méthodes natives (`SaveGame.Load`, `TryReadSaveFile`,
  `loadDataToFarmer`, `loadDataToLocations`, `GameLocation.loadMap`,
  `resetForPlayerEntry`, `WarpPathfindingCache.PopulateCache`,
  `Map.LoadTileSheets`, portées de Content Patcher…) + `ExitDiagnostics`
  à la sortie. **Désactivés par défaut** (`EnableDetailedDiagnostics=false`,
  réglage du parc). D5-B peut les activer comme contre-point d'une session ;
  leur liste de phases est une carte des étapes de chargement qui recoupe
  les jalons de Profiler ;
- `PrepareToUninstall=true` : retire tous ses patches et arrête ses workers —
  la propreté de désinstallation que le chantier D2 demande ;
- journal : une ligne `[OPTIMIZER CONFIG]` exhaustive au lancement, puis des
  statuts `[MAP CACHE STATUS]`, `[IMAGE CACHE STATUS]`, `[PREFETCH STATUS]`,
  `[SAVE PREFETCH …]`, `[NATIVE PHASE]`… à parser (chantier D2).

Risques notés à la lecture : ses caches se réparent en silence
(`[MAP CACHE DISPLAY REPAIR]`, `[IMAGE CACHE PRESSURE]` — le même
arbitrage entre pertes silencieuses et gain que notre A1-T8/T9 traitent
côté app) ; le parc le garde **en pause** — les mesures D5-B décrivent le
parc sans lui.

### Les outils de profilage .NET hors jeu *(2026-09-29)*

Complément des mods profilés ci-dessus — ce que l'écosystème .NET/macOS
apporte, et ses pièges :

- **`dotnet-counters monitor`** (`--name "Stardew Valley"`) : taux
  d'allocation et GC en direct. Le complément du **D5-C** — `GcEventListener`
  de la sonde voit les pauses, pas les taux ;
- **`dotnet-trace collect`** : call stacks managés, convertibles en
  `speedscope` (`--format speedscope`). Profile `--profile gc-collect` pour
  savoir qui alloue ;
- **Piège du nom de processus** : sur macOS, ce n'est pas
  `StardewModdingAPI` mais **« Stardew Valley »** — le binaire secondaire
  est rattaché au bundle par LaunchServices (sonde du 2026-09-24) ;
- **Piège de contamination** : tout outil attaché (EventPipe, Instruments)
  ajoute une surcharge supérieure au seuil de 5 % du verdict — **jamais
  pendant une mesure guidée** D5-A/D5-B. Diagnostic et mesure comparative
  vivent dans des sessions séparées ;
- **Instruments** (Xcode) : le seul outil qui descend sous le .NET —
  Time Profiler / CPU Counters / Metal pour le moteur natif (cas
  UltraSmooth, goulot GPU) ; trames JIT CoreCLR mélangées, aucune
  attribution par mod ;
- **samply** : équivalent zéro-config pour **l'app StarHubFR elle-même**
  (Swift natif, symboles complets) ;
- **Tracy** : exige d'instrumenter le code source du jeu — impossible, jeu
  fermé. **dotTrace** : payant, aucun besoin propre.

### Outils de traduction de mods *(2026-09-24)*

Relevés à la demande de l'utilisateur, pour le hub FR :

- **Transtar** (`wanniwa/transtar`, Python, **GPL-3.0**, Windows seulement ;
  code lu au commit `a47562c` = 3.0.5, plus récent que la release 3.0.0 du
  2025-12-26 — source ouverte, rien à décompiler) — extrait tout le texte
  affiché d'un mod (`i18n`, Content Patcher, JA, MFM, STF, QF) dans un dossier
  `dict`, le fait traduire (Google, DeepL, LLM), puis régénère un paquet. Étudié
  le 2026-09-24 pour **C3-T2** ; relever les règles, **ne pas recopier le code**.
  - **Détection des fichiers** (`file_util.get_target_type`) : par nom —
    `content.json` = CP, dossiers préfixés `[JA]`/`[BL]`… Tout est ouvert en
    `utf-8` strict : les i18n UTF-16/32 du parc le feraient échouer.
  - **Parcours CP** (`CpHandler.handle`) : `Include` suivi récursivement,
    `Load` d'un `.json` lu comme des entrées, `EditData` (sauf `TargetField`,
    ignoré), jetons `{{Random:…}}` dépliés, `DynamicTokens` substitués dans les
    chemins, `{{Language}}`/`{{Target}}`/`{{TargetWithoutPath}}` résolus. Un
    changement sous `When: {Language: X}` avec X ≠ langue source est **sauté** —
    c'est ce qui évite de compter un fichier déjà traduit.
  - **La table cible → champs affichés** (`TargetAssetType` + `traverse_editdata_entries`),
    le vrai savoir : chaînes entières pour `Characters/Dialogue/*`, `Strings/*`,
    `Data/Mail`, `Data/ExtraDialogue`… ; `DisplayName`/`Description` pour
    `Objects`, `BigCraftables`, `Weapons`, `Shirts`, `Pants` ; `DisplayName`
    (+ `Name`) pour `Locations`, `FruitTrees`, `Buildings` ; `FarmAnimals` 5
    champs (`ShopDisplayName`, `BirthText`…) ; `Characters.DisplayName` et
    `FriendsAndFamily` ; `Shops` → `Owners[].ClosedMessage` et
    `Dialogues[].Dialogue` ; `WorldMap` → `Tooltips[].Text`, `MapAreas[].ScrollText` ;
    `SpecialOrders` → `Objectives[].Text` ; `PassiveFestivals` → `DisplayName`,
    `StartMessage` ; `Minecarts` → `Destinations[].DisplayName` ; films →
    `SpecialResponses.*.Text` ; CJB Cheats Menu, UnlockableBundles. Les anciens
    formats à barres obliques 1.5 ont leurs index (`ObjectInformation` 4-5,
    `Quests` 1-3 et 9, `Hats` 1 et 5, `Furniture` 7, `NPCDispositions` 11…).
  - **Événements** : une regex (`speak`, `splitSpeak`, `textAboveHead`,
    `message`, `question`, `quickQuestion`, `end dialogue`) n'extrait que le
    texte entre guillemets ; une valeur qui porte déjà `i18n` est sautée.
  - **Défauts relevés** : `action.lower == "EditMap".lower()` (méthode comparée
    à une chaîne) — la branche `EditMap` (`SetProperties.Default/Failure`)
    ne s'exécute **jamais** ; `CraftingRecipes` est classé mais `deal_str` n'a
    pas de branche pour lui (`crafting_recipes()` jamais appelée) — ses noms ne
    sont jamais extraits ; la signature de jetons `trait()` compte
    `${…}` comme un jeton comparé à l'identique — le sélecteur de genre, que le
    français réécrit légitimement (mémoire `gender-selector-is-not-a-token`),
    y serait une erreur. Notre `TranslationTokens` reconnaît `%mot` + chiffres
    de façon générique, là où `trait()` énumère 17 substitutions.
  - **Contrôles de réponse d'IA** (`check/AdvancedChecks.py`) : nombre de lignes
    conservé, jetons présents, réponse identique à l'original (similarité de
    Jaccard), reste de texte source — idées pour le lot IA du hub.
  - **Mesure sur le parc** (136 packs CP actifs, règles ci-dessus, `Include`
    et `Load` suivis, changements `When: Language` sautés) : **4 800** chaînes
    affichées écrites en dur hors `{{i18n}}`, dont **4 092 déjà en français**
    (East Scarp, entre autres, a reçu une traduction qui écrit dans ses
    assets), **233 en anglais** et 475 indécidables (noms courts). Les 233
    anglaises tiennent dans **11 packs**, dont **192** dans un seul
    (`[NPC] Lucy Artifact Store`). Leçon pour C3-T2 : « en dur » ne veut pas
    dire « en anglais » — il faut juger la langue du texte, ce que Transtar ne
    fait pas.
- **Internationalization** (Nexus 21317, v0.6, 2026-05-10) — éditeur i18n servi
  **dans le jeu** sur `localhost:8018`, mise à jour à chaud. Notre hub édite hors
  jeu ; rien à reprendre, sinon l'idée du rechargement à chaud — que SMAPI offre
  déjà par sa commande console `reload_i18n`.
- **AutoTranslator** (Nexus 35031, v2.0.2, 2025-09-09) — traduction IA des i18n
  depuis le jeu (OpenAI, DeepSeek, Anthropic, Gemini), mises à jour
  incrémentales. Recouvre le hub (DeepL, IA locale) ; rien de neuf, la structure
  `i18n/default/` est déjà lue par `I18nLocaleResolver`.
- **Developer Tool — i18n Translator** (Nexus 21920) — déjà relevé : mémoire
  `stardew-i18n-translator-reference`.

### Relevé du 2026-10-10 — huit écarts, un catalogue en retard

`check_sources.py` : 8 sources bougées. UltraSmooth, Radiance et Stardropium
décompilés depuis les archives gardées et le parc (`ilspycmd`, rien exécuté) ;
les trois sont **en pause** sur le parc.

| Source | Écart | Décision |
|---|---|---|
| `mod/ultrasmooth` | 2.4.6 → 2.4.15 ; le catalogue A5-T7 avait mesuré **2.4.1** | diff 2.4.1 → 2.4.15 : +14 méthodes nommées, −2 (`Game1.allocateLightmap`, `Game1.updateDebrisWeather`), plus `Monster.update` par balayage dynamique (2.4.8). Les 19 méthodes du catalogue sont **toutes encore patchées** — les lignes existantes restent vraies. **Recoupements nouveaux** : avec Radiance 2.3.1, `SpriteBatch.Draw` ; avec Stardropium 0.2.2-beta, `ArgUtility.SplitBySpaceAndGet`, `FishingRod.distanceToLand`, `ItemQueryResolver.TryResolve`. Mise à jour de `PerformanceOverlap.swift` **proposée, pas faite** (code de l'app : test, gate, release). 2.4.11-2.4.13 sans journal : le diff est la seule trace |
| ↳ sauvegardes | `SpaceCoreSaveOptimizer` (2.4.9) remplace par sa propre traversée `SpaceCore.Patches.SaveGamePatcher.FindAndRemoveModNodes`, sous `EnableFastSaveEngine` **actif par défaut** | elle saute 14 branches de listes primitives (`mailReceived`, `stats`, `options`…) où un nœud `Mods_*` est improbable : **à surveiller**, pas un défaut constaté. `EnableSpaceCorePrewarm` existe toujours, défaut `false`. Autres options neuves actives par défaut : `EnableInstantSaveSlotLoad`, `EnableContentPatcherOptimizer`, `EnableSpaceCoreOptimizer`, `EnableMapMemoryOptimizer`, `EnableSmartCpuAffinity` (Windows seul) |
| ↳ Radiance | la 2.4.7 garde un préfixe sur `SDVRadiance.ParticleSystem.AdvanceTo` | la méthode existe dans Radiance 2.3.1 (`internal bool AdvanceTo(int, float)`) : le patch porte |
| `mod/radiance` | 2.2.6 → 2.3.1 ; catalogue mesuré sur 2.2.1 | journal lu. La 2.3.1 sauve sa config par `helper.Data.WriteGlobalData("config-backup")` (données SMAPI, hors du dossier) et ne la restaure **que si `config.json` manque** — nos mises à jour ne l'effacent jamais : pas d'interaction avec les configs par profil (B3-T5) |
| `mod/event-studio` | 1.0.0 → 1.0.2 | journal lu ; l'app n'en dépend pas |
| `smapi/blacklist` | 20 → 21 mods | le cache de l'app (2026-10-09 23:25) porte déjà les 21 ; balayage direct du parc : **aucun** UniqueID ni `Auto_Alchemistry.bat` de la liste |
| `ui-framework-source` | la release suivie devenait `GiantCropFertilizerContinued/v1.0.1` | **sonde corrigée** : dépôt multi-projets, `tag_prefix: "UIFramework/"` et `path: "StardewUIFramework"` — release `UIFramework/v1.8.3` inchangée ; 3 commits du dossier (tests, Codacy), aucun changement de schéma |
| `i18n-translator` | v2.2.0 → v2.3.0 | jetons protégés inchangés (« Protected-token checks still apply »). Idée à peser pour le hub : une valeur d'une seule espace marque une traduction **vide voulue** (suffixe à supprimer) |
| `JuniGrid` | v1.2.5 | idées à peser : dépendance par l'id de page de la table *Requirements* (pas par mot-clé) ; refus d'installer quand deux mods partagent un nom d'affichage mais pas l'UniqueID, sans toucher à l'installé ; « réessayer » réutilise l'archive déjà téléchargée |
| `fork/StarHubFR` | v1.58.0 → v1.61.1 | nos propres publications |

### Relevé du 2026-10-15 — six écarts, une règle de jetons revue

`check_sources.py` : 6 sources bougées. Les deux mods de performances ont un
journal lu, **pas encore décompilés** : leurs nouvelles DLL ne sont ni sur le
parc (les deux sont en pause, en 2.4.17 et 2.3.2) ni dans les archives gardées,
et le téléchargement de l'API Nexus rend 403 sans compte Premium. À décompiler
dès la mise à jour posée par l'app (l'ancienne DLL restera dans
`Backups/ModInstalls`).

| Source | Écart | Décision |
|---|---|---|
| `mod/ultrasmooth` | 2.4.17 → **2.5.0** (Nexus, 2026-10-15 12:12) | journal lu : version majeure — préchauffage d'un `GameMenu` « fantôme » pendant le chargement de partie, accrochage de l'outil à la grille, garde-fou des cinématiques, cache de recettes, accélération des huttes de Junimo, refonte du menu de config en 7 pages, F9 (benchmark interne) retiré. **À décompiler** : le préchauffage touche au chargement de partie, terrain du piège déjà connu du préchauffage SpaceCore ; le catalogue des recouvrements (A5-T7) sera à remesurer |
| ↳ vérification de mise à jour | l'app ne proposait pas la 2.5.0 | **pas un défaut de l'app.** Dernière vérification à 12:45, 33 min après la parution ; à 15:50, smapi.io la propose, et un rejeu fidèle de la requête de l'app (946 entrées, 7 lots, ancres filtrées par `isExpressibleVersion`) la trouve, sans lot vidé. Prochaine vérification automatique au terme du TTL de 12 h ; le bouton « Vérifier » passe outre. ⚠️ Un premier rejeu qui envoyait les ancres brutes (« 1.01 », DeliciousInStardew) vidait le lot d'UltraSmooth : c'est le filtre de l'app qui l'évite — rejouer l'app, pas une approximation |
| `mod/radiance` | 2.3.2 → 2.3.3 | journal lu : rendu à résolution réduite des effets quand la fréquence chute (réglage « Lighter soft effects »), étoiles sur l'eau la nuit, échelle de rendu automatique par défaut pour les nouvelles installations, gels corrigés sur les cartes graphiques lentes. À décompiler avec UltraSmooth |
| `i18n-translator` | v2.5.0 → v2.5.1 | **règles des jetons revérifiées contre le jeu 1.6, Content Patcher et Mail Framework Mod** (`tokens.rs` +764 lignes, `protectedTokens.ts` +335). Beaucoup d'écarts passent de bloquants à simples avertissements — un `#$b#` perdu ou ajouté (le jeu découpe lui-même les longs textes), une page `#$e#`/`#$k#`, un jeton de valeur manquant comme `[FarmName]`, un `{0}` répété — et quelques cas deviennent bloquants : `#$b#` remplacé par `#`, tout changement de page dans un texte à `$1`, `$c` ou `$d` découpé, `[]` vide ajouté, clé ou nom traduit dans `[LocalizedText …]`. Les lettres ne comptent que le texte avant le premier `[#]`. **Notre `TranslationTokenCheck` bloque tout écart de compte** : plus strict qu'eux sur les cas devenus avertissements, et il bloque déjà une clé traduite (le jeton change de texte). Écart à peser, pas à recopier : à mesurer contre le jeu, comme nos règles `$y` (voir ROADMAP **C3-T9**) |
| `JuniGrid` | v1.2.7 → v1.2.8 | dépendances : le numéro de page Nexus d'abord, les liens de la description d'un pack parent en quatrième source ; la version affichée ne vient plus que du paquet et **n'est plus réécrite dans le manifeste de l'auteur** (le défaut relevé à notre audit du 2026-10-01, abandonné chez eux) ; pastille et compteur de mises à jour lus sur la même preuve |
| `save-editor` | `e63d67c` → `8cc6452` | édition des statistiques des babioles (niveau, cadences) par la graine de génération, recherche d'objets dans tous les coffres. Rien à reprendre : notre éditeur de parties ne touche ni aux objets ni aux coffres |
| `fork/StarHubFR` | v1.62.0 → v1.66.0 | nos propres publications |

### Relevé du 2026-10-19 — sept écarts, un catalogue rattrapé

`check_sources.py` : 7 sources bougées. Les deux mods de performances sont
décompilés et comparés, sans rien exécuter : UltraSmooth 2.5.0 et 2.6.1 depuis
les sauvegardes d'installation, 2.6.2 et Stardropium 0.3.0 depuis le parc, où les
deux sont en pause. Détail et verdict :
[`audit-ultrasmooth-2.6.2.md`](audit-ultrasmooth-2.6.2.md).

| Source | Écart | Décision |
|---|---|---|
| `mod/ultrasmooth` | 2.5.0 → **2.6.3** sur Nexus ; le parc porte **2.6.2** | journal lu de 2.6.0 à 2.6.3, delta 2.5.0 → 2.6.2 décompilé (la 2.4.17 n'est plus gardée, la 2.6.3 n'est pas installée). **Le piège SpaceCore des sauvegardes a un correctif** : un postfix sur `SpaceCore.Api.RegisterSerializerType` vide le cache de sérialiseurs à chaque type enregistré. Mais la 2.6.1 remettait `EnableSpaceCorePrewarm` à `true` par défaut (revenu à `false` en 2.6.2) : la clé reste interdite, le `config.json` du parc l'écrit à `false`. D2-T6 : les deux chemins sont intacts. Index spatial de la 2.4.17 inchangé, toujours actif sur le parc |
| ↳ éditeur de config | « 60 FPS (Enhanced) » retiré en 2.6.2, rendu en 2.6.3 | la fixture de l'éditeur reste la capture 2.3.8 : rien à toucher. i18n : 320 → 345 clés `config.*` |
| `mod/stardropium` | 0.2.9-beta → **0.3.0**, sans journal (Nexus s'arrête à 0.2.2-beta) | 13 fichiers : détection Android, préchargement des données retiré (la clé `true` du parc ne fait plus rien), cache Fashion Sense retiré, ralentisseurs de PNJ plus prudents, finalizer qui avale les `KeyNotFoundException` de `Grass.draw`. Ligne mémoire, message basse mémoire et clés D2-T5 intacts |
| ↳ catalogue A5-T7 | remesuré sur UltraSmooth 2.6.2, Stardropium 0.3.0, Radiance 2.3.4 | **le relevé ne lisait que les `typeof(...)`** : cinq méthodes typées par `TypeByName` manquaient à Stardropium × UltraSmooth (traversée SpaceCore, itérateur `getSaveEnumerator`, deux setters TMXTile, index de Farm Type Manager), cinq balayages dynamiques et `Object.draw` à Radiance × UltraSmooth. `MachineGroup.Automate` entre en conditionnelle chez StardewOptimizer × UltraSmooth : l'audit 2.4.1 croyait UltraSmooth sur `MachineGroup.Tick`, qui n'existe pas. `PerformanceOverlap.swift` mis à jour |
| `mod/radiance` | 2.3.3 → 2.3.4 | journal lu : correctifs de rendu, sans effet ici. La 2.3.4 décompilée pour le catalogue seulement, pas comparée à la 2.3.2 |
| `JuniGrid` | v1.2.8 → v1.2.9 | recommandations d'auteur sur l'accueil Nexus (filtre GraphQL par téléverseur), fermeture des processus restants du jeu, blocage au démarrage. Rien à prendre |
| `save-editor` | `8cc6452` → `ea39559` | page « Farm » (nom de la ferme et marge copiés dans **chaque** fermier, options de création verrouillées), lots par pièce. Leur `whichFarm: number \| string` confirme notre lecture (`SavePlayerFields.parse`) ; rien à prendre |
| `ui-framework-source` | `pushed_at` seul | aucun commit dans le dossier suivi |
| `fork/StarHubFR` | v1.67.0 → v1.71.0 | nos propres publications |

### Relevé du 2026-11-02 — douze écarts, un moteur de sauvegarde binaire

`check_sources.py` : 12 sources bougées. Journaux lus par `--fetch-changelogs`,
commits lus par l'API GitHub. UltraSmooth 2.7.2 et PureBinarySave 1.0.7 décompilés le
jour même, rien exécuté : [`audit-ultrasmooth-2.7.2.md`](audit-ultrasmooth-2.7.2.md). Sur le parc, UltraSmooth
2.7.2, Radiance 2.4.5 et PureBinarySave 1.0.7 sont posés **en pause** ; Modern
Config Menu 2.3.4 est actif.

| Source | Écart | Décision |
|---|---|---|
| `mod/ultrasmooth` | 2.6.3 → **2.7.2** ; catalogue A5-T7 mesuré sur **2.6.2** | journal lu de 2.6.6 à 2.7.2, **décompilé** (2.7.0 et 2.7.2). Le catalogue des recouvrements n'avait pas bougé côté UltraSmooth : ses 20 méthodes communes avec Stardropium sont toutes encore là ; c'est Radiance qui ajoute deux méthodes d'éclairage à leur paire. Deux constats pour l'app : l'étalement du changement d'heure **contourne le point d'accroche de la sonde** (X139), et `EnableSmapiOptimizer` **réécrit le journal SMAPI** en fusionnant les lignes répétées (X140). La 2.6.6 pose en plus deux GC complets et une restitution mémoire au système au coucher |
| ↳ PureBinarySave | « sister mod » annoncé en 2.6.6, branché en 2.6.7 | publié : voir la ligne suivante. UltraSmooth suspend ses propres accélérations de sauvegarde quand PureBinarySave est en mode de comparaison XML |
| `mod/pure-binary-save` *(nouvelle)* | [Nexus 54266](https://www.nexusmods.com/stardewvalley/mods/54266), palmhacker13, **1.0.7** (paru le 2026-10-22, « (Test) » dans le titre) ; **décompilé** (1.0.6 et 1.0.7) | **remplace le format disque des parties** : au coucher, la partie s'écrit dans un `.bin` (le même XML, compressé en Brotli) et le XML principal ne reçoit qu'un talon ; le vrai XML n'est recopié qu'**environ 6 s après le réveil**, en tâche de fond (`EnableDeferredXmlMirroring`, `XmlMirrorDebounceSeconds: 6`), et le chargement lit le `.bin` en priorité. Option `EnablePureDiskMode` : **plus aucun XML écrit**. Confirmé à la décompilation : le chargement lit le `.bin` **dès qu'il existe**, sans comparer de date. **Sans SpaceCore (observé sur Mac Apple Silicon), le `.bin` n'est pas réécrit au coucher** (relevés de la sonde du 2026-11-01 ; cause la plus probable, non établie : son crochet sur la méthode générique du jeu n'est jamais appelé) : chaque chargement ramène la partie au jour de sa migration, et la commande de retrait écrase le XML à jour par cet état — le « jour 1 » signalé. Toute écriture de l'app dans le XML (éditeur de partie, inventaire, retrait des mods absents) est donc ignorée puis écrasée (**X138**) ; et remettre le mod en marche après des jours de jeu sans lui recharge le `.bin` périmé. Pendant la fenêtre du talon, la page Parties lisait un fermier « Unknown » (corrigé par X138 : l'app lit alors le `.bin`). Nos sauvegardes et restaurations copient le dossier entier, `.bin` compris : celles-là restent cohérentes. Ses accélérations de chargement (cache d'assets dans le dossier de la partie, invalidations Content Patcher regroupées, feuilles de tuiles à la demande) ne le font entrer dans **aucune paire** du catalogue A5-T7 : une seule méthode commune par défaut avec Stardropium, une avec Loading Optimizer. Journal lu de 1.0.2 à 1.0.7 : il **touche au contenu** malgré la page (« ne modifie pas les objets ») — débris vides retirés des bâtiments avant la sauvegarde (1.0.4), « nettoyage automatique » pour réduire la taille (1.0.5) ; et la **1.0.7 corrige les données de mods SpaceCore mal sauvées par la recopie XML** : jusqu'à la 1.0.6, le XML recopié n'était donc pas fidèle au `.bin`, la classe des A1-T8/T9. Aucun `.bin` dans les parties du parc au relevé. **1.0.8 et 1.0.9 (relevé du 2026-11-03, non décompilées)** : l'auteur corrige l'écriture au coucher « sur certaines configurations (profils sans SpaceCore, ou macOS) », ajoute des contrôles de synchronisation et sécurise `pbs_revert` / `pbs_revert_all` ; la 1.0.9 corrige un plantage au coucher (`InvalidOperationException`). L'alerte critique de l'app ne vise plus que les versions antérieures à 1.0.8 |
| `mod/radiance` | 2.3.4 → **2.4.5** | journal lu : nouveau menu F6, mouillage du sol refait, lumière des fenêtres. Deux points : les réglages masqués « restent masqués à travers les mises à jour » — emplacement non dit (si c'est dans le dossier du mod, classe §6) ; une API laisse d'autres mods **proposer des looks** sans écrire dans ses réglages. Décompilée pour le catalogue : `LightSource.Draw` et `GameLocation.drawLightGlows` rejoignent la paire avec UltraSmooth (15 méthodes), `LightSource.Draw` celle avec Stardropium (5) |
| `mod/modern-config-menu` | 2.2.7 → **2.3.4** | journal lu. La 2.3.3 demande de **supprimer l'ancien dossier avant d'installer** (des DLL laissées par les versions ≤ 2.3.0, dont `StbImageSharp.dll` retirée en 2.3.2, cassent le chargement) : c'est ce que fait déjà `.overwriteWithBackup` — confirmation, rien à changer. Nouvelle clé `ScrollEngine` (`Classic222` par défaut) |
| `mod/event-studio` | 1.0.2 → **1.1.1** (le parc reste en 1.0.2, en pause) | journal lu : atelier « Lab », bibliothèque personnelle d'actions en fichiers `.svesaction` — emplacement non dit (classe §6 si c'est le dossier du mod). L'app n'en dépend pas |
| `mod/keybind-sheet` | nouvelle source, 1.0.1 | aucun journal publié |
| `mod/hotkey-hub` | 0.1.0 → aucune version | smapi.io ne résout plus `Nexus:53820` depuis la mise à jour du 2026-10-24 (version Nexus « 1 ») : état relevé, pas alerte — voir sa ligne au §5 |
| `JuniGrid` | `10f426f` → `4d1d936`, 19 commits, sans release | **passe sous GPL-3.0** (`fd05955`, 2026-10-21) : ses idées se relèvent, son code ne se reprend pas. Corbeille de mods (voir, restaurer, supprimer définitivement), vérification SHA-256 des composants téléchargés, préparation de la signature de code. Rien à prendre : notre suppression passe déjà par la Corbeille du Mac |
| `i18n-translator` | `f800e9a` → `7dcfce9`, 3 commits | glossaire du jeu revu (choix de menus de `Strings/Locations` retirés, fêtes, lieux et bâtiments ajoutés) et outil en ligne de commande. Jetons protégés inchangés |
| `save-editor` | `ea39559` → `6546ce9`, ~45 commits | vague de PR fusionnées le 2026-10-23. **#153** : des noms comme `007` ou `1e3` étaient relus comme des nombres et réécrits `7` ou `1000` ; la qualité d'un objet était appliquée deux fois au prix. Vérifié chez nous : `SavePlayerFields` garde les noms en texte, et notre éditeur d'inventaire n'écrit que `stack` et `itemId` — pas exposés. **#137/#149** : validation d'une partie à l'ouverture et avant l'export (version `1.6`, `uniqueIDForThisGame`, argent en `int` 32 bits, statistiques en `uint`, date lisible) : liste de contrôles à peser pour notre éditeur, rien d'engagé |
| `gmcm-source`, `ui-framework-source` | `pushed_at` seul | aucun commit dans les dossiers suivis |
| `fork/StarHubFR` | v1.71.0 → v1.71.1 | notre propre publication |

### Relevé du 2026-11-04 — cinq écarts, la sonde vérifiée en jeu

`check_sources.py` : 5 sources bougées. Journaux lus par `--fetch-changelogs`,
commits lus par l'API GitHub. Noms internes de Modern Config Menu 2.4.0 et
inscriptions de PureBinarySave 1.0.10 relus dans les DLL du parc, rien exécuté.
Sur le parc : Modern Config Menu 2.4.0, PureBinarySave 1.0.10 actifs, UltraSmooth
2.7.4 en pause, sonde 0.9.31.

| Source | Écart | Décision |
|---|---|---|
| `mod/pure-binary-save` | 1.0.9 → **1.0.10** | journal lu, inscriptions relues. Le mod s'inscrit désormais **aux deux menus**, MCM puis GMCM : 15 réglages et 4 sections de chaque côté. La sonde lit GMCM d'abord et ignore l'entrée MCM d'un mod déjà vu : deux titres de section changeront à la prochaine capture (« Asset Caching & World », « Diagnostics & A/B Testing »). La capture de la 1.0.9 (2026-11-03, sonde 0.9.31) est la **première preuve en jeu** de la lecture MCM : 15 réglages, 4 sections, 15 aides |
| `mod/modern-config-menu` | 2.3.4 → **2.4.1** (parc 2.4.0) | journal lu : refonte visuelle, options complexes GMCM (2.4.0), clavier virtuel redimensionnable (2.4.1). `ModEntry.Instance`, `Registry`, `All`, `Manifest`, `Settings` et les champs lus sont intacts en 2.4.0 ; pas encore lus en jeu sur cette version. Deux lectures de la sonde corrigées en 0.9.32 : `KeybindSetting.Get` ne rend que le premier bouton (il faut `GetKeybindList`) et `ColorPickerSetting` expose `Getter`, pas `Get`. Le second ne change rien à l'écran : les couleurs du parc sont des objets dans `config.json`, et l'éditeur ne rapproche que des feuilles |
| `mod/ultrasmooth` | 2.7.3 → **2.7.4** ; le journal Nexus va jusqu'à **2.7.5** | journal lu. 2.7.4 : correctifs de compatibilité (Fishing Assistant 3, Tractor Mod), ramassage d'objets. 2.7.5 : l'étalement du changement d'heure s'étend à Content Patcher, Farm Type Manager, SpaceCore et Automate, actif par défaut, ce qui confirme X139 ; sommeil profond des PNJ hors écran, minuteurs de sol et de cultures. Remesure du catalogue A5-T7 : ligne suivante |
| `mod/ultrasmooth` | 2.7.4 → **2.7.5**, posée en pause sur le parc le jour même | **décompilée**, comparée à la 2.7.2 : 214 → 216 appels `Patch`, aucun littéral retiré. Les deux ajouts sont `GameLocation.performTenMinuteUpdate` (saute les intérieurs vides, gardé par `EnableMod`) et `OnUpdateTicked` de Fishing Assistant. Aucun des cinq autres mods du catalogue ne patche la première : **les paires A5-T7 ne changent pas**. Nouvelle clé `EnableSmartSchedule`, vraie par défaut. `measuredVersion` passe à 2.7.5 dans `PerformanceOverlap` |
| `save-editor` | `6546ce9` → `584cdf0`, 23 commits | grossesse du conjoint, question du bébé, couples de joueurs (`farmerFriendships`, `NextBirthingDate`), chemins de sauvegarde copiables. Notre éditeur ne lit aucun de ces champs : rien à prendre |
| `mod/mld-keybind` | journal jamais lu | aucun journal publié pour la 0.2.0 |
| `fork/StarHubFR` | v1.71.1 → v1.72.0 | notre propre publication |

### Relevé du 2026-11-05 — quatre écarts, rien à reprendre

`check_sources.py` : 4 sources bougées. Journal d'UltraSmooth lu par
`--fetch-changelogs`, commits et journal de JuniGrid lus par l'API GitHub. Sur le
parc : UltraSmooth 2.7.6 en pause, Modern Config Menu 2.4.1, sonde 0.9.34.

| Source | Écart | Décision |
|---|---|---|
| `mod/ultrasmooth` | 2.7.5 → **2.7.6** | journal lu : correctif d'entrée sur écrans à haute fréquence (clic droit en rafale sur une rangée de machines, culture mangée par erreur), anti-rebond de 80 ms sur le dépôt en machine et de 250 ms contre le repas. **Décompilée**, comparée à la 2.7.5 : 217 appels `Patch` contre 216. Seule cible neuve : `Game1.didPlayerJustRightClick`, préfixe de `ZeroLagInputEngine`. Le dépôt en machine, déjà patché, gagne un postfix. Aucun des cinq autres mods du catalogue ne cite ces méthodes : paires inchangées, catalogue passé à 2.7.6 |
| `JuniGrid` | `4d1d936` → `e305f62` | version 1.3.0 : téléchargement par blocs avec reprise et md5, connexion Nexus dans l'app, écriture atomique, nettoyage des fichiers d'une ancienne installation. Son blocage des retours de version vise son propre installateur, pas les mods. Rien à reprendre pour l'instant |
| `save-editor` | `pushed_at` seul | aucun nouveau commit sur la branche par défaut (dernier : `584cdf0`, boutons d'emplacement de partie) |
| `fork/StarHubFR` | `d0e2911` → `7e33ec9` | nos propres commits |

### Relevé du 2026-11-11 — neuf écarts, une paire du catalogue change

`check_sources.py` : 9 sources bougées, `nexus/manifestes-fichiers` d'abord vu
injoignable. Vérifié ensuite : **l'hôte ancien `file-metadata.nexusmods.com` ne sert
plus les manifestes** — 404 sur ItemBags 3.1.0, pourtant toujours listé par Nexus avec
la même `uri`, et sur sa 3.1.1-beta1 ; le format récent répond. Le cache local montre
156 manifestes anciens lus le 2026-09-28, rien depuis. Effet dans l'app : « Nettoyer
les anciens fichiers » perdait en silence les versions au format ancien, et chaque 404
posait une marque crue pour toujours. Corrigé : le 404 ancien n'est plus mis en cache
et lève `legacyUnreadable`, que la feuille dit ; la sonde relève désormais le 404
comme une valeur (`http_ancien` 200 → 404, écart assumé) au lieu de tomber en
« injoignable » avec la partie récente. Journaux lus par `--fetch-changelogs`.
UltraSmooth 2.8.4 décompilé le jour même, rien exécuté :
[`audit-ultrasmooth-2.8.4.md`](audit-ultrasmooth-2.8.4.md). Sur le parc :
UltraSmooth 2.8.4 et PureBinarySave 1.0.10 **actifs**, Radiance 2.4.7 et Stardropium 0.3.0 en pause.

| Source | Écart | Décision |
|---|---|---|
| `mod/ultrasmooth` | 2.7.6 → **2.8.4** (journal lu de 2.7.9 à 2.8.4) | **décompilée**, comparée à la 2.7.6 : 217 → 228 appels `Patch`. Neuf : l'horloge (`Game1.UpdateGameClock`, `Game1.Update`), le co-op (`Multiplayer.UpdateEarly/Late`, `Farmer.UpdateIfOtherPlayer`), et le module Content Patcher, déjà présent, s'étend (`UpdateContext`, `OnTimeChanged`, `LoadSourceImage`). Retiré : `Game1.didPlayerJustRightClick`. `EnableLocationTimeSlicing` passe à **`true` par défaut** : l'étalement des lieux hors écran prolonge X139 (déduit, non mesuré). **Catalogue A5-T7 : une paire change** — `ClockTickOptimizer`, sans garde, patche désormais `GameLocation.timeUpdate`, conditionnelle jusqu'ici : Stardropium × UltraSmooth passe à 21 méthodes partagées. Les 42 autres méthodes du catalogue sont toutes encore patchées. **Recouvrement neuf hors catalogue** : `GameContentHelper.InvalidateCache` (SMAPI), patchée aussi par PureBinarySave 1.0.10 (actif, `EnableCpBatching` vrai) — deux prédicats d'invalidation composés, une méthode commune, sous le seuil. **Le « rate-limited error logging » de la 2.8.0 est `ErrorOnce`** : 44 sites qui écrivent une fois par session, **en TRACE** — ces exceptions ne comptent plus dans les Alertes ni l'historique d'erreurs. Littéral des résumés inchangé : **X140 tient**. `measuredVersion` à 2.8.4 ; Radiance re-décompilée en 2.4.7 (cibles identiques), passée à 2.4.7. Détail : [`audit-ultrasmooth-2.8.4.md`](audit-ultrasmooth-2.8.4.md) |
| `mod/radiance` | 2.4.5 → **2.4.7** | journal lu : 2.4.6 corrige des shaders (Clear Glasses), 2.4.7 corrige une régression **Android** — hors de nos relevés. Re-décompilée pour la remesure du catalogue (ci-dessus) |
| `mod/hotkey-hub` | 0.1.0 → **0.1.2** (lu jusqu'à 0.1.0) | journal lu : vue clavier, fixes d'affichage, et le dédoublonnage manuel/scanné d'une même fonction (deux enregistrements comptaient comme conflit). En pause sur le parc, rien à prendre pour KeybindScanner aujourd'hui — le pattern à revoir quand le chantier raccourcis rouvrira |
| `JuniGrid` | v1.2.9 → **v1.3.2** (v1.3.3 le lendemain) | notes de version lues (v1.3.0 à v1.3.3, GPL-3.0 : idées seulement). **Repris en idée : la vérification d'intégrité des téléchargements** (leur contrôle md5 par morceau) → `NexusArchiveIntegrity`, contre l'empreinte d'archive du manifeste Nexus du fichier téléchargé ; mesurée sans fausse alerte sur 224 archives du parc. **Relevé, à décider : les « packs de remplacement »** (archives sans manifeste copiées dans le dossier d'un autre mod, gardées en copie et reposées après une mise à jour de l'hôte) — ce que l'app fait déjà pour les traductions françaises seulement. **Signalé par eux, vérifié chez nous** : la dépendance d'un fork qui garde l'`UniqueID` de l'original (StardewUI Continued) — voir la note sous ce tableau. Écarté : contournement Cloudflare et 12 connexions (leur téléchargement Windows par le site), catégories |
| `Stardrop` | v1.10.4 → **v1.11.0** | notes lues : alerte quand la vérification des mises à jour échoue (chez nous depuis la 1.60), `UpdateKeys` Nexus sans casse (déjà le cas, vérifié dans `NexusFallbackCheck`, `SmapiUpdateRequest`, `ZipModInfo`), thèmes. Rien à reprendre |
| `Stardrop-NativeMac` | commits seuls | suivi passif |
| `save-editor` | ~30 commits | travaux de leur V2, non publiés : historique annuler/rétablir, **météo du lendemain** et arrosage par la pluie. Notre éditeur ne touche pas à la météo : idée relevée, de confort ; l'annuler compte peu, nos sauvegardes avant écriture font retour arrière |
| `gmcm-source` | `pushed_at` seul | aucun commit dans le dossier suivi |
| `fork/StarHubFR` | v1.72.0 → v1.73.1, commit `f6cd99e` | nos propres publications (les incompatibilités déclarées par un mod) |

**Dépendance d'un fork au même `UniqueID` (vérifié le 2026-11-11).** L'annuaire des
dépendances manquantes ne lit que le dump Pathoschild : `focustense.StardewUI` y mène
à la page 28870, l'original abandonné, dont le dernier fichier principal est la 0.6.1.
Le parc a le fork `0.6.4-unofficial-mushymato.1` (page 43861, même `UniqueID`), et deux
mods exigent ≥ 0.6.3/0.6.4-unofficial. Si StardewUI manquait, « Installer la
dépendance » poserait la 0.6.1 et SMAPI refuserait ces deux mods : l'app ne lit pas
`MinimumVersion`. Le dump n'a qu'un identifiant en double (`none`) : l'écrasement
« la dernière entrée gagne » ne mord pas en pratique.


## 6. Mods du jeu observés — la convention `config.*`

Références du domaine, pas des dépendances : aucun code de ces mods ne vit
chez nous. Elles sont là parce que notre **éditeur de config** lit une
convention dont ces mods sont l'origine et le corpus — étudiés le
**2026-09-04** depuis les archives de `mods tests/` (gitignoré), pas depuis
les pages Nexus. L'audit approfondi (décompilation comprise) vit dans
`docs/audit-mods-config-perf.md`.

**La convention.** Un mod SMAPI configurable enregistre ses options auprès
d'un menu générique (l'API `IGenericModConfigMenuApi`) et résout
**lui-même** ses libellés dans son i18n, selon les clés nées des exemples
GMCM : `config.<clé>.name` / `.tooltip`, et par extension
`config.<clé>.choice.<valeur>`, `config.<clé>.button`,
`config.section.<id>.title` / `.desc`, `config.category`. Notre éditeur lit
ces clés **statiquement**, jeu éteint — voir la mémoire
`mod-config-schema-sources`.

Mesuré dans les DLL (scan UTF-16) : `ModernConfigMenu.dll` porte « Generic
Mod Config Menu detected » et « not installed; nothing to import » — c'est
un front alternatif qui **importe les enregistrements GMCM** — et zéro clé
`config.*` en propre ; `UltraSmooth.dll`, elle, compose ses clés
elle-même (« Modern Config Menu detected. Registering… »). La convention
vit dans les i18n des mods, pas dans les menus : c'est pourquoi une lecture
statique peut exister, et pourquoi elle survit aux remplacements de front.

| Mod | Identité | Ce qu'on en tire |
|---|---|---|
| [**Generic Mod Config Menu**](https://www.nexusmods.com/stardewvalley/mods/5098) — spacechase0, 1.16.0 | `spacechase0.GenericModConfigMenu` · Nexus 5098 · [source](https://github.com/spacechase0/StardewValleyMods) (monorepo, **surveillé**) | **l'origine de la convention `config.*`** que notre éditeur lit pour ses libellés |
| [**Modern Config Menu**](https://www.nexusmods.com/stardewvalley/mods/49437) — palmhacker13, 2.1.0 | `palmhacker13.ModernConfigMenu` · Nexus 49437 | la preuve que la convention survit à un changement de front : même i18n, autre UI. Sa 2.1.0 (changelog lu le 2026-09-10) écrit `data/mod_history.json` **dans son propre dossier** ; or notre mise à jour (`.overwriteWithBackup`) supprime le dossier avant réextraction, snapshot limité à `config.json` + `i18n/*.json` — ce fichier meurt. Régénérable (le mod redécouvre au lancement suivant), et l'ancien dossier entier reste dans la sauvegarde `beforeUpdate` : aucun changement de code, mais la **classe** « mod qui garde des données runtime dans son dossier » est à surveiller — un mod dont la donnée ne serait pas régénérable perdrait sur toute mise à jour StarHubFR. Journaux lus jusqu'à **2.1.6** (2026-09-23) : sa **2.1.3 rend les boutons souris M4/M5/M3 bindables** dans tous les champs raccourcis — les configs du parc vont porter des `MouseX1`/`MouseX2`/`MouseMiddle`, jetons que notre `SButtonTable` porte déjà (KeybindGrammar.swift) ; la 2.1.4 importe en plus les enregistrements GMCM **retardés** (Automate), que notre lecture statique des DLL voit de toute façon sans besoin de règle |
| [**UltraSmooth**](https://www.nexusmods.com/stardewvalley/mods/50971) — palmhacker13, 2.1.3 | `palmhacker13.UltraSmooth` · Nexus 50971 · dépend de MCM · **installé sur le parc** | **le corpus de test de l'éditeur** : 115 clés `config.*` à la 2.1.3 (41 `.name`, 41 `.tooltip`, 11 `.button`, 16 de section, 4 `.choice`) plus une clé maison `.gmcmGuide` — **359 à la 2.9.23** (relevé du 2026-12-27 : 138 `.name`, 158 `.tooltip`, 11 `.button`, 34 de section, 10 `.choice`, 8 hors gabarit) ; porte aussi un `i18n/th.json` (hub thaï). Perf : `us_analyze` est un **profil de soi** (top 5 de ses propres moteurs) ; l'outil profond est la boîte noire **`us_trace`** (60 s, rapport au journal SMAPI **et** fichier dans le dossier du mod) — aucun patch Harmony chez les autres mods. Audité : [`audit-perf-analyzers.md`](audit-perf-analyzers.md) |
| [**Faster Menu Load**](https://www.nexusmods.com/stardewvalley/mods/41564) — ZeroXPatch, 1.5.0 | `ZeroXPatch.FasterMenuLoad` · Nexus 41564 | même auteur que le SMAPILogDoctor crédité §3 ; une des 13 dépendances du SLO ; **seul des cinq non installé** sur le parc |
| [**Stardew Loading Optimizer**](https://www.nexusmods.com/stardewvalley/mods/50153) — neoiw, 1.0.0 (source : 0.5.0-rc.18) | `neoiw.StardewLoadingOptimizer` · Nexus 50153 | orchestrateur de 13 mods de performance ; son téléchargement « Source Code » est un **exemple complet d'intégration GMCM côté mod** (`GenericModConfigMenuIntegration.cs`). Sa 1.0.0 **décompilée le 2026-09-29** (analyse complète §5) : les 13 dépendances sont désormais `IsRequired: false` — le constat « manifeste intégriste » ci-dessous ne vaut plus que pour la 0.5.x auditée ; **en pause sur le parc** |
| [**SinZational Speedy Solutions**](https://www.nexusmods.com/stardewvalley/mods/37301) — SinZ, 1.1.0 | `SinZ.SpeedySolutions` · Nexus 37301 · **installé sur le parc** | membre de deux paires du catalogue des recouvrements de perf (A5-T7, `PerformanceOverlap.swift`) : `ModContentManager.LoadRawImageData` avec Loading Optimizer et Stardropium, `TMXFormat.Load` avec Loading Optimizer ; Stardropium patche aussi son propre postfix **Cache disque** (`cache/`, 979 fichiers, 121 Mo le 2026-09-30, options TBin/image toutes actives) : relevé stable d'une session à l'autre (886 cartes demandées, 199 en mémoire, les 5 mêmes cartes SVE recalculées à chaque fois). Son préfixe `TMXFormat.Load` porte le chargement des cartes lui-même (12,6 s en S1→S2), pas un surcoût. Le mettre en pause ou vider `cache/` reconstruit 121 Mo à la session suivante : une comparaison D5-B qui l'enjambe voit sa dispersion gonfler, d'où le seuil mesuré par comparaison (option 4). |
| [**Profiler**](https://www.nexusmods.com/stardewvalley/mods/12135) — SinZ, 2.0.0 | `SinZ.Profiler` · Nexus 12135 · [source](https://github.com/SinZ163/StardewMods/tree/main/Profiler) (monorepo SinZ163, **surveillé**) | **la télémétrie que le chantier D1 parse** : `[BigLoop] In total, it took {0:N}ms handling …` (chaîne mesurée dans la DLL). Ses packs de contenu étendent le profilage **par déclaration** (`{Type: "Duration", TargetType, TargetMethod}`). **Installé sur le parc mais en pause** (`.Profiler/`) — sa détection doit regarder les mods en pause, pas seulement les actifs. **Déclaré incompatible avec la sonde StarHubFR** (2026-09-29, `KnownIncompatibilities`) : les deux posent les mêmes minuteurs, actifs ensemble chacun gonfle ce que l'autre mesure — alerte quand les deux sont actifs, écartable. Le zip 2.0.0 de `mods tests/` embarque le `Profiler.pdb` : les symboles de débogage sont là si le format de log doit être vérifié plus finement. **Code relu le 2026-09-29 (§5)** : mécanique du transpileur, seuils, ce que la 3.0-alpha5 ajoute (et qu'il ne faut pas installer) |
| [**SDV-Radiance**](https://www.nexusmods.com/stardewvalley/mods/49397) — phuicmt, 1.7.6 | `phuicmt.SDVRadiance` · Nexus 49397 · `GitHub:PHUICMT/SDV-Radiance` · dépendance GMCM optionnelle · **installé sur le parc** | suite graphique lourde (bloom, color grading, sun shafts, ombres directionnelles, reflets) ; son diagnostic perf est **`FrameCost`** : 14 parties de rendu mesurées CPU **et** GPU (requêtes timer OpenGL), 6 frames les plus longues découpées `ours / not ours` avec deltas GC et `arrival+N` ; **`radiance_report`** écrit `~/Documents/Radiance-Dumps/radiance-report.txt`. Aucune attribution aux autres mods — « not ours » reste un lot. Audité : [`audit-perf-analyzers.md`](audit-perf-analyzers.md). Nexus **2.3.x** (journal lu le 2026-09-23, le parc reste en 2.2.5) : vague de stabilité dont la **2.3.4** — son pré-warm des sérialiseurs SpaceCore **figeait l'initialisation avant l'enregistrement des types custom des mods**, crash de sauvegarde « type not expected » au coucher : exactement la classe de types C# orphelins des **A1-T8/T9**, provoquée par un mod du parc ; la 2.3.5 retire le LOD herbe expérimental et désactive sa télémétrie de rendu par défaut |
| [**Easy Access Buttons**](https://www.nexusmods.com/stardewvalley/mods/53328) — Yadm, 1.0.4 + Auto Patcher 1.0.1 | `Yadm.EasyAccessButtons` + `Yadm.EasyAccessButtons.AutoPatcher` · Nexus 53328 · **installés sur le parc** | une colonne réglable à la place de la pile de boutons d'inventaire, et six patchs par réflexion qui déplacent les boutons de Chests Anywhere, Convenient Chests 2, Convenient Inventory, UI Info Suite 2 Alternative, Unlockable Bundles et Qi's Perfection Tracker ; son API publique (`AddButton`/`Reserve`/`GetBounds`/`SetSettings`) est le contrat que l'axe E devra décrire quand il listera les boutons d'un mod. Audité : [`audit-easyaccess-1.0.4.md`](audit-easyaccess-1.0.4.md) (2026-10-22, décompilé, rien exécuté). **Défaut réel trouvé en jeu le jour même** : `ChestsAnywherePatch.OptionOn` et `ConvenientChestsColumn` appellent `AccessTools.TypeByName` **dans des délégués de visibilité par frame** — or le `TypeByName` d'Harmony 2.3 est sans cache (deux passes sur tous les types de tous les assembly à chaque appel) — sur le parc (592 DLL) : gels de ~8 s et RAM 1,2 Go à chaque coffre ouvert ; remède `patches.json` : `ChestsAnywhere: false`, `ConvenientChests2: false`. **Leçon générale** : un coût « par appel » qui croît avec la taille du parc est invisible à l'audit statique d'un petit échantillon — le mesurer en jeu |

Deux constats de lecture, mesurés :

- **Le manifeste du SLO contredit son README** (constat du 2026-09-04, sur
  la 0.5.x) : les 13 dépendances y étaient toutes **requises** (`IsOptional`
  absent de chacune), alors que le README présente Content Patcher, SpaceCore
  et GMCM comme « optional integrations, not required dependencies ». **Sa
  1.0.0 a corrigé** : les 13 sont désormais `IsRequired: false` (manifeste
  décompilé le 2026-09-29). SMAPI applique le manifeste — c'est lui qui
  fait foi sur le disque.
- Cinq des six sont **installés sur le parc** (tous sauf Faster Menu Load ;
  Profiler y est **en pause**) : leurs mises à jour relèvent donc du
  vérificateur de l'app. Les six **versions** sont néanmoins surveillées par
  `check_sources.py` (sonde `smapi-mod`) : les pages Nexus renvoient **403**
  aux clients non-navigateurs (Cloudflare, mesuré sur urllib et curl le
  2026-09-04) et l'API v1 exigerait la clé du Trousseau — l'oracle est
  smapi.io, avec la grammaire exacte de `SmapiUpdateRequest` (lot d'un,
  `platform: "Mac"`). Les sources **code** suivent leurs monorepos GitHub :
  GMCM (spacechase0), FasterMenuLoad (ZeroXPatch, entrée `log-doctor`) et
  Profiler (SinZ163, entrée `profiler-source`).

**UI Framework** ([Nexus 52945](https://www.nexusmods.com/stardewvalley/mods/52945),
`6135.UIFramework`, 1.8.0, paru le 2026-09-26 ; sources
[6135/StardewValleyMods](https://github.com/6135/StardewValleyMods), GPL-3.0) —
suivi par `mod/ui-framework` et `ui-framework-source`. Bibliothèque de menus :
un pack Content Patcher y écrit en JSON une page de réglages complète dont les
champs se lient à un état (`"Bind": "config.volume"`). Si ces pages remplacent
l'enregistrement GMCM d'un pack, ses options échappent au relevé
`gmcm-options.json` de la sonde (D4-T7) comme à la convention `config.*` de
notre éditeur. Installé **en pause** sur le parc (avec deux exemples) : à
décompiler, et à mesurer sur un pack réel qui l'exige, avant d'en tirer une
règle.

### 6 bis — Les choix que les DLL déclarent par leurs types *(2026-09-15)*

Le lecteur vit désormais **dans l'app** : `DotNetMetadata` +
`DotNetAssemblyOptions` (Swift pur, Foundation seul) relisent les tables
de métadonnées des DLL du mod à l'ouverture de son éditeur — un mod
nouvellement installé ou mis à jour est couvert sans release, avec cache
par empreinte de DLL (`GmcmLiveOptionsStore`, `DllOptions/` dans le
dossier de données). **`tools/gmcm_options.py`** (venv : `dnfile`) devient
l'**oracle** : c'est lui qui a validé le lecteur Swift sur le parc
(122 mods comparés, 0 écart, sonde jetable supprimée) et reste le moyen
de rejouer la mesure. Son dataset `assets/gmcm-options.json` reste
embarqué comme filet quand aucune DLL ne se lit.

Variance du format **mesurée avant écriture** (455 DLL du parc) : 0 stream
non compressé `#-`, 26 DLL en index de heap 4 octets (les deux largeurs
sont réellement exercées), aucune table d'indirection non vide (détectée
et refusée). La fixture des tests est produite par **le vrai producteur**
(`dotnet build`) et porte les pièges du format : dernier TypeDef et
dernière entrée de PropertyMap (plages qui finissent au bout de la
table), enum d'un assembly référencé, struct à constantes sans `value__`,
backing fields non littéraux. Chaque garde a été prouvée par sabotage —
deux d'entre elles n'étaient observables que par des tests directs sur la
grammaire (le sabotage restait vert sur la fixture).

Pourquoi cette source : **MCM (in-game) connaît les valeurs autorisées et
les bornes min/max parce que les mods les déclarent à son API au
lancement** — hors jeu, la déclaration se lit dans les métadonnées, sans
décoder l'IL : la **`PropertySig`** de `Config.Placement` porte le type
(`Stillbloom.PlacementRule`, TypeDef **interne**), et les valeurs sont les
champs **littéraux** de l'enum. Les enums externes (`SButton`, TypeRef)
sont des touches, exclus naturellement — C4-T10 les traite déjà.

**Le filtre de pertinence** (relevé corrigé le jour même) : une propriété
n'entre dans les propositions que si **sa clé existe dans le config.json
du mod**. Sans lui, les enums internes des libs embarquées gonflaient le
dataset de types qui ne sont pas des réglages (AccordSettings : deux DLL,
`Status`/`Kind` absents de son config ; 122 mods/588 champs avant filtre,
**33 mods/63 champs après** — et 33/33 mods dont chaque valeur courante
tombe dans sa liste, vérifié sur le parc). Sans config.json — mod jamais
lancé — l'éditeur n'affiche de toute façon aucun réglage : le filtre suit
exactement ce que l'éditeur peut éditer.

**Reste à prendre** : les listes passées en littéraux à l'API GMCM
(`SetAllowedValues`) et les **bornes min/max** des `AddNumberOption` —
là, il faut décoder l'IL des méthodes d'enregistrement.

**Deuxième usage, A5-T6 (2026-10-08)** : le même lecteur lit le tas `#US`
(littéraux de chaîne, UTF-16 LE, §II.24.2.4) et les noms complets des
`TypeDef`, imbrication comprise par `NestedClass` (0x29) — d'où les
tailles de ligne étendues de 0x18 à 0x29 (§II.22). `HiddenCodeDependencies`
rapproche les deux : un littéral nommant un type d'un seul autre mod est
une dépendance cachée. Oracle : un script Python/`dnfile` jetable ; sur le
parc, **523 DLL, 0 illisible, 161 paires, mêmes noms des deux côtés**. Le
cas par cible a été relu dans le C# décompilé (`ilspycmd`). Fixture
`HiddenRefsAssembly`, produite par `dotnet build` (source en commentaire).

---

### 6 ter — Quand un mod écoute ses touches *(2026-10-03)*

**MCM** (Modern Config Menu, `GetKeybindConflictReason`) et **Keybind Radar**
comptent un conflit dès que deux réglages portent la même combinaison :
aucun ne sait qu'un raccourci peut être inactif à certains moments. MCM n'a
que trois exceptions : une combinaison avec une touche de modification ne
heurte jamais les contrôles du jeu, les mods de remap sont écartés, et les
contrôles du jeu sont lus dans `Game1.options` (réglage réel).

Pour savoir quels partages sont sans risque, on a **lu le gestionnaire de
touches** de chaque mod en conflit sur le parc (DLL installées décompilées
par `ilspycmd`). Le relevé vit dans `assets/keybind-contexts.json`
(`KeybindContexts`, Core) : contexte d'écoute (`world`, `ownMenu`,
`ownMode`, `eventReplay`…), touche d'activation exigée (`requires`), touche
maintenue (`held`), avec la preuve tirée du code. **Un mod absent vaut
« partout »** : seul un contexte relevé retire un conflit.

Règles générales, sans table :
- une touche de modification seule (Ctrl, Maj, Alt, ⌘) **maintenue** ne
  compte pas : nom de réglage « Modifier » / « ModKey », ou `held` relevé ;
- dans un menu (ou un rejeu), le jeu n'écoute que ses contrôles de menu
  (`menuButton`, `cancelButton`) ; dans un mode propre, aucun.

Piège relevé : **Alt n'est pas toujours tenu.** Let's Move It ouvre son
menu sur Alt droite seul (`ModMenuKey.JustPressed`, aucun menu ouvert) —
une touche comme une autre. Convenient Inventory (`IsFavoriteItemsHotkeyDown`)
et UI Info Suite 2 Alternative (`IsDown`) tiennent la leur.

Mesure sur le parc : 38 problèmes avec l'app précédente (`HEAD~1`), 19 après. Restent, probablement
réels (à confirmer en jeu) : Ctrl + 1 à 7 (Wallet Tools / Sword & Sorcery),
1-4 de Mailbox Menu, All Chests Menu, Farm Computer Todo contre la barre
d'objets, G (Fish Helper UI / Stardew Gallery), V et la manette (Convenient
Chests 2 / Convenient Inventory / Chests Anywhere, tous sur le menu de coffre).

Limite connue : une touche maintenue sort de l'index entier, donc ne heurte
pas non plus une touche qui part **seule** sur le même bouton (MCM ne l'écarte
que des contrôles du jeu). Seul cas du parc : les textures de débogage de
Content Patcher (Ctrl seul), actives avec `EnableDebugFeatures` uniquement.
Le correctif propre — ne lever la paire que si les deux sont tenues — est
hors périmètre.

**Les contrôles du jeu réels** (`GameControlPreferences`, 2026-10-03). Relevé
dans `Stardew Valley.dll` : en solo, une partie chargée pose
`Game1.options = loaded.options`, puis `SaveDefaultOptions()` les écrit dans
`~/.config/StardewValley/default_options` — les contrôles de la dernière partie,
remaps de GCSR compris (il réécrit `Game1.options` au chargement par
`changeInputListenerValue`, qui remplace l'entrée `[0]` et garde la souris).
`startup_preferences` porte un `<clientOptions>` qui ne sert qu'au joueur
invité (`saveClientOptions`) : secours seulement. Forme :
`<moveUpButton><InputButton><key>Z</key><mouseLeft>false</mouseLeft>…`, `None`
ne lie rien. Sur le parc : 18 problèmes contre les défauts, 12 contre les
contrôles réels — GCSR vide la touche de l'outil, de l'action et de la barre
d'objets, les conflits avec la barre tombent.

Règles à condition (même date) : `enabledBy` (Mailbox Menu : `ModKey` n'est lu
que sous `MenuOnMailbox`), et `requires` jugé en **combinaison** quand la
touche exigée est assignée — Let's Move It (Alt + clic droit, bouton retenu par
`Input.Suppress`), Wizardry (le sort retient sa touche). `unless` annule la
règle : avec `MultiSelect`, Let's Move It ne retient plus le clic.

**L'outil** : `tools/keybind_contexts.py` (stdlib seule) rejoue le relevé
hors app. Il préfiltre les mods à touches par une grammaire SButton sur
`config.json`, décompile l'`EntryDll` du manifeste avec `ilspycmd` (cache
par chemin + mtime, écrit puis renommé), et laisse **le C# trancher** : une
clé n'est une touche que si la DLL la déclare `SButton`/`KeybindList`/`Keys`
(la grammaire seule prenait `RadioLocation` ou `Scope` pour des touches).
Il relève ensuite chaque lecture — `X.Key.JustPressed()`, `e.Button ==
X.Key`, `Input.IsDown(X.Key)` — et les gardes visibles au-dessus dans la
même méthode. Sortie : `report.md` à lire + `candidates.json`. Il
**propose**, il ne décide pas : une règle n'entre dans le dataset qu'après
lecture humaine du C#. Il dit aussi les entrées du dataset devenues
périmées (mod parti) et les manifestes illisibles — un décapage naïf des
commentaires coupait `"https://smapi.io/schemas/…"` au `//` et perdait
**241 mods en silence**, dont Sword & Sorcery. Premier passage sur le parc
(2026-10-03) : 1 163 manifestes (composants et mods en pause compris), 169 passés au C#, 152 déclarent des touches
(504 réglages), 0 échec ; 381 réglages ont au moins une lecture reconnue,
les autres passent par une variable ou un tableau (les emplacements de
Sword & Sorcery) — à lire. Les mods des conflits restants y sont tous ;
leurs gardes restent **à lire** avant tout verdict (la fenêtre ramasse les
`if` au-dessus sans tenir compte de l'imbrication — All Chests Menu, par
exemple, montre une garde de menu propre sur `SwitchButton`).

Limite : la preuve se rattache au nom de feuille ; des réglages homonymes
(`ShortcutKey` de chaque couche de Data Layers) partagent les mêmes lectures.

Effet de bord découvert : la liste remap comparait des UniqueID au **dossier**
du mod et ne s'appliquait jamais dans l'app ; l'éditeur de config passait
l'UniqueID et se signalait en conflit avec sa propre rangée. Les deux
passent désormais par l'id du dossier, et l'UniqueID par `ModScan.uniqueId`.

## 7. Pistes d'intégration ouvertes

Consignées en `docs/ROADMAP.md` §4 (les ouvertes) ou dans
`docs/roadmap-archive.md` (les livrées), avec leur mesure :

- ~~**X56** — les champs `unofficialUpdate`, `warnings` et `abandonedReason` du
  dump Pathoschild ne sont pas décodés.~~ **Corrigé le 2026-09-04** :
  `unofficialUpdate` est décodé et vaut le statut `unofficial` quand aucun statut
  n'est posé — 63 des 67 entrées qui le portent n'en ont pas, et le filet se
  taisait sur 4 mods du parc que smapi.io déclare `Unofficial`. `warnings` et
  `abandonedReason` mesurés puis écartés ; le filtre de plateforme qui manque au
  premier est ouvert en **X58**.
- ~~**X57** — la bascule en masse agit sur le parc entier alors que son
  bouton vit dans une liste filtrée et paginée.~~ **Corrigé le 2026-09-04** :
  la règle de cadrage vit dans le ViewModel (`mods(matching:)` +
  `scopedMods(from:scope:)`), liste et bascule en dérivent — voir l'archive.
Fait dans la même passe : le piège `platform` est désormais documenté dans
`SmapiUpdateRequest.swift`, à côté des trois autres champs capables de vider un
lot en silence, et surveillé par `check_sources.py`.

---

## 8. Mesures à ne pas refaire

Relevées le 2026-09-04, sur le parc réel
(`/Applications/Stardew Valley.app/Contents/MacOS/Mods`) :

- **1 096 manifestes**, 1 090 `UniqueID` distincts, **0 illisible**.
- **142 manifestes portent un BOM UTF-8**, tous lus correctement — le piège
  documenté dans `CLAUDE.md` disait l'inverse et était faux (voir son entrée
  corrigée).
- **0 manifeste hors UTF-8.**
- 949 dossiers de tête : **79 actifs, 870 en pause**.
- **1 collision `X` / `.X`** : `[CP] Seaside Sounds` — deux mods, deux auteurs.
- **30 `i18n/th.json`**, dont **22 sous un dossier en pause**.
- Dump Pathoschild : **941 484 octets**, 4 720 mods.
- smapi.io : `apiVersion` sans effet sur le résultat, `platform` sensible à la
  casse, `v2.0`/`v3.0`/`v4.0` équivalents.
