---
name: audit-code
description: Use when asked to audit StarHubFR source code file by file for bugs — Swift, SwiftUI, concurrency, Nexus/smapi.io/DeepL/LLM network clients, persistence, tests or build scripts — or to run "le prompt d'audit" on a named file or on StarHubTHViewModel.swift.
---

# Auditer le code de StarHubFR

**La consigne complète vit dans `docs/archive/prompts/prompt-audit.md`.** Ce skill ne la
recopie pas : il dit comment l'exécuter. Lire ce fichier **en entier**, en une
passe, avant tout constat — il porte l'ordre d'audit (phases 0 à 5), le
gabarit de sortie par fichier et les règles de filtrage.

## Déroulé

1. Lire `docs/archive/prompts/prompt-audit.md` en entier.
2. **Remesurer** son « CONTEXTE STRUCTUREL » (tailles, nombre de lignes, de
   fichiers, de `@Test`) : le code bouge chaque jour. Si un chiffre a dérivé,
   le dire en tête de rapport, et proposer de mettre à jour le prompt.
3. Faire la phase 0 : lire `AGENTS.md`, `CLAUDE.md`, `docs/DOMAINE.md`,
   `docs/ROADMAP.md` §4 et §11, `docs/roadmap-archive.md`,
   `docs/REFACTORING.md`. Rendre le résumé en 10 points.
4. Auditer le fichier désigné par l'utilisateur, sinon
   `StarHubTH/StarHubTHViewModel.swift`, avec le gabarit exact du prompt.
5. Avant de classer un constat en 🔴 ou 🟡, passer les **trois filtres**
   (règle 6 du prompt) : déjà numéroté `X<n>` dans la ROADMAP ou l'archive ?
   déjà mesuré et écarté ? démontrable sur le parc réel ou par un test rouge ?
   Sinon, il va en « pistes écartées ».

## Rappels qui coûtent cher

| Piège | Conséquence |
|---|---|
| Valider par `swift build` seul | Ne voit ni l'UI ni le ViewModel : le gate est `python3 build_app.py` |
| Mesurer le parc sous `/Applications/…` | Dossier vide : zéro, sans erreur. Le parc est sous `/Volumes/BABILOGAMES/JEUX EN COURS/Stardew Valley.app/Contents/MacOS/Mods` |
| Chercher `X<n>` dans la ROADMAP seule | §4 est vide ; les corrigés vivent dans `roadmap-archive.md` |
| Lancer `check_sources.py` ou réécrire `.sources-baseline.json` | Interdit pendant l'audit : un écart se signale |
| Proposer un correctif dans le ViewModel | F1-T2 : logique neuve dans `Stores/` ou `Models/` |
| Lancer l'app, prendre une capture | Interdit : la vérification GUI est déléguée à l'humain |

## Sortie

Le rapport suit le gabarit du prompt, un bloc `## 📁` par fichier.
Pour publier un nouveau constat, il prend le numéro `X<n>` suivant
(`grep -oE 'X[0-9]+' docs/ROADMAP.md docs/roadmap-archive.md | sort -V`).
Ne rien corriger ni pousser sans demande explicite.
