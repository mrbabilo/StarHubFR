---
name: audit-ux
description: Use when asked to audit or improve StarHubFR's UX/UI — merging redundant screens or features, sidebar reorganization, readability, visual hierarchy, highlighting important information, summary/dashboard screens, colors, typography, spacing, or button harmonization.
---

# Auditer l'UX/UI de StarHubFR

**La consigne complète vit dans `docs/archive/prompts/prompt-audit-ux.md`.** Ce skill ne la
recopie pas : il dit comment l'exécuter. Pour auditer **le seul onglet
« Performances »**, prendre `docs/archive/prompts/prompt-audit-ux-performances.md` à la
place : mêmes limites, périmètre resserré, trois tables en phase 1. Lire ce fichier **en entier** avant
toute proposition — il porte les phases 0 à 4, la charte de présentation à
trancher, les fusions candidates et le format de sortie.

## Déroulé

1. Lire `docs/archive/prompts/prompt-audit-ux.md` en entier, puis `docs/AUDIT_UI.md` (la
   grille de notation, à ne pas réinventer).
2. **Remesurer** l'état des lieux de la phase 4 (tailles de police
   littérales, couleurs nues, `padding` littéraux, styles de bouton) avec un
   motif qui exclut les commentaires. Le code bouge chaque jour ; signaler
   toute dérive et proposer de mettre à jour le prompt.
3. Phase 0 (lectures), puis **phase 1 : la table de conservation**. Une
   ligne par fonctionnalité, avec écran actuel, points d'entrée (barre
   latérale, menus, raccourcis, palette, menus contextuels, feuilles,
   `pending…Focus`) et condition d'affichage.
4. **S'arrêter après la phase 1** et attendre la validation de
   l'utilisateur avant les phases 2 à 4.
5. Phases 2 à 4 : notes par écran, fusions (hypothèses mesurées), charte de
   présentation, fiches d'amélioration, pistes écartées, ordre de livraison.

## Règle de conservation

Une fusion n'est recevable que si **chaque** ligne de la table garde un écran
cible **et** au moins un point d'entrée. Une ligne sans destination = la
proposition est rejetée, pas amendée à la marge.

## Rappels qui coûtent cher

| Piège | Conséquence |
|---|---|
| Déduire un comportement GUI du code | Hypothèse, jamais constat : chaque fiche finit par un scénario GUI que l'humain rejoue |
| Ignorer `AGENTS.md` §6 | « Mod Updates » toujours visible, pas de recherche dans la barre latérale : figé |
| Fusionner les managers de backup | Hors sujet (§5.6) ; seuls les écrans peuvent fusionner |
| Poser un état de détail puis changer d'onglet | Effacé : passer par un `pending…Focus` consommé dans `onChange(of: currentTab)` |
| Ajouter `default:` à un `switch` sur `SidebarDestination` | Rouvre le trou que l'exhaustivité ferme |
| Juger la mise en page sur le libellé EN | Le FR est plus long : pire cas = libellé FR le plus long, fenêtre étroite, ~1 000 mods |
| Migrer tous les littéraux d'un coup | Un lot = un écran ou un composant, compilé seul |
| Logique de navigation dans le ViewModel | F1-T2 : `NavigationStore` ou un type pur |

Ne jamais lancer l'app ni prendre de capture. Ne rien pousser sans demande.
