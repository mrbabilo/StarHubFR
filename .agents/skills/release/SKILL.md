---
name: release
description: Use when cutting a StarHubFR release — bumping CHANGELOG (Keep a Changelog) and running release.py.
---

# Release StarHubFR

## 1. CHANGELOG

`CHANGELOG.md` suit **Keep a Changelog**. Avant de tagguer :

- Déplacer les entrées de `## [Unreleased]` vers une nouvelle section versionnée
  `## [X.Y.Z] - YYYY-MM-DD`.
- Regrouper sous `Added` / `Changed` / `Fixed` / `Removed`.
- Préserver l'historique pré-fork (1.0.0 → 1.0.9) déjà présent.
- Le `CHANGELOG.md` est copié dans le bundle par `build_app.py` (visible dans l'app).

## 2. Les deux numéros de version

`Info.plist` en porte deux, qui ne servent pas à la même chose :

| Clé | Rôle | Qui l'incrémente |
| --- | --- | --- |
| `CFBundleShortVersionString` | la version que l'utilisateur lit (`1.12.1`), celle que date le CHANGELOG et que reprend le tag | **à la main**, une fois par version |
| `CFBundleVersion` | compteur monotone que macOS et Gatekeeper comparent — avance à chaque bundle qui sort, même deux fois pour une même version affichée | **`release.py`**, automatiquement |

`release.py` incrémente `CFBundleVersion` **avant** le build (sinon le bundle
embarquerait l'ancienne valeur) et refuse de continuer si la clé manque ou n'est
pas un entier simple. `Info.plist` est donc modifié par le script : commiter ce
changement avec la release.

## 3. Builder puis publier

```bash
python3 build_app.py     # signe avec « StarHubFR Signature » si approuvé, ad hoc sinon
python3 release.py       # incrémente le build, rebuild, zippe, écrit SHA256SUMS, affiche la suite
```

Signature, `SHA256SUMS` et tags signés : `docs/SIGNING.md` (pas de notarisation,
décision du 2026-10-15). `release.py` ne publie rien (X150) : commiter `Info.plist`, puis tag
signé et `gh release create`, avec notes écrites à la main et `bundles/SHA256SUMS`.

Lire `release.py` avant de le lancer pour confirmer ce qu'il fait (zip, version,
destination). **Ne pousser / publier que sur demande explicite de l'utilisateur.**
