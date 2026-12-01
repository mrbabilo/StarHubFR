---
name: localization
description: Use when adding, renaming, or editing a user-facing string in StarHubFR — keeps the en/fr JSON files at key parity and wired through L10n.swift.
---

# Localisation StarHubFR (en / fr)

## Source de vérité

`assets/en.json`, `assets/fr.json` — un dictionnaire plat `clé → texte`.
`assets/*.lproj/Localizable.strings` sont **générés** par `build_app.py` (ne pas
les éditer à la main).

> L'UI est bilingue **en / fr**. Le thaï (`th.json`) était une locale d'UI en amont
> mais a été **retiré** à la création du fork — il n'existe plus de `assets/th.json`.
> (La fonctionnalité « Thai Translation Hub » — mods de traduction thaï — reste,
> elle ; c'est autre chose qu'une locale d'UI.)

## Ajouter / modifier une chaîne

1. Ajouter la **même clé** dans **les deux** fichiers `assets/{en,fr}.json` avec la
   traduction adaptée. `en` est la locale de référence.
2. Référencer la clé côté Swift via `L10n.swift` (voir les entrées existantes pour
   le motif exact).
3. Builder : `python3 build_app.py`. Il **valide la parité des clés** — toute clé
   manquante ou en trop dans une locale fait échouer le build avec
   `[ERROR] <locale>.json is missing/has extra keys`. Corriger jusqu'au `[SUCCESS]`.

## Règles

- Français : orthographe complète, accents et diacritiques obligatoires.
- **Français naturel, pas calqué sur l'anglais** (consigne de l'auteur,
  2026-10-18). Vaut pour les libellés, l'aide (`GUIDE.md`), le README, le
  CHANGELOG et les notes de version. Écrire comme on rédigerait en français,
  pas comme on traduirait une phrase anglaise. Calques relevés et repris :
  - « chaque conseil porte son bouton » → « chaque conseil s'accompagne d'un bouton » ;
  - « chaque ligne mène quelque part » → « un clic vers la solution » ;
  - « un profil qui s'est mal passé se signale » → « si l'activation d'un profil
    n'est pas allée jusqu'au bout, une pastille l'indique » ;
  - « le même geste est sur l'encart » → « le même bouton figure dans l'encart » ;
  - « s'écarte d'un pouce baissé » → « s'écarte d'un clic sur le pouce vers le bas » ;
  - « chaque bascule laisse un instantané » → « l'app enregistre l'état de vos
    mods avant chaque activation groupée ».
  Indices d'un calque : un objet inanimé sujet d'un verbe d'action (« la ligne
  mène », « la fiche s'ouvre sur celui qui sert »), « porter » pour « avoir »,
  « geste » pour « bouton » ou « action », un pronominal passif en série
  (« se signale », « se range », « se compare »).
  ⚠️ **La tournure seulement** : le vocabulaire que l'app affiche déjà
  (« Configs », « benchmark », « mod », « pack ») n'est pas en cause. Une
  francisation massive des libellés a été annulée par l'auteur le 2026-10-18 :
  ne pas la refaire sans demande.
- Ne jamais laisser une locale à la traîne : les deux JSON doivent avoir
  exactement le même jeu de clés.
- Sauvegarder les fichiers de langue avant refonte massive (le repo backupe déjà
  tous les fichiers de langue des mods, pas seulement `fr.json`).
