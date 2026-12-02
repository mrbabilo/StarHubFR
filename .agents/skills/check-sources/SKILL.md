---
name: check-sources
description: "Faire tourner et interpréter `check_sources.py`, le cliquet des sources externes de StarHubFR (API appelées, dumps téléchargés, projets dont le code est repris, relevé comparé à `.sources-baseline.json`). À invoquer dès que l'utilisateur mentionne « check sources », « sources externes », `.sources-baseline.json`, `docs/SOURCES.md`, un écart détecté par le script, une nouvelle version SMAPI/Nexus/Pathoschild relevée, ou demande de vérifier les sources avant une release ; aussi après toute modification d'URL, chemin d'API, en-tête ou constante de contrat externe (point 10 de la checklist AGENTS.md), et quand il faut décider d'un `--update` ou instruire un changelog (`--fetch-changelogs`, `--changelog-reviewed`). Le skill donne l'emplacement du dépôt, les commandes exactes (`--offline` obligatoire depuis un agent), la lecture des codes de sortie et la règle qui prime : un écart n'est pas un échec, on l'explique, on ne le tait jamais. Pas pour le cliquet des conventions Swift (`check_standards.py`), l'audit de code Swift, ni pour lancer l'app."
---

# Check sources — StarHubFR

Le script est `/Volumes/BABILODONNEES/GitHub/StarHubTH/check_sources.py`, à la racine du dépôt (le dépôt s'appelle StarHubFR sur GitHub, StarHubTH sur disque — garder les deux noms). S'il n'est pas présent, le dire et s'arrêter.

Ce que le script contrôle vit **hors** du dépôt : les API qu'on interroge (smapi.io, Nexus), les dumps qu'on télécharge (mods.jsonc, blacklist), les dépôts dont on suit les versions (SMAPI, l'upstream, les gestionnaires concurrents), les contrats de comportement (le champ envoyé est-il toujours accepté, la réponse a-t-elle toujours les clés qu'on décode). La carte et le raisonnement vivent dans `docs/SOURCES.md` — le lire avant de juger une source.

## Commandes

```bash
cd /Volumes/BABILODONNEES/GitHub/StarHubTH
python3 check_sources.py --offline    # DEPUIS UN AGENT : toujours cette forme
```

- **Depuis un agent, toujours `--offline`** : seuls les contrôles locaux tournent ; les sources injoignables sont reportées à part, pas comptées comme écarts. Le relevé réseau complet, c'est l'humain qui le lance quand il veut.
- `python3` (jamais `python`, absent du PATH). Lire le code de sortie direct : ne pas entourer la commande d'un `tail` qui masquerait le code.
- `--report` affiche le relevé sans juger (sortie 0). `--only MOTIF` ne sonde que les clés contenant MOTIF (ex. `--only smapi`).

Codes de sortie : `0` rien n'a bougé, `1` au moins une source a changé, `2` le script lui-même a échoué (référence illisible). Les **sources injoignables ne sont pas des écarts** : une panne de réseau ne se lit pas « SMAPI a sorti une version ».

## La règle qui prime : un écart est un signal, pas une faute

Une nouvelle version SMAPI n'est pas un bug ; c'est une chose à aller regarder. Le script dit ce qui a bougé, pas ce qui est cassé. Deux conséquences, inscrites dans AGENTS.md (point 10) :

1. **Expliquer l'écart, jamais le taire.** Pour chaque écart : identifier ce qui a changé côté source (release, changement de contrat, champ retiré), puis dire si ça affecte StarHubFR et à quel point (`used_by` de la source liste le code concerné). Une divergence expliquée dans le rapport ou le commit ; une divergence passée sous silence est une faute.
2. **`--update` ne fait jamais taire le script.** Il n'est passé qu'en connaissance de cause, après l'explication, comme décision délibérée visible au diff (`.sources-baseline.json` change). Si l'écart demande un changement de code (nouvelle version SMAPI, contrat Nexus cassé), le code d'abord, `--update` ensuite — jamais l'inverse.

Familles de sondes, pour savoir à quoi ressemble un écart :
- `repo` — dernière release et dernier commit d'un dépôt GitHub. Écart typique : version nouvelle, à comparer aux accroches internes qu'on utilise (listées dans le `role`).
- `http` — une URL qu'on télécharge : code HTTP et taille. Écart typique : l'hôte a bougé ou a disparu.
- `contract` — un comportement, pas une version. C'est la seule famille qui attrape la rupture **silencieuse** : HTTP 200 et une liste vide. Un écart `contract` se traite en priorité — il peut casser le parc sans bruit.

## Changelogs

Pour une source dont la version a dépassé le dernier journal instruit :
- `python3 check_sources.py --fetch-changelogs` — récupère et affiche les changelogs (API Nexus v2, sans clé). N'inscrit **rien** : c'est à la lecture de décider.
- Après lecture : `python3 check_sources.py --changelog-reviewed CLÉ=VERSION` (ex. `mod/modern-config-menu=2.1.2`). Volontairement séparé de `--update` : celui-ci assume un changement de version, il ne prétend pas qu'on a lu un changelog. Les deux se lancent séparément — le script le refuse sinon.

## Ajouter, retirer ou modifier une source

Une source = une entrée dans `SOURCES` (`check_sources.py`) avec sa clé, sa famille, son `role` (ce qu'on en tire) et son `used_by` (le code qui en dépend). Toute source nouvelle ou modifiée est décrite dans `docs/SOURCES.md` — le script et la doc vont par paires, ni l'un ni l'autre ne se met à jour seul. Puis `--update` une fois, en connaissance de cause.

## Limites

- Pas pour `check_standards.py` (le cliquet des conventions Swift) : autre script, autre baseline, autre logique (là, une nouvelle violation est une régression, pas un signal).
- Ne jamais lancer l'app ni prendre de capture pour « vérifier » une source : le script et les tests suffisent (règle AGENTS.md).
- Un écart `contract` (ex. `smapi.io/contrat`, `pathoschild/dump`) peut invalider des verdicts affichés au parc : en expliquer l'impact utilisateur, pas seulement la cause technique.
