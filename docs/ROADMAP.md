# Roadmap StarHubFR

> **Sources** :
>
> 1. `docs/archive/recherche-projets-open-source.md` (veille Perplexity : écosystème, comparaisons, risques) ;
> 2. **la liste de souhaits dictée par l'auteur du projet le 2026-07-30** — *source faisant autorité sur le périmètre*.
>
> **Réconciliée avec l'état réel du dépôt au 2026-07-30 (v1.10.0) ; dernière mise à jour le 2026-11-05 (dernière version publiée : v1.73.1).**
> **Statut** : document de travail. Les identifiants de tâche (`C1-T2`, `B3-T1`…) sont
> stables et peuvent être cités dans les messages de commit et les futures sessions.

---

## 1. Avertissement de lecture

**Ce document ne porte que ce qui reste à faire.** Les items terminés — leur récit,
leurs mesures, ce qu'ils ont écarté au passage — vivent dans
[`roadmap-archive.md`](roadmap-archive.md), et le §11 dit lequel s'y trouve. La
séparation date du 2026-09-04 : les items livrés occupaient **plus des deux tiers**
du fichier, et la question « que reste-t-il ? » s'y lisait à une ligne contre quatre.

⚠️ **Les cases traînent derrière le code.** C'est le piège numéro un de ce
document, et il s'est produit plusieurs fois en une semaine : une tâche livrée
reste `- [ ]` parce que le commit qui la livrait parlait d'autre chose.
**Avant de traiter un item ouvert, vérifier `git log -S` sur le symbole concerné
et lire le code** — pas la case.

**Ce qui fait autorité, dans l'ordre** : ce que l'auteur demande ; le code ;
`CHANGELOG.md` pour ce qui est publié ; ce document pour l'intention et l'ordre.
Un chiffre écrit ici a été mesuré à une date donnée — sur le parc de référence
(~1 060 mods), sauf mention contraire — et n'a pas été revérifié depuis.

**Les identifiants de tâche** (`X56`, `C4-T6`, `B3-T5`…) sont stables et cités
tels quels dans le code et les messages de commit. Un identifiant qui ne se
trouve plus ici est livré : le chercher dans l'archive.

---

## 2. Positionnement retenu

> **StarHubFR = gestionnaire de mods macOS francophone, qui prend au sérieux
> trois choses : la santé de la modlist, la traduction FR, et la lisibilité
> de ce qui est installé.**

- **Axe A — Diagnostic, fiabilité & compatibilité** : bissection guidée, dépendances,
  manifests corrompus, liste de compatibilité SMAPI distante.
- **Axe C — Traduction FR** *(différenciateur)* : couverture i18n, diff EN/FR, édition
  assistée de `fr.json`, hub multilingue.
- **Axe B — Ergonomie mods, profils & backups** : rendre exploitable ce qui existe déjà.
- **Axe D — Performance** : sonde StarHubFR (mod d'observation, essai du 2026-09-26) — elle remplace le mod *Profiler* (D1 clos le 2026-10-03), puis mutualisation.
- **Axe E — Packs, distribution & pédagogie** : packaging, rapport de modlist, doc, Nexus.
- **Axe F — Dette technique** *(transverse)* : découpage du God module, audit perf/sécurité,
  réactivité de la liste des mods (**F3**).
- ~~**Axe H — Cohérence UI**~~ *(transverse)* ✅ **clos le 2026-09-09** :
  généraliser à toute l'app le langage visuel établi par l'onglet Découvrir
  (axe G) — navigation regroupée, accueil tableau de bord, reskin écran par
  écran, bibliothèque de composants vivante.
- **Axe I — Expérience utilisateur** *(**débloqué** : H est clos)* : navigation
  optimisée et accessibilité en **capacités** — clavier, palette de commandes,
  VoiceOver.

**Règle de discipline reprise du document de veille** :
> *Chaque release ne sert qu'un seul axe principal, plus quelques correctifs gratuits.*

---

## 3. Table de réconciliation

La table qui appariait chaque demande de la liste du 2026-07-30 à une tâche a été
**déplacée dans l'archive** ([`roadmap-archive.md`](roadmap-archive.md)) : établie
contre l'état de la v1.10.0, elle n'a pas été tenue à jour et plusieurs de ses
états sont désormais faux — elle donne les configurations par profil « à faire »
alors que **B3-T5** est livré depuis le 2026-08-22. La rejouer demande de
confronter chaque ligne au code, ce qui est un travail à part entière.

Ce qui reste ouvert se lit directement : **§4** pour les correctifs, **§5** pour
les chantiers, **§7** pour la dette technique.

---

## 4. Correctifs identifiés — à traiter en premier

Ce ne sont pas des fonctionnalités : ce sont des choses cassées ou dégradées.

Les X1–X138 et X140–X158 vivent à l'archive, indexés au §11. X120–X127 (audit du delta du 2026-10-09, `docs/archive/audits-code/audit-delta-2026-10-09.md`)
ont été corrigés le jour même et sont partis à l'archive ; **X128** (page Quarantaine vide sous son badge) aussi, livré en v1.61.1 ;
**X129**, **X130** et **X131** (rejeté en vérif écran de X129) livrés le 2026-10-10.
**X132** et **X133** (audit du module Performances) livrés le 2026-10-11 ; **X134** et **X135** (audit du delta « mesure pilotée ») le 2026-10-14 ; **X136** (`config.json` livré jamais modifié, gardé à la mise à jour) le même jour ; **X137** (recherche du lot ZIP de traduction) le 2026-10-18.
**X140** (le résumé de lignes répétées d'UltraSmooth lu comme une entrée du journal), **X141** (restauration de configs jeu ouvert) et **X142** (réglages sans libellés avec Modern Config Menu) livrés le 2026-11-02 ; **X143** (raccourcis MCM réduits à leur première touche) le 2026-11-04.
**X138** (parties modifiées et PureBinarySave) clos le 2026-11-04 ; **X144** (mise à jour qui renaît) et **X145** (notes de Keybind Sheet, vérifié sans correctif) le 2026-11-05 ; **X146** (conflits prévus absents du badge, audit du ViewModel) **X147** (réouverture de la fenêtre pendant une mesure, audit de `StarHubTHApp`) **X148** (magasins oubliés par le renommage), **X149** et **X150** (`check_sources.py`, `release.py`), **X151** à **X153** (sonde : retour au titre, sauvegarde introuvable, aide des mini-stats), **X154** (partie de la mesure « après »), **X155** (⌘O depuis une fiche) et **X156** (`.rar` sur le Dock) le même jour.
**Vérifiés par l'auteur le 2026-11-05**, à l'écran et en jeu : X146 à X148, X151 à X155, sonde 0.9.37. X156 reste à confirmer sur un Mac sans The Unarchiver, VLC ni Simple Comic.
**X157** (inventaire qui effaçait les éléments `_…` de la partie) et **X158** (`SaveGameInfo` tenu à jour) livrés le 2026-11-27, à l'archive le 2026-12-27 ; **reste à valider en jeu** sur une partie réelle.
**Un correctif ouvert**, né d'un mod tiers (décompilation du 2026-11-02,
[`audit-ultrasmooth-2.7.2.md`](audit-ultrasmooth-2.7.2.md)) :

- [ ] **X139 — La sonde ne voit plus le coût du changement d'heure avec
      UltraSmooth.** Son `EnableTimeChangedPacing` (actif par défaut) appelle
      lui-même les gestionnaires `TimeChanged` des mods et en reporte une partie
      à ses propres mises à jour : le corps de `ManagedEvent<T>.Raise`, où la
      sonde mesure, ne tourne plus pour cet évènement. Ce coût est imputé à
      UltraSmooth. **Posé le 2026-11-02** : la paire sonde × UltraSmooth est
      une incompatibilité connue (`KnownIncompatibilities`), qui conseille
      d'éteindre l'option pendant les mesures ; elle s'écarte comme toute
      paire. **Reste** : c'est déduit du code, une capture doit le confirmer ;
      ensuite trancher entre garder cette alerte, marquer la mesure comme
      partielle, ou mesurer aussi les gestionnaires qu'UltraSmooth appelle.
      **Relu le 2026-11-04 sur la 2.7.5** : l'option reste vraie par défaut, et
      le journal de l'auteur dit l'étalement élargi à Content Patcher, Farm
      Type Manager, SpaceCore et Automate. La capture de confirmation compte
      donc davantage : la part de coût imputée à UltraSmooth peut grandir.
      **Relevé le 2026-11-18 sur la 2.9.2 décompilée** : l'option reste vraie
      par défaut et un correctif 2.8.x empêche une copie de configuration de
      l'éteindre — [`audit-ultrasmooth-2.9.2.md`](audit-ultrasmooth-2.9.2.md).

---


## 5. Roadmap par chantier

Effort : **S** ≈ une session · **M** ≈ 2–3 sessions · **L** ≈ chantier multi-sessions.

> **Les chantiers ne portent plus de numéro de version prévisionnel.** Ils en ont
> porté, et la réalité les a démentis trois fois : la v1.14.0 est partie sur
> l'ancrage des versions et non sur l'éditeur de traduction, la v1.15.0 sur
> l'éditeur et non sur les profils, la v1.16.0 sur le glossaire et l'IA locale et
> non sur le registre. Un numéro annoncé ici est une promesse que l'ordre des
> travaux ne tient pas — et une roadmap qui ment sur l'état réel ne vaut rien
> (§9). **Un titre ne porte un numéro que si cette version est sortie**, et le
> `CHANGELOG.md` reste le journal de ce qui est livré.

---

### Bissection guidée — **Axe A** · livrée en **v1.11.0**

> ✅ **Les 6 items de ce lot sont livrés.** Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

> **Changement d'ordre assumé** : la version précédente de cette roadmap plaçait la
> traduction FR en v1.11. La bissection passe devant parce que l'auteur l'a placée en
> tête de sa liste, qu'elle s'appuie sur une mécanique déjà en place
> (`applyProfileToFilesystem`), et qu'à ~900 mods une bissection à la main coûte des
> heures par incident. Voir §7 pour l'arbitrage.

#### A4 — Recherche dichotomique du mod fautif

> ✅ **Les 6 items de ce lot sont livrés.** Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.


#### Embarqués

Les correctifs **X2** et **X3** du §4 (X1 clos sans suite ; X4/X5/X6 livrés en v1.10.1),
plus **B1-T1** et **B1-T2**.

> ✅ **X4, X5 et X6 sont corrigés** et coupés en **v1.10.1** le jour même
> (la note « reste à couper » mentait depuis des mois, purgée le 2026-10-05).

**Risques** : manipulation massive de dossiers ; un abandon en cours de session ne doit
jamais laisser la modlist dans un état intermédiaire.
⚠️ **Dépendance croisée avec F1** : A4-T2 s'appuie sur la machinerie de profils, qui vit
dans le VM — 11 902 lignes au 2026-09-10 — que **F1-T1** désigne justement comme premier candidat à
l'extraction. Deux issues acceptables — soit l'état de session de bissection naît d'emblée
dans son propre type, soit **F1-T1** passe avant. À trancher au démarrage de la version,
pas à mi-parcours.
**Critère de succès** : identifier le mod responsable d'un plantage sur ~900 mods en une
dizaine d'essais guidés, et retrouver l'état initial exact à la fin.

---

### Hub de traduction FR, phase 1 : *diagnostic* — **Axe C** · livrée en **v1.13.0**, C2-T4 le 2026-09-08

Objectif : tenir la promesse du dépôt (« traduction en français ») **en lecture seule**,
sans risque d'écriture destructive.

#### C1 — Couverture de traduction par mod

> ✅ **Les 8 items de ce lot sont livrés.** Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.


#### C2 — Vue diff EN/FR

**Risques** : formats i18n hétérogènes (tous les mods n'ont pas de `default.json`) ; gros
mods (SVE ≈ milliers de clés) → calcul hors du thread principal.
**Critère de succès** : savoir en un coup d'œil quels mods installés sont traduits,
partiellement traduits ou pas du tout, sans ouvrir un seul fichier.

---

### Hub de traduction FR, phase 2 : *édition & assistance* — **Axe C** · **refermé le 2026-10-16** — rouvert le 2026-10-15 pour les règles de blocage des marques : **C3-T9** et **C3-T10** livrés ce jour-là, validés à l'écran (C3-T9 le jour même, C3-T10 le 2026-10-16), à l'archive et au §11 ; clos une première fois le 2026-10-02 *(C4-T13 complété ; C3-T2 pesé et non engagé, décision au cas. Les items cochés sont à l'archive et au §11 ; les derniers — C3-T2, C4-T13, C5-T1 — depuis le 2026-10-08.)*

C'est la version qui fait de StarHubFR autre chose qu'un Stardrop macOS.

> *Ce chantier est parti en trois : **P2a** l'éditeur (livré en v1.15.0), **P2b** le
> glossaire et l'IA locale (livré, dans `[Unreleased]`), **P2c** le lot JSON (livré,
> dans `[Unreleased]` ; l'export ZIP reste un livrable distinct, non planifié).
> Chaque tâche cochée porte sa version réelle.*

#### C3 — Éditeur `fr.json` assisté

> ✅ **Les 10 items de ce lot sont clos** — 9 livrés (**C3-T9** et **C3-T10** le 2026-10-15), **C3-T2** pesé le 2026-10-02 et non engagé. Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.


#### C4 — Éditeur de config lisible

> ✅ **Les 22 items de ce lot sont livrés** (C4-T13 le 2026-10-02, C4-T19 à C4-T22 le 2026-11-02, C4-T18 le 2026-11-05). Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.
>
> **À vérifier à l'écran** : le repli sur l'archive des captures (C4-T20). La capture du 2026-11-05 (sonde 0.9.33, MCM 2.4.1) prouve la lecture de MCM (PureBinarySave : 15 réglages, 4 sections, 15 aides), les raccourcis (84 comparés à `config.json` sur 107, aucun écart) et les valeurs par défaut de C4-T18 : 39 mods sur 47. Les 8 autres sont SMAPI, 6 packs de contenu et Convenient Inventory, dont les clés de `config.json` ne suivent pas ses champs en mémoire. L'auteur a validé à l'écran le 2026-11-05 le badge « Modifié » de C4-T18, l'éditeur rangé comme le menu (C4-T19), la page de la sonde 0.9.34 dans le menu du jeu et le fermier de la page Parties au réveil (X138). L'alerte sur un `.bin` périmé n'a pas eu de cas réel.

- [ ] **C4-T23 — Changements en attente dans l'éditeur** *(idée à peser)*. Idée
      tirée de MLD's Keybind : Annuler, Tout jeter et Appliquer, avec une seule
      écriture par fichier. Rien d'engagé.


#### C5 — Vue d'ensemble des traductions françaises

> ✅ **Les 2 items de ce lot sont livrés** (C5-T1 le 2026-09-24). Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

#### C6 — Signaux de demande de traduction — ❌ **abandonné le 2026-09-24 (mesure)**

Origine : panorama des canaux de traduction FR (2026-08-27), qui nommait un dépôt
`Pathoschild/SMAPI-ModTranslationClassifier` et des issues `needs:fr`. **Ni l'un ni
l'autre n'existe** : l'API GitHub rend 404 sur le dépôt et zéro issue `needs:fr` sur
tout GitHub (le seul dépôt voisin, `ModTranslationClassBuilder`, est un générateur de
code). La vraie source, trouvée par la page wiki `Modding:Translations`, est
**`StardewModders/mod-translations`**, label `needs: French`, mods désignés **par nom et
version seulement** (pas d'UniqueID). Mesure : **6** demandes françaises ouvertes au
total, la plus récente créée le 2025-01-03, aucune en 2026 (70 issues depuis 2019,
3 créées en 2025) ; **aucun** des 6 mods n'est dans le parc (recherche sur les `Name`
des manifestes). Une pastille qui ne s'allumerait jamais : **C6-T1 n'est pas livré.**
À rouvrir seulement si le dépôt reprend vie.

#### C7 — Ce que Translation Hub montre *(idées à peser, ajoutées le 2026-11-18)*

> Issu de la décompilation de **Translation Hub** (Nexus 55410, voir
> [SOURCES.md](SOURCES.md) §5 et sa note datée du 2026-11-18) : un hub i18n en
> jeu concurrent de l'axe C, qui fusionne en mémoire par un postfixe sur
> l'interne SMAPI. Rien d'engagé — la phase 2 reste refermée ; ces items ne
> s'ouvrent que si l'axe C rouvre. **C7-T1** et **C7-T2** livrés le
> 2026-11-19, à l'archive le 2026-12-27 ; restent C7-T3 et C7-T4.

- [ ] **C7-T3 — Compteurs par locale avant écriture** *(idée à peser)*. Leur
      fusion compte par locale les clés posées, **rejetées** (ensemble de
      jetons `{{…}}` divergent de l'original) et **manquantes** (clés de
      l'original absentes de la traduction). Notre éditeur juge les jetons à
      la saisie (`TranslationTokenCheck`) et la couverture de profil
      (`ProfileTranslationStore`) dit l'écart ; ce qui manque, c'est l'aperçu
      « ce que cette traduction ne couvrira pas » **avant** d'écrire. À peser
      avec C3-T2 (décision au cas).

- [ ] **C7-T4 — Association par score avec écart minimal** *(idée à peser —
      [Valley Keepsake](SOURCES.md), relevée le 2026-11-26)*. Leur
      appariement traduction → mod installé note chaque candidat (chemin
      identique 250, nom normalisé 100, dernier segment d'`UniqueID` 92,
      inclusion 78/72, jetons communs ≤ 65) et ne présélectionne que si le
      meilleur score atteint 90 **et** devance le deuxième d'au moins 15
      points ; sinon « à confirmer ». Pour nous : ajouter l'écart au premier
      candidat comme condition de C7-T1 (aujourd'hui seuil absolu de
      recouvrement ≥ 0,70) et le dernier segment d'`UniqueID` comme indice
      faible. Mesurer sur les 586 traductions du parc avant de toucher au
      seuil.
- [ ] **C7-T5 — Traductions absentes ou incomplètes, avec le nombre de clés**
      *(idée à peser — Valley Keepsake + constat du parc du 2026-11-26)*. Leur
      liste « traductions manquantes » est un simple filtre disque (un
      `i18n/` sans le fichier de la langue cible). Constat chez nous : le
      `fr.json` de Modern Config Menu 2.5.2 couvre 180 clés sur 223, celui
      d'UltraSmooth 2.9.6 230 sur 351 (`docs/audit-ultrasmooth-2.9.6.md`).
      **D'abord** vérifier à l'écran ce que le hub montre pour ces deux mods ;
      s'il ne dit pas « incomplète, N clés manquantes », l'ajouter. Recoupe
      C7-T3 (clés manquantes avant écriture).
- [ ] **C7-T6 — Compléter seulement les clés manquantes** *(idée à peser —
      même constat)*. Quand une traduction posée a pris du retard sur son
      `default.json`, proposer de traduire les seules clés absentes (moteur
      de traduction existant, jetons vérifiés par `TranslationTokenCheck`)
      sans toucher aux clés déjà traduites, avec backup et diff comme toute
      écriture du hub. Dépend de C7-T5.

**Risques** : c'est la version la plus exposée à la perte de données utilisateur (écriture
dans les fichiers des mods). Aucune écriture sans backup préalable ni diff affiché.
**Critère de succès** : traduire un mod moyen de bout en bout sans quitter StarHubFR, et
pouvoir revenir en arrière à tout moment.

---

### Profils, favoris & backups exploitables — **Axe B** · **livré** (23 items, B3 et B4 compris)

> ✅ **Les 23 items de ce lot sont livrés.** Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

#### B3 — Profils

> ✅ **Les 7 items de ce lot sont livrés.** Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.


#### B4 — Page de backups

> ✅ **Les 4 items de ce lot sont livrés.** Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.


#### B2 — Ergonomie transverse

> ✅ **Les 12 items de ce lot sont livrés.** Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.


**Critère de succès** : un profil se crée, se duplique et s'applique sans surprise ; un
backup se retrouve en moins de dix secondes.

---

### Fiabilité du registre & compatibilité — **Axe A** · ✅ **CLOS le 2026-10-10** *(34 items livrés. Le 2026-10-10 : **A5-T10**, ajouté le matin même depuis le [relevé des sources](SOURCES.md) §5, livré le soir — le catalogue A5-T7 remesuré aux versions du parc, à l'archive et au §11. Le 2026-10-08 au soir : **A5-T9** ajouté — `Load` sous `When` de config, mesuré (0 paire active) et laissé sans code par l'auteur, à l'archive ; **A5-T6** livré, à l'archive. Le 2026-10-08 : **A1-T2** livré malgré un parc sain (0 cas mesuré trois fois) — décision de l'auteur, à l'archive ; **A5-T5** mesuré et clos — seul le parseur change, à l'archive ; recompté le même jour, **A5-T8** ajouté à la livraison d'A5-T4 et livré le soir même, à l'archive ; **A1-T12**, **A2-T5**, **A3-T8** (2026-10-07) et **A5-T4** (2026-10-08) livrés, partis à l'archive et au §11 avec **A5-T7** (marches 1 et 2, 2026-09-26) le 2026-10-08. Le 2026-10-04 : **A1-T12** et **A3-T8** ajoutés depuis l'[audit de Stardrop-NativeMac](audit-stardrop-nativemac.md). Le 2026-10-02/03 : **A1-T1** (recadrée), **A1-T4** et **A1-T5** livrés, à l'archive et au §11. Le 2026-09-28 : **A1-T11** livré (plan 2, nettoyage), à l'archive. Le 2026-09-27 : **A1-T11** ajouté, partie 1 livrée le jour même. Recompté le 2026-09-25 : **A3-T7** ajouté depuis le relevé des sources et livré le soir même ; **A5-T6** et **A5-T7** ajoutés depuis l'[audit de Stardropium](audit-stardropium.md). Le 2026-09-24 : **A1-T9** et **A1-T10** livrés, à l'archive. Le 2026-09-23 au soir : **A1-T6** livré après **A1-T8** — récit à l'archive ; **A1-T8**, ajouté le matin même de l'audit [Keybind Radar & SaveSaver](audit-keybind-radar-savesaver.md), est déjà livré — récit à l'archive. Avant lui : « 11 sur 26 » recomptés à l'ajout de A1-T8/T9/T10, où l'ancien « 9 sur 25 » annonçait un ouvert de trop. A1-T7 et A2-T7, livrés le 2026-09-15, sont partis à l'archive et au §11 le même jour)*
*(recompté le 2026-09-14 : il en annonçait 6 sur 20, et c'était déjà faux d'un — A2-T6 est parti à l'archive le matin même. Les deux items neufs du jour, **A1-T4** et **A2-T7**, venaient de la veille ; le récit est dans [`roadmap-archive.md`](roadmap-archive.md) §3 bis.)*

#### A1 — Registre robuste

> ✅ **Tous les items de ce lot sont livrés** (A1-T2, le dernier, le 2026-10-08).
> Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.


#### A2 — Compatibilité SMAPI via l'API smapi.io

> ✅ **Les 7 items de ce lot sont livrés** (A2-T5 le 2026-10-07). Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

> ⚠️ **Réserve conservée** : `smapi.io/mods` annonce lui-même ne plus être mis à jour
> exhaustivement, et son avenir est incertain. À traiter comme **complément** au
> diagnostic de log, jamais comme source unique de vérité — d'où le fallback `mods.jsonc`.

> **`§audit-gestionnaires` — sort des cinq candidats.** L'audit du 2026-08-27
> ([`audit-gestionnaires.md`](audit-gestionnaires.md), versionné) annonçait en en-tête que
> ses décisions seraient marquées ici. Elles ne l'étaient pas ; elles le sont :
>
> | # | Trouvaille | Source | Sort |
> | :-- | :-- | :-- | :-- |
> | 1 | Base locale `smapi-internal/metadata.json` | NexusMods.App | Livrée le 2026-10-07 → **A2-T5** |
> | 2 | `MinimumApiVersion` / `MinimumGameVersion` non lus | NexusMods.App | Préventif — **0 mod** sur le parc mesuré ; à rouvrir si le compte bouge |
> | 3 | Dépendance installée sous sa `MinimumVersion` | NexusMods.App | Préventif — **0 mod**, même règle |
> | 4 | Garde-fous d'écriture (`policy.ts`) | Vortex | À reprendre **comme revue**, pas comme code → à joindre à **F2** |
> | 5 | Constantes de durée relisibles + audit des TTL | Vortex | C'était le TTL manquant de **A2-T4** — livré le 2026-08-31 |

> ✅ **A2-T6 livré le 2026-09-14** — l'état de la page Nexus (cachée ou
> supprimée) est marqué par la reprise, journalisé, et montré : badge à côté du
> nom en ligne, badge sur la carte de grille, bandeau sur la fiche, popover au
> clic, filtre « Problèmes ». Récit, mesures et l'angle resté ouvert (une `[MAJ]`
> suggérée sur une page cachée serait non téléchargeable) dans
> [`roadmap-archive.md`](roadmap-archive.md).

#### A3 — Métadonnées Nexus

> ✅ **Les 8 items de ce lot sont livrés** (A3-T8 le 2026-10-07). Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.


#### A5 — Incompatibilités entre mods

Trois choses existent déjà et ne sont **pas** à refaire : les collisions de raccourcis
(**C4-T2**), les doublons d'`UniqueID` (`ModDuplicateIndex`), et le verdict de
compatibilité **mod ↔ SMAPI** (**A2**). Ce qui manque est l'autre axe : **deux mods qui
réclament la même ressource**, ce que ni SMAPI ni le manifeste ne disent.

> 🧪 **Deux spikes, 2026-08-29 — et ils ont retourné l'ordre des tâches.**
>
> **Ce que Content Patcher fait vraiment** (décompilation IL `ikdasm` de
> `ContentPatcher.dll`, méthode d'`audit-config-menus.md`). Sa propre phrase :
> *« Two content packs want to load the 'X' asset with the `Exclusive` priority
> (A and B). **Neither will be applied.** »* Trois enseignements :
> 1. **aucun des deux ne s'applique** — l'asset reste vanilla ; ce n'est pas
>    « le second perd » ;
> 2. le conflit ne vaut que pour la priorité `Exclusive`. Vérifié des deux côtés :
>    `AssetLoadPriority.Exclusive = 0x7FFFFFFF` dans SMAPI, et
>    `PatchLoader::TryParsePriority` reçoit exactement ce défaut — **un `Load` sans
>    `Priority` est exclusif**, un `Load` qui en déclare une ne l'est plus ;
> 3. **Content Patcher journalise cette phrase**, mot pour mot.
>
> **Ce que l'analyse statique donne vraiment.** L'estimation est passée par
> **18 → 6 → 12 → 3** au fil des vérifications, chacune la corrigeant à la baisse :
>
> | | cibles `Load` lisibles | paires |
> | :-- | --: | --: |
> | `content.json` seuls, sans les conditions | 1 358 | 18 |
> | en écartant les revendications conditionnelles | 1 358 | 6 |
> | en suivant les `Include` (**273 des 536 packs en usent**) | **8 207** | 12 |
> | en tenant compte de `Priority` (**812 patches en déclarent une**) | 8 207 | **3** |
>
> Les trois paires réelles ont toutes au moins un côté en pause : sur le profil
> actif, **zéro**. Angles morts comptés : 31 `Include` vers un fichier absent
> (3 mods), 339 fichiers illisibles, 1 280 cibles à jetons `{{…}}`.
>
> **Ce que les auteurs déclarent** (200 descriptions Nexus tirées au sort) :
> 30 mentionnent la compatibilité, **6 nomment un mod précis**, 2 à 3 de ces mods
> sont installés → extrapolé, 8 à 11 paires sur le parc. Un cas vivant :
> « Make Gunther Real » écrit *« inherently NOT compatible with SVE »*, et
> `[CP] Stardew Valley Expanded` est actif. Mais un regex naïf a **20 % de
> précision** (24 des 30 mentions désignent une catégorie, ou sont des négations),
> et l'ancrage par lien Nexus échoue : les liens voisins d'une mention sont
> surtout la liste des mods **compatibles**.
>
> 🔴 **Conséquence sur l'ordre.** L'analyse statique est la seule qui *prévient*,
> mais elle coûte le plus cher (récursion des `Include`, sémantique des priorités,
> 13 Mo de JSON) pour **trois paires dormantes**. Elle passe donc en dernier.
> *(Livrée en dernier, le 2026-10-08 : **A5-T4**, à l'archive — 3 duos dormants, 0 actif, mêmes chiffres qu'au spike.)*

> ✅ **A5-T1 → A5-T10 sont livrés** (A5-T10 le 2026-10-10 ; A5-T4, A5-T5, A5-T6 et A5-T8 le 2026-10-08) ; **A5-T9** mesuré et laissé sans code, décision de l'auteur. Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

> 🧪 **Le même axe côté C#, 2026-09-25** — ouvert par l'[audit de
> Stardropium](audit-stardropium.md) (mod de performances, en pause sur le parc).
> Content Patcher n'est pas la seule façon de se disputer une ressource : deux
> mods C# peuvent patcher (Harmony) la **même méthode**, et un mod peut patcher
> le **code interne** d'un autre sans le déclarer. Mesuré sur le parc :
>
> - **Recouvrement Harmony** : Stardropium × UltraSmooth (actif) = **7 méthodes**
>   (`HoeDirt/Grass/Tree/Bush/FruitTree.draw`, `Game1.getTimeOfDayString`,
>   `NPC.update`), plus le même réglage du tampon réseau. Relevé dans le C#
>   décompilé : `ilspycmd` exige .NET, que l'app n'a pas.
> - **Types internes d'un autre mod** : les chaînes littérales d'une DLL (tas
>   `#US`, UTF-16) se lisent **sans .NET**. Remesuré le 2026-10-08 (528 mods C#,
>   0 manifeste ni DLL illisible) en résolvant chaque chaîne contre les
>   **`TypeDef` réels** des autres mods : **88 mods** citent le nom complet d'un
>   type d'un autre mod (**24 actifs**) — 161 paires citant → cible, 69 cibles.
>   **27 paires ont leurs deux mods actifs**, dont **21 non déclarées** au
>   manifeste (3 `Dependencies` requises, 3 optionnelles) : Content Patcher ×3,
>   Better Crafting, GMCM, CJB Cheats, Convenient Chests, SpaceCore, Farm Type
>   Manager… *(Le relevé du 2026-09-25 — 72 mods dont 19 actifs, UltraSmooth et
>   Stardew Loading Optimizer en tête, en pause depuis — reposait sur
>   l'heuristique écartée en A5-T6.)*
> - ⚠️ **Piste écartée en mesurant** : les **UniqueID** cités dans les chaînes
>   (`IsLoaded`, `GetApi`) sont des intégrations *optionnelles* — 98 mods actifs
>   en citent un sans le déclarer. Ce signal-là ne dit rien d'un risque.

**Critère de succès** : passer de « ce mod a planté » à « ce mod est cassé depuis
SMAPI 3.0, voici son remplaçant » — et, avant d'activer un mod, savoir ce qu'il va
écraser.

---

### Performance mesurée — **Axe D** · **en cours** — D1 clos le 2026-10-03 (remplacé par la sonde) ; D2 (sauf T2, abandonné, et T6), D4 sauf T6, et D5 livrés, à l'archive et au §11 depuis le 2026-10-08 ; D6 livré en v1.63.0 et validé à l'écran le 2026-10-16, à l'archive et au §11 ; restent **D2-T6**, **D4-T6** (T6b optionnel), la recette accessibilité/cycle de jeu de la refonte et quelques validations en jeu

**Refonte de la page et de l'analyse — livrée et parcours principal validé le
2026-10-06** — résumé de dernière session, comparaison par métrique et par lieu
à poids égaux, inconnus explicites, qualité de mesure distincte de son résultat,
répétitions indépendantes, tendance mémoire par période continue, graphiques et
historique avec unités et provenance. En comparaison, la carte « Analyse et
conclusion » suit directement le résumé ; la légende des graphiques conserve sa
hauteur au survol.
Le seuil de 5 % et les quartiles sont des heuristiques de lecture, pas une
preuve statistique ni une attribution causale à un mod. Les recommandations
conservent confirmations, sauvegardes et garde jeu actif.

**Validation agent** : build réel réussi (parité FR/EN et cliquet Swift inclus),
4 149 tests dans 430 suites réussis ; contrôle des sources hors ligne et
`git diff --check` réussis. Sur fixtures synthétiques en compilation de test,
300/3 000 minutes par côté : environ 0,98/3,29 s après optimisation des dates
(contre 3,28/23,76 s avant). Calcul de comparaison hors du fil principal ;
ces durées ne sont pas un benchmark du jeu. Revue indépendante corrigée et
protégée par tests de régression. Livraison sur `main` : `de3a9c2b`, puis
corrections UI `357a10ae` et `ae61c80b`.

- [x] **Recette humaine — parcours principal** *(validée le 2026-10-06)* : mode
      Comparer, analyse immédiatement visible sous le résumé, navigation à
      560 pt, légende stable au survol, cas concluant et données insuffisantes.
- [ ] **Recette humaine — accessibilité et cycle de jeu** : noms longs en FR/EN ;
      une seule session puis deuxième mesure ; changement rapide de paire et de
      métrique ; clavier/VoiceOver ; Réduire les animations ; retour du jeu
      pendant une mesure ; journal ancien face à un disque modifié. Aucun
      lancement de l'app ni capture par l'agent. Cette recette reste distincte
      des validations en jeu D4/D5 listées juste après.
- [ ] **Validations en jeu restantes** *(relevées à l'archivage du 2026-10-08 :
      marquées « à valider » dans le corps d'items livrés, récit à l'archive)* :
      **D4-T8** — mémoire du processus (sonde 0.9.12) livrée en code ; la refonte
      validée le 2026-10-06 trace la mémoire, les trois champs n'ont pas été
      confirmés nommément. **D5-A** — textes du bandeau et bornes « 5 à 15
      minutes » de la feuille (sonde 0.9.2). **D5-B** — panneau de suivi du
      benchmark (itéré sur retour d'écran, jamais déclaré validé) et décompte en
      temps de présence (0.9.4 → 0.9.8, encore corrigé en 0.9.10). Suites de
      **D4-T1** jamais engagées, à arbitrer : pics à seuil relatif, horloge des
      10 minutes, changements de lieu, en-tête matériel (fréquence, VSync, pas
      fixe). Vérification par l'auteur, jamais par l'agent.

#### D1 — Exploitation du log du mod *Profiler* (Nexus 12135) — **clos le 2026-10-03, remplacé par la sonde**

> ✅ **Clos.** D1-T1 livré puis remplacé par la carte « Sonde », D1-T2 abandonné, D1-T3 → D1-T5 remplacés par D5. Décision de l'auteur, mesures de session et récit dans [`roadmap-archive.md`](roadmap-archive.md) ; forme des lignes `[RawLog]` au §5 de `docs/SOURCES.md`.

#### D2 — Les sources de télémétrie déjà installées — [`audit-mods-config-perf.md`](audit-mods-config-perf.md)

Complément de D1 (clos, récit à l'archive) : trois mods déjà présents sur le parc écrivent de la télémétrie
exploitable **sans rien installer de plus**. Établi par décompilation et mesure sur
le journal réel le 2026-09-04.

> ✅ **D2-T1, D2-T3, D2-T4 et D2-T5 sont livrés**, D2-T2 abandonné sur mesure. Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

- [ ] **D2-T6** — Vérifier en jeu les deux risques relevés dans UltraSmooth 2.3.7
      ([audit](audit-ultrasmooth-2.3.7.md) §3), puis les signaler à l'auteur :
      (1) `DayTransitionOptimizer` saute `GameLocation.DayUpdate` des lieux
      « vides » — 183 sur 362 dans la sauvegarde de l'auteur, dont `FarmCave` —
      et la cueillette risque de ne plus repousser : vider un lieu, dormir avec
      et sans `EnableDayTransitionSlicing`, comparer les sauvegardes ;
      (2) `QueryCacheManager` identifie l'objet d'une condition par son seul
      `ItemId` (qualité, quantité, prix confondus dans une trame). Rien à coder
      chez nous. · **XS**
      *Re-vérifié le 2026-10-19 dans la 2.6.2 du parc* : les deux chemins
      sont inchangés, `FarmCave` toujours hors des exclusions
      ([audit](audit-ultrasmooth-2.6.2.md)). Nexus publie la 2.6.3, pas
      encore décompilée.
      *Préparé le 2026-10-08* : les deux chemins re-vérifiés inchangés dans la
      **2.4.10** du parc, protocole de vérification en jeu (grotte à
      chauves-souris uniquement — la grotte à champignons s'auto-protège, ses
      bacs sont des objets) et brouillons des deux signalements dans
      [`verif-d2t6-ultrasmooth.md`](verif-d2t6-ultrasmooth.md). Risque 2 :
      preuve par code, aucune vérification en jeu à coût raisonnable (pas de
      commande GSQ, seuls usages du parc hors rafale par trame). Restent la
      session de jeu de l'auteur puis le dépôt des signalements.
- [ ] **D2-T7** — Lire les lignes `Stutter:` de Radiance 2.5.x *(relevé le
      2026-11-26, [audit](audit-ultrasmooth-2.9.6.md))*. Une ligne par à-coup
      ≥ 50 ms (66,7 ms sur le chemin de l'économiseur), au niveau **TRACE**,
      au plus une toutes les 10 s : durée, lieu, heure de jeu, part de
      Radiance (trois modules au plus), reste du jeu (soustraction, pas
      mesure), collectes GC et lignes tues — trois segments facultatifs.
      Idée : regrouper par lieu (« la Ferme : 12 à-coups, Radiance 8 % »)
      dans le rapport de performance. **Contrainte** : lire le fichier
      entier, comme la carte de santé — la liste de `LogStore` jette les
      TRACE les plus anciennes au-delà du plafond (`LogBudget`), donc les
      à-coups du début de session. Parseur tolérant : forme changée = ligne
      ignorée et comptée, jamais un chiffre inventé. · **S**

**Risques** : mêmes que D1 — formats de sortie de mods tiers, parseurs tolérants,
**ne jamais inventer de chiffre**. La ventilation fine « ce mod coûte X ms »
n'existe pas dans SMAPI 4.5.2 (scan des DLL) : ne pas la promettre dans l'UI — sauf via la sonde (**D4-T1**), qui la mesure elle-même.
**Critère de succès** : sans installer quoi que ce soit de nouveau, l'écran dit si
SLO est actif et ce que la dernière session a mesuré.

#### D4 — La sonde StarHubFR : un mod d'observation à nous

> *Essai lancé et mesuré le 2026-09-26* (`companion/StarHubFR.Probe`, C#,
> v0.2) : la décision du 2026-09-14 (« un mod compagnon est un changement de
> nature de l'application », A1) est rouverte **par l'auteur**. Le mod
> n'optimise rien, ne touche à aucun autre mod, aucun réseau ; il écrit dans
> `~/.config/StardewValley/ModData/mrbabilo.StarHubFR.Probe/` la carte
> Harmony (`harmony-map.json`) et une ligne de mesures par minute réelle
> (`timings.jsonl`). Code repris : Profiler de SinZ (MIT) pour les minuteurs
> et les GC ; UltraSmooth : idées seulement (pas de licence). Validé : carte
> = `harmony_summary` à 2 094/2 095, FPS = UltraSmooth à 0,01 ms près.
> Construit sur la machine qui a le jeu (`ModBuildConfig` lit ses DLL) : la
> CI ne le construit pas.

> **Objectif fixé par l'auteur (2026-09-26)** : la sonde doit **identifier les mods
> lents et gourmands en mémoire, ceux qui dégradent les FPS**, et **lire les bornes
> min-max des options de config** des mods.

> ✅ **D4-T1 → D4-T5 et D4-T7 → D4-T9 sont livrés.** Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

- [ ] **D4-T6** — Mémoire **retenue** par mod : textures chargées par le gestionnaire
      de contenu de chaque mod (largeur × hauteur × 4), en plus des allocations de
      D4-T1 (qui mesurent la pression sur le GC, pas ce qui reste). · **M**
      *T6a livré et **validé en jeu le 2026-10-05*** (sonde **0.9.19**,
      opt-in `MeasureTextures`) : suivi incrémental **sans patch** —
      `AssetRequested` retient l'attributaire, `AssetReady` relève la taille
      par accès au cache (garde par `DataType` : le `Load<Texture2D>` à
      l'aveugle journalisait 1 048 faux « Mod crashed »), `AssetsInvalidated`
      suit la purge de SMAPI. Attribution partielle assumée : loader de mod,
      sinon éditeur, sinon `vanilla` ; l'identité passe par
      `Manifest.UniqueID` (`IModMetadata` n'a pas d'`Id`), le handler lit
      les opérations **en dernier** (`MinValue`). Session de validation :
      953 Mo / 2 069 textures / 17 propriétaires — CP 826 (les re-maps de
      tous ses packs), vanilla 143,7, Cropgenics 17,6. Total par minute dans
      `timings.jsonl`, `null` sans l'opt-in. **Écart assumé : pas d'écran
      tant que la fiche/carte ne s'appuierait que sur ce parc** — l'écran
      suivra quand l'historique d'impact intègre la source.
      *2026-10-08 — attribution par pack, historique et écran (code livré,
      validation en jeu à faire)* : la sonde **0.9.24** lit `OnBehalfOf`
      des opérations SMAPI, que Content Patcher 2.9.1 renseigne avec
      l'identifiant du pack (décompilé) — les 826 Mo « CP » se répartissent
      désormais par pack. Et seul le **loader** attribue : une édition ne
      crée pas la texture (taille du jeu), recolorer une grande feuille
      ferait passer un pack pour gourmand, et deux éditeurs donnaient une clé
      jointe sans mod (0.9.23, jamais jouée, avait la règle « éditeur »). L'app intègre la
      médiane des minutes gardées par segment (`ModImpactSample.textureMB`,
      absent d'une minute relevée = 0, aucune minute relevée = rien) ; les
      relevés des sondes < 0.9.24 sont **écartés**, pas remplis après coup —
      leur attribution d'avant mettrait tout sous CP. Packs sans code :
      échantillons « textures seules », sans note. Écrans : carte
      Performances « Mémoire retenue — textures » (dix premiers, reliquat
      `vanilla` / mods en pause ou retirés de la dernière session, jamais
      jeté) et ligne de la fiche, montrée même quand le temps de
      calcul est négligeable. **Hors note D5-C**, contre ce que prévoyait
      l'archive : la mesure est opt-in et un axe absent compte 0 sans
      renormaliser — les sessions avec textures gonfleraient les notes des
      seuls mods relevés ; c'est un stock, pas un coût par seconde. À
      trancher par l'auteur si la note doit l'intégrer un jour.
      **Reste** : une session de jeu ≥ 5 minutes gardées avec la 0.9.24
      (déployée, `MeasureTextures` déjà allumé sur le parc) — la carte est
      vide d'ici là ; vérifier la part de `vanilla` contre les 143,7 Mo de
      la 0.9.21 (les éditions y reviennent) et l'absence de clé `a+b`.
      *Tranche T6b, si besoin* : inventaire complet par réflexion —
      `BaseContentManager.GetCachedAssets()` est **public** (une seule
      réflexion pour y accéder), jamais en continu. Coût d'observation à
      calibrer par paire A/B, comme D4-T5.

**Risques** : un mod à suivre à chaque version de SMAPI et du jeu ; l'effet de
l'observateur (aucun patch par trame au-delà des minuteurs) ; deux langages dans
le dépôt.
**Critère de succès** : « ces trois mods coûtent X ms par seconde de jeu et allouent
Y Mo », « ces deux mods patchent la même méthode », « cette option va de 1 à 20 » —
lus sur le parc réel, sans décompiler ni lire un journal.

#### D5 — Mesurer sans effort, chargements, score par mod

> ✅ **Les 3 items de ce lot sont livrés** (D5-A, D5-B, D5-C). Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

#### D6 — Mesure pilotée et benchmark contextualisé

> ✅ **D6 est livré** (v1.63.0) **et validé à l'écran le 2026-10-16.** Son récit vit dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 le dit.

---

### Idées de MoonValley et Valley Keepsake — à peser *(relevées le 2026-11-26)*

Deux concurrents décompilés ou lus le 2026-11-26 (notes de mécaniques hors
dépôt, [`SOURCES.md`](SOURCES.md) §5), **sans licence** tous deux : les
idées se relèvent, le code jamais. Rien d'engagé ; chaque item se mesure ou
se vérifie avant de se coder.

- [ ] **B5-T1 — Écriture d'une partie sous quatre verrous** *(MoonValley)*.
      Leur éditeur refuse si le jeu tourne, compare l'empreinte SHA-256 du
      fichier entre l'ouverture et l'écriture (refus s'il a bougé), copie tout
      `Saves/` juste avant, puis remplace atomiquement ; la restauration est
      journalisée et reprise au démarrage si elle a été interrompue. Chez
      nous : jeu lancé et partie périmée (`isSaveStale`) déjà refusés,
      backup avant écriture déjà fait (`SaveCleanupStore`). À vérifier :
      empreinte avant/après (contre la seule date), et reprise d'une
      restauration interrompue. Recoupe X138.
      **Précisé le 2026-11-27** par l'audit de leur code
      (`~/Outils/analyses/moonvalley/mecaniques.md` §8) — trois écarts nets :
      (1) empreinte SHA-256 relue **juste avant** le remplacement (nous : date
      seule, au clic) ; (2) jeu fermé **revérifié** au même moment (nous : dans
      la vue seulement) ; (3) restauration **journalisée et reprise** au
      démarrage — chez nous une coupure laisse la partie dans
      `<partie>_RESTORING_TEMP`, que la restauration suivante supprime (le
      backup pris avant restauration garde les données).
- [ ] **B5-T2 — Proposer `NotifyOnXmlMirrorComplete` de PureBinarySave**
      *(décompilé le 2026-11-26)*. La 2.0.8 sait afficher un message en jeu
      quand la copie XML de fond est écrite (faux par défaut). L'alerte X138
      pourrait la suggérer : le joueur saurait quand la partie peut être
      modifiée sans risque. Lecture seule de la clé, écriture seulement sur
      geste explicite via l'éditeur de config.
- [ ] **B5-T3 — Lancer avec un dossier de mods par profil
      (`SMAPI_MODS_PATH`)** *(MoonValley)*. Ils ne touchent jamais au
      `Mods/` du jeu : un dossier par combinaison de mods, construit par
      copie, et SMAPI lancé avec la variable d'environnement qui pointe
      dessus. **D'abord** vérifier dans la documentation et les sources de
      SMAPI que la variable vaut sur macOS (non prouvé par leur code,
      Windows seul). Si oui : complément au renommage à point (lancement de
      test, profil isolé), pas remplacement. Coût : espace disque d'une copie
      par combinaison, purge à prévoir (absente chez eux). · **L**
- [ ] **B5-T4 — Partager un profil sans clés privées** *(MoonValley)*. Leur
      export de profil ne garde que les clés de mise à jour des plateformes
      publiques ; l'import rapproche par empreinte et liste les manquants,
      sans rien télécharger. À peser seulement si un export de profil
      partageable est engagé.
- [ ] **A6-T1 — Vérification des dépendances avant lancement, en bloquant /
      non bloquant** *(MoonValley)*. Leur graphe avant lancement distingue
      « présente mais désactivée » et « absente », compare les versions
      minimales, détecte cycles et doublons, et refuse le lancement sur un
      problème bloquant. Chez nous l'essentiel existe déjà
      (`DependencyIndex` sépare désactivée et absente, `DependencyTree`
      voit les cycles) : reste à peser la **classification bloquant / non
      bloquant** au moment du lancement.

**Écartés** : leur atelier de règles sans code, leur lecteur XNB, leur
miroir GitHub chinois, la bibliothèque de traductions pt-BR d'abord.

---

### Idées du fork JordanQD/StarHub — à peser *(relevées le 2026-12-27)*

Fork MIT de StarHubFR (issue #9), audité en lecture seule le 2026-12-27 :
source renommée `StarHub/`, projet Xcode, `Localizable.xcstrings` — aucun
commit ne se reprend tel quel. Les vues en `Table` (sauvegardes, quarantaine,
profils), le toast d'installation et l'éditeur de config en `Form` groupé
lui sont demandés en PR ciblées ; les trois idées ci-dessous restent à peser.
**Reçues le 2026-12-30** : PR #10 (tables natives) et #11 (`Form` groupé,
config et sauvegardes) intégrées avec correctifs (`773695b3`…`0b8e435e`),
PR fermées ; le toast d'installation n'est pas encore proposé.

- [ ] **G-T4 — Fiche Nexus en ligne enrichie** *(fork `20e483eb`)*. Mods
      recommandés (même auteur, même catégorie) et pile de fiches en ligne
      avec retour / avant (chez nous : `StarHubTHViewModel.swift`, détail en
      ligne sans pile). **Leur réseau ne se reprend pas** : `fetchDetail` et
      `fetchRecommendations` (`NexusModDetailV2.swift:151,234` du fork)
      appellent GraphQL v2 en `URLRequest` brut, sans clé ni porte 429, deux
      requêtes à chaque ouverture même sur cache frais. À refaire par
      `NexusRequestBuilder` (§4.4), requêtes sérielles, cache respecté ;
      contrat à consigner dans `SOURCES.md`. · **L**
- [ ] **G-T5 — Langue dans Discover** *(fork `706c7601`)*. Étagère filtrée
      par langue, cache par langue, langue passée à
      `NexusSearchClient.listing`. Utile pour trouver les mods déjà traduits
      en français. D'abord vérifier ce que l'API Nexus filtre vraiment
      (tags de langue) avant d'en promettre la fiabilité. · **M**
- [ ] **B7-T1 — Succès de la partie lus dans la sauvegarde** *(fork
      `17f67a5d`)*. Mur des 49 succès de Stardew 1.6 (`StardewAchievement`,
      `SaveAchievementScanner` du fork). Fonction nouvelle, pas une vue :
      lecture hors fil principal, de `SaveGameInfo` d'abord (leur repli lit
      la partie entière, plus de 100 Mo possibles), bloc `<achievements>` lu
      par le lecteur XML de B6 et non par `range(of:)`, titres et
      descriptions dans `assets/{en,fr}.json` (codés en dur chez eux). · **M**

---

### Propositions de l'agent — à peser *(revue « carte blanche » du 2026-12-27)*

Trois idées neuves, nées de la revue d'ensemble du 2026-12-27, et une
demande de l'auteur du même jour (**C8**) ; l'ordre proposé pour tout le
reste est au §8.5. Rien d'engagé.

- [x] **A5-T11 — Remesurer le catalogue A5-T7 sur Stardropium 0.4.0.**
      *(ajouté et livré le 2026-12-27, depuis le [relevé des sources](SOURCES.md) :
      UltraSmooth × Stardropium passe de 21 à 23 méthodes, sur les sources
      publiques de la 0.4.0 — DLL à relire dès que le parc la porte ;
      [`audit-stardropium-0.4.0.md`](audit-stardropium-0.4.0.md))*
      Le dernier relevé des cibles de patch date de la 0.2.9 ; la 0.4.0
      ajoute `HarmonyConflictGuard` et une dizaine de modules (Content
      Patcher, chargeur de données, menu de fabrication, allocations,
      recherche de personnages) qui recoupent probablement UltraSmooth 2.9.23.
      Décompiler la 0.4.0, relever les méthodes patchées, recompter les paires
      dans `Models/PerformanceOverlap.swift`, auditer dans
      `docs/audit-stardropium-0.4.0.md`. Le journal Nexus étant muet, le
      commit `42a8bc0` est la seule source. · **M**

- [ ] **A7-T1 — Mise à jour à l'essai.** Mettre à jour un mod, lancer le
      jeu, lire le journal SMAPI ; si le mod mis à jour lève des erreurs ou
      ne se charge pas, proposer de revenir à la version d'avant en un clic.
      Les briques existent — sauvegarde d'installation prise avant la mise à
      jour, restauration (`restoreBackup`, qui restaure **en désactivé**,
      §5.6 d'`AGENTS.md`), diagnostic du journal — il manque l'enchaînement
      et le lien « cette erreur vient de la mise à jour d'hier ». À trancher :
      restaurer activé dans ce seul cas, ou garder la règle. · **M**
- [ ] **A7-T2 — « Qu'est-ce qui a changé depuis que ça marchait ? »**
      Photo du parc (mods actifs, versions, empreintes des `config.json`)
      prise à chaque partie lancée sans erreur SMAPI ; après un plantage,
      montrer l'écart avec la dernière photo saine, avant de proposer la
      bissection (A1). Souvent plus court : trois mods changés contre neuf
      cents à bissecter. Recoupe le critère de succès du chantier « ce mod
      est cassé depuis… ». À mesurer d'abord : coût de la photo sur 1 157
      mods, place disque. · **M**
- [ ] **B8-T1 — Vérification avant une partie à plusieurs.** Comparer le
      parc de deux joueurs (export léger : `UniqueID` et version, sans clés
      privées, cf. B5-T4) et dire ce qui empêchera la connexion — mod
      absent d'un côté, versions différentes d'un mod qui l'exige. Précédé
      d'une vérification dans le code de SMAPI de ce qu'il compare vraiment
      à la connexion. Lié à B6-T3 (fermiers invités). · **M**
- [ ] **C8 — Tous les fichiers de traduction, lus et éditables, dans toutes les langues** *(demandé
      par l'auteur le 2026-12-27)*. Aujourd'hui le hub ne connaît que les
      `i18n/<langue>.json` de SMAPI et Content Patcher (`DOMAINE.md` §5,
      `I18nLenientParser`), forme en sous-dossier `i18n/<langue>/*.json`
      reconnue au moins par `ModFileFingerprint.swift:33`. **Rouvre C3-T2**
      (pesé le 2026-10-02, clos sans code : 233 chaînes anglaises en dur,
      dont 192 dans un seul pack — la demande de l'auteur tranche désormais
      la question de la valeur). Formats candidats, **à mesurer sur le parc
      avant tout code** (combien de mods, combien de chaînes, lesquels déjà
      français) :
      - (a) `i18n/` complet : fichiers par langue en sous-dossier, clés
        d'un `default.json` réparti en plusieurs fichiers ;
      - (b) chaînes en dur des packs Content Patcher (`EditData`, `Load`
        de textes, `{{i18n:…}}` absent) — l'ancien C3-T2 ;
      - (c) fichiers chargés selon la langue (`{{Language}}`, dossiers
        `assets/fr/…`, suffixes `.fr-FR`) ;
      - (d) champs de traduction des autres frameworks
        (`NameLocalization` / `DescriptionLocalization` de Json Assets,
        Mail Framework Mod, Dynamic Game Assets, Fashion Sense…) — liste à
        relever dans leur code, rien n'est supposé ici ;
      - (e) textes du jeu remplacés en XNB (`Strings/*.fr-FR.xnb`) : lecture
        par `XnbStringDictionaryReader`, déjà là ; l'écriture XNB est un
        chantier à part, à peser.
      **Toutes les langues** *(précisé par l'auteur le 2026-12-27)* : lecture,
      couverture et édition pour toute langue cible, pas seulement `fr` —
      les codes de SMAPI (`de`, `es`, `fr`, `hu`, `it`, `ja`, `ko`, `pt`,
      `ru`, `th`, `tr`, `uk`, `zh`, liste à relire dans son code) et les
      langues ajoutées par mod (`Data/AdditionalLanguages`, code de langue
      libre) ; langue cible choisie par l'utilisateur, le français par
      défaut. Un pack vers une autre langue se juge alors sur sa propre
      langue, plus à 0 % de couverture FR (`DOMAINE.md` §5). À distinguer
      de l'**interface** de l'app, qui reste en `en` et `fr` (`AGENTS.md`
      §3, écart du §6) : seuls les fichiers des mods changent de langue.
      Recoupe le hub multilingue existant (`TranslationHubStore`) : relever
      d'abord ce qu'il couvre déjà.
      **Recherche de traductions et de leurs mises à jour, dans la même
      langue cible** *(précisé par l'auteur le 2026-12-27)* : aujourd'hui
      tout est français — balayage du parc (`FrenchTranslationSweep`, C5-T1),
      liens Nexus d'une traduction vers son mod
      (`NexusTranslationLinks.linkedFrenchTranslations`, tag `French` +
      `Translation` ou titre), `fr.json` apporté par une mise à jour
      (`TranslationUpdate`). À généraliser à la langue choisie : tag Nexus
      de la langue (liste des tags de langue à relever sur l'API, pas
      supposée), mots du titre dans cette langue, fichier `<langue>.json`
      comparé à la mise à jour. Les mesures françaises (80 traductions, 3
      sans tag `French`, faux positifs du tag seul) se refont par langue
      avant d'en promettre la fiabilité ; requêtes toujours par
      `NexusRequestBuilder`, sérielles (`AGENTS.md` §4.4).
      Hors périmètre : chaînes compilées dans les DLL des mods C#.
      Pour chaque format retenu : lecture tolérante (mêmes règles que
      l'i18n : commentaires, virgules finales, CRLF, encodages, jamais de
      regex de bloc — `AGENTS.md` §4.2), couverture FR mesurée, édition dans
      l'éditeur assisté existant (C3), **écriture qui préserve le fichier**
      (commentaires, ordre, fins de ligne), sauvegarde avant écriture, et
      gardée à la mise à jour du mod comme `fr.json` aujourd'hui (§5.5).
      Ordre proposé : mesure, puis (a), (b), (c), (d) selon le nombre de
      mods touchés. · **XL**

---

### Éditeur de sauvegardes complet — **Axe B6** · **en cours** *(demandé le 2026-11-27)* — **B6-T1** et **B6-T2** livrés le 2026-11-27, à l'archive le 2026-12-27

Demande de l'auteur : **toutes** les fonctions de l'éditeur de MoonValley
dans le nôtre ([audit de leur code](SOURCES.md), notes hors dépôt
`~/Outils/analyses/moonvalley/mecaniques.md` §4 et §8), **et** les parties
PureBinarySave prises en compte et éditables. Idées seulement : MoonValley
n'a pas de licence, tout se réécrit. Livré par parties : A (coffres),
B (catalogue), C (icônes du jeu), D (objets des mods Content Patcher),
E (qualité des objets du sac et des coffres, 2026-12-30 : étoile SF Symbol,
la vraie étoile `LooseSprites/Cursors` reste à faire) ; suivante selon §8.5.

À garder quoi qu'il arrive : pas de plafond de taille (le leur, 32 Mio,
refuse la partie de 37,5 Mo de l'auteur), marque d'octets rendue (X21),
garde X138, backup avant écriture, lecture et écriture sans perte
(`.nodePreserveAll`, X157), et les trois verrous de B5-T1.

- [ ] **B6-T3 — Vue d'ensemble complète.** En plus de nos champs : santé et
      énergie actuelles, niveaux et points d'expérience des six métiers,
      date de la partie (jour, saison, année), argent total gagné ; fermier
      choisi parmi joueur principal et invités ; `SaveGameInfo` tenu à jour
      (X158). · **M**
      **Avancement 2026-11-27** : santé et endurance actuelles éditables
      (bornées au maximum), six compétences (points éditables, niveau qui
      suit les seuils du jeu, niveau gagné mis dans `<newLevels>` pour que
      le jeu propose le métier au coucher ; niveau de mod au-delà de 10
      gardé) ; date déjà affichée dans l'en-tête, **non éditée** (`daysPlayed`,
      fêtes et cultures resteraient sur l'ancienne date) ; argent total déjà
      éditable. Formulaire porté par `SaveFarmerDraft`, testé en Core.
      **Reste** : choisir le fermier parmi les invités — aucune partie
      multijoueur sur le parc pour relever la forme de `farmhands`.
      **Non vérifié** à l'écran ni en jeu (menu de métier au coucher).
- [ ] **B6-T4 — Lecteur de données du jeu (XNB).** Objets, gros objets,
      quêtes, lieux, habitants, courrier, événements, lus dans le jeu
      installé et dans sa langue ; nous ne lisons aujourd'hui que des
      dictionnaires de textes (`XnbStringDictionaryReader`). Socle des
      catalogues. · **L**
      **Avancement 2026-11-28** : lecteur typé guidé par schéma
      (`XnbTypedReader`), schémas `ObjectData` et `BigCraftableData` ;
      catalogue des objets et gros objets (`GameCatalog`), noms dans la
      langue du jeu, affichés dans le sac et dans les coffres — coffres lus
      et édités dans la page d'une partie. Affichage seulement, jamais écrit.
      **Reste** : quêtes, lieux, habitants, courrier, événements ; les icônes
      des objets (plans C et D : textures, données Content Patcher des mods).
      **Avancement 2026-12-25** : icônes du jeu dans le sac et les coffres de
      l'éditeur (partie C) — textures `Texture2D` lues (`XnbTexture`),
      planches chargées une fois par session après le catalogue et découpées
      par case (`ItemIconSheets`) ; objet sans planche ou hors planche :
      sans icône, sans erreur. **Reste** : quêtes, lieux, habitants,
      courrier, événements ; les icônes des mods (plan D : données
      Content Patcher).
      **Avancement 2026-12-26** : objets et gros objets des packs Content
      Patcher (partie D) — nom et icône comme ceux du jeu ; packs lus dans le
      dossier `Mods` (jetons simples, `Include`, PNG `Load`), jeu d'abord,
      mods ensuite, le tout gardé en mémoire pour la session. **Reste** :
      quêtes, lieux, habitants, courrier, événements ; `When`, jetons
      dynamiques, autres frameworks que Content Patcher (Json Assets, DGA,
      C#) pour les icônes.
- [ ] **B6-T5 — Images du jeu pour les catalogues.** Lecture des textures
      XNB (compressions LZX et LZ4) pour afficher les objets et les
      portraits. Le plus gros morceau ; à peser contre un catalogue sans
      images. · **XL**
      **Avancement 2026-12-25** (partie C de B6-T4) : textures `Texture2D`
      lues en LZX (`XnbTexture`, `XnbContainer.decompressLZX`), icônes des
      objets et gros objets affichées. **Reste** : LZ4 (refusé,
      `ReadError.lz4Unsupported`), portraits.
      **Avancement 2026-12-31** (plan 1 de l'inventaire illustré) : planches
      en mémoire de processus, objets colorés teints, icônes des armes,
      outils, vêtements, chapeaux, bottes et meubles, étoile de qualité sur
      l'icône. Anneaux, torches, poisson fumé, teinte des vêtements, chapeaux, bottes et
      meubles des packs Content Patcher faits le 2026-12-31 (mesure `Zofia` :
      6 non-objets sans icône, tous outils de mods C#). **Reste** : outils des
      mods C# (sans table), anneau combiné. Caches disque (2026-12-31) : objets
      des mods par pack (`mod_items_cache.plist`, rempli en fond) et icônes
      découpées (`item_icons_cache.plist`) — gain non mesuré sur le parc.
- [ ] **B6-T6 — Sac avec catalogue illustré.** Ajouter ou remplacer un
      objet en le choisissant (parties 1.6 et plus), quantité, qualité,
      copier, supprimer ; outils, armes, anneaux, bottes, chemises. Dépend
      de B6-T4 (et B6-T5 pour les images). · **M**
      **Avancement 2027-01-01** (plan 2 de l'inventaire illustré) : grille de
      cases et panneau pour le sac et les coffres modifiables ; objet neuf
      `(O)`/`(BC)` posé dans une case vide depuis un sélecteur (recherche,
      catégories, mods, quantité, qualité), champs de création relevés dans
      `StardewValley.Object` décompilé ; tri dans l'ordre du jeu, nœuds
      permutés entiers. **Reste** : aromatisés (confiture, vin, jus,
      cornichons : aucun XML relevé), remplacer une case occupée en un geste,
      copier ; outils, armes, anneaux, bottes, chemises neufs (non-but du
      plan) ; preuve en jeu d'une partie éditée.
- [ ] **B6-T7 — Relations.** Points d'amitié par habitant (250 par cœur),
      statut ami / fiancé / marié, création d'une relation absente ;
      prévenir qu'un divorce ne s'annule pas. Prolonge notre changement de
      conjoint. · **M**
- [ ] **B6-T8 — Quêtes, collections, courrier, événements.** Journal des
      quêtes (création typée, récompense, jours restants, statut), poissons
      pêchés, artefacts, minéraux, objets expédiés, recettes connues et
      cuisinées, courrier reçu et à venir, événements vus ; choix dans les
      catalogues de B6-T4. · **L**
- [ ] **B6-T9 — Carte de la ferme.** Objets posés, meubles, arbres,
      cultures, sol labouré, chemins, bâtiments : ajouter, remplacer,
      supprimer, annuler et refaire ; refus pour ce qui renvoie ailleurs
      (contenus de coffres, aquariums, lits hors de la ferme). · **XL**
- [ ] **B6-T10 — Éditeur libre de tous les champs.** Arbre de la partie
      parcouru et cherché (nom de champ, valeur, attribut), `modData` des
      mods compris, valeurs numériques vérifiées avant écriture. · **M**

---

### Découverte de nouveaux mods — **Axe G** · livré en **v1.25.0**

> ✅ **Les 3 items de ce lot sont livrés.** Leur récit et leurs mesures vivent dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

L'app sait tout faire **à partir d'un mod installé** — traductions (**A3-T3**),
suppléments (**A3-T4**) — et rien **sans point de départ**. La vitrine
« Découvrir » comble ce trou : tendances, récents, sélection FR, recherche
libre. Nexus seul (GraphQL v2) : le panorama des sources a été passé au crible
et les autres n'apportent rien de mesurable — CurseForge/ModDrop sont déjà
couverts pour les mises à jour via smapi.io, forums/Discord/Naver n'ont pas
d'API. Spec : `docs/superpowers/specs/2026-08-27-decouverte-mods-design.md`
(local, gitignoré comme les autres specs SDD).


**Livré au-delà des trois tâches** (2026-08-28, retours d'écran successifs) :
filtre par **catégorie** appliqué au serveur — `categoryName` est un champ de
`ModsFilter` que le relevé du spike avait manqué, et filtrer les 20 mods reçus
n'aurait rien valu (50 mods de tendances = 15 catégories) ; **pagination**
(`offset`, « voir plus » par paliers de 4, le réseau livrant par 20) ; vitrine
**francophone** (une traduction n'y figure que taguée `French` — au prix
mesuré de 3 traductions françaises sur 80 écartées à tort) ; et une **refonte
UI** : barre d'outils unique, cartes en 16/9 pleine largeur, états dégradés
porteurs de l'action qui les lève, fiche à bandeau et bande de chiffres.

**Risques** : l'API GraphQL v2 n'est pas documentée (peut changer sans préavis
→ parsing tolérant, échec propre) ; les recommandations « selon mon parc »
n'ont aucune donnée source — la v1 ne sert que des filtres (tendance × FR ×
non installé), jamais des prédictions.

---

### Cohérence UI : un seul langage pour toute l'app — **Axe H** · ✅ **CLOS le 2026-09-09** *(13 items : 12 livrés, H-T5c abandonné par décision de l'auteur. Les six critères §10 sont tenus — le n°6, l'audit de fidélité de Découvrir, mesuré à zéro écart en H-T9. Les items cochés sont à l'archive et au §11 depuis le 2026-09-23.)*

L'onglet Découvrir (axe G) a établi de fait un langage — cartes en grille
adaptative, états qui portent l'action qui les lève, comptes honnêtes, un
geste par intention. Le reste de l'UI date de plusieurs époques : tokens
rétrofités en v1.7.0, styles ad hoc par vue, zone de statut séparée au-dessus
des groupes de la barre latérale, accueil « identité + réglages » qui ne
montre pas ce qui demande attention. Quatre douleurs confirmées au cadrage
(2026-08-28) : incohérence entre onglets, navigation encombrée (14 entrées),
liste des mods à 966 mods, accueil peu utile. Spec complète — huit principes
P1–P8, lots, critères mesurables — :
`docs/superpowers/specs/2026-08-28-refonte-ui-design.md` (local, gitignoré
comme les autres specs SDD).

Approche validée : **le châssis d'abord** — design system extrait de
Découvrir et bibliothèque de composants vivante (projet claude.ai/design,
dossier `design/` versionné, archivé depuis dans `docs/archive/design/`), puis navigation + accueil, puis reskin écran
par lot, une release par lot. Périmètre : visuel + navigation —
**aucune fonctionnalité nouvelle**, aucun parcours interne refondu.


> **H-T1 livré (2026-08-28).** Huit composants dans `Views/Components/` —
> `CategoryBadge` déménagé de `ModListView`, plus `StateCard`, `ErrorBanner`,
> `SectionHeader`, `NeutralBadge`, `ModCard`, `HeroHeader`, `StatStrip` (le
> cadrage en annonçait 6 + 1 : le badge neutre « FR » de la vitrine s'est
> révélé être un composant à part entière). Quatre groupes de tokens
> (`Grid`, `Metrics`, `Shadow`, `Icon`) sous test SPM — 1647 tests verts,
> contre 1641. `DiscoverView` bascule dessus sans changement visuel et passe
> de 675 à 519 lignes ; **plus aucune taille de police littérale** n'y
> subsiste (2 avant, 0 après) — le critère de succès n°1, atteint pour cette
> vue. Cliquet des conventions rendu **à sa valeur exacte d'avant le lot**,
> sans `--update`. Bibliothèque visuelle archivée dans `docs/archive/design/`
> (artboards `.dc.html` + canevas) ; `UX_UI_Specifications.md` retiré au
> profit d'un renvoi (1318 lignes → 21).
>
> **Quatre choses apprises en chemin, qui coûteraient à qui les réapprendrait :**
> 1. Le token d'ombre **doit être typé** `(radius: CGFloat, y: CGFloat)` :
>    sans annotation Swift en infère des `Int` que `.shadow()` refuse.
> 2. `thumbRatio` ne se teste **pas** à l'identique — `#expect` a rendu
>    `false` sur deux valeurs s'imprimant toutes deux `1.7777777777777777`.
>    Une tolérance dit ce qu'on veut savoir. (Même famille de piège que le
>    `#expect` de B2-T8.)
> 3. Éclater le `switch` d'`ErrorBanner` en trois branches rendant chacune
>    son bandeau **a arrêté le gate** : deux des trois cas portent la même
>    action, la duplication a fait monter le cliquet de 3. L'original
>    repliait déjà ces deux cas.
> 4. Aucune des 26 teintes de catégorie n'atteint 4,5:1 sur les **deux**
>    thèmes (mesuré : « Bétail et animaux » 4,56 en clair / 2,18 en sombre,
>    « Cultures » 2,43 / 3,95). La couleur étant la même des deux côtés,
>    c'est structurel. Le sens tient — le nom est toujours écrit —, la
>    lecture non. → **I-T3**.
>
> **Trois exceptions assumées**, à reprendre plus tard :
> `InferredTagBadge` (`ModListView`) ne rend pas comme `NeutralBadge` —
> police, fond et couleur de texte diffèrent : les fusionner serait un
> changement visuel, c'est au lot **H-T4** de le faire. L'en-tête de
> `searchResults` garde sa forme propre pour la même raison. Et le bouton de
> fermeture de `HeroHeader` reste sous la cible de 18×18 pt exigée par la
> spec §7, sans `help()` : l'agrandir déplacerait le glyphe et le libeller
> demanderait une chaîne nouvelle, deux choses interdites en phase 0 →
> **I-T3**.
>
> **À vérifier à l'écran (onglet Découvrir), avant d'ouvrir H-T2 :**
> 1. **Sélection française** — les cartes sans vignette gardent la même
>    hauteur que leurs voisines, la rangée ne décale pas (place réservée).
> 2. **Pastille « installé »** sur une vignette claire — toujours vert plein,
>    texte blanc, ombre visible ; elle ne doit pas s'être éclaircie.
> 3. **Sans clé d'API** — le bandeau orange s'affiche avec « Ouvrir les
>    réglages », et les sections montrent leur carte d'état avec son action.
> 4. **Un libellé de catégorie long** — « Animaux de compagnie / Chevaux »,
>    le plus long des 26 — dans une carte à la largeur minimale : la pastille
>    ne doit pas pousser les endossements hors de la ligne.
> 5. **La fiche d'un mod** — bandeau à la même hauteur, dégradé identique, la
>    croix de fermeture au même endroit, et les quatre chiffres alignés en
>    colonnes égales.
> 6. **Liste des mods** — la pastille de catégorie y est inchangée
>    (`CategoryBadge` a déménagé, pas changé).
>
> **Vérifié à l'écran le 2026-08-28 : rien à signaler.** Les six points sont
> passés — places réservées tenues sur la sélection française, pastille
> « installé » inchangée, états et bandeau de panne rendus avec leur action,
> le plus long libellé de catégorie logé dans une carte à 240 px, fiche et
> liste des mods identiques. **La phase 0 tient sa revendication : aucun
> changement visuel.** L'audit de fidélité du closage (H-T9) part donc d'une
> base constatée, pas supposée.

> **H-T2 et H-T3 livrés (2026-08-28, phase 1 du chantier).**
>
> **H-T2** : un seul `SidebarItem` pour les 13 destinations, quatre en-têtes
> (`main_group_*`), badge capsule sur l'item — la zone de statut séparée
> n'existe plus. Identifiants d'onglet inchangés : aucune migration d'état.
> Le cliquet monte de +1/+1, le coût exact du quatrième en-tête, relevé avec
> le commit. Les trois items badgés gagnent au passage un survol et le trait
> VoiceOver `.isSelected` que l'ancien style ne leur donnait pas — dans le
> scénario ci-dessous.
>
> **H-T3** : les Réglages absorbent dossier du jeu, gestion SMAPI, extensions
> cœur et crédits (la version de l'app y vivait déjà depuis la v1.26.0).
> L'accueil devient tableau de bord : bande des 4 compteurs toujours rendus,
> zéros compris, chacun menant à son onglet ; carte de lancement à trois
> états, dont les deux empêchés portent l'action qui les lève. Bannière,
> avatar et nom d'utilisateur partent ; « Installer SMAPI » reste sur
> l'accueil, avec sa progression. `HomeView` 408→391 lignes et **plus aucun
> littéral `.system(size:)`** (8 avant) — le critère n°1 tenu sur cette vue.
> Le cliquet monte de +35/+15, relevé avec le commit : c'est le coût du
> tableau de bord neuf et des sections constat (accueil) / commandes
> (Réglages) que la spec veut présentes deux fois — pas une duplication
> oubliée ; les clés `main_game_management`, `main_system`, `main_online` et
> `home_version_string` sont retirées des deux locales.
>
> **Reste ouvert, repris par le scénario puis H-T9** : le `Group { }` de
> `SettingsView` (plafond ViewBuilder atteint à 12 enfants) et son
> commentaire ; les exceptions assumées de H-T1 (`InferredTagBadge`, en-tête
> de recherche, cible 18×18 de `HeroHeader`) restent candidats H-T4/I-T3.
>
> **À vérifier à l'écran, avant d'ouvrir H-T4 :**
> 1. **Les 13 destinations sont là**, dans quatre groupes, et chacune ouvre bien
>    sa page — Changelog et Hub thaï compris.
> 2. **Le fond de sélection est le même partout** (accent système) : Mises à
>    jour, Alertes et Quarantaine ne se peignent plus en bleu/orange/violet.
>    *C'est le changement voulu par H-T2* — vérifier qu'il ne surprend pas.
> 3. **Les badges** apparaissent sur l'item, disparaissent à zéro, et l'item
>    reste cliquable à zéro.
> 4. **L'accueil rend les quatre compteurs sans défiler**, y compris à zéro
>    partout, et chacun mène à son onglet.
> 5. **Dossier du jeu non défini** → l'accueil propose « Choisir le dossier », et
>    le choisir depuis là fonctionne.
> 6. **SMAPI absent** → « Installer SMAPI » est sur l'accueil, et **la barre de
>    progression s'affiche pendant l'installation**.
> 7. **Réglages** : dossier du jeu, désinstallation de SMAPI et extensions cœur
>    y sont, et la version de l'app n'y apparaît **qu'une fois**.
> 8. **Fenêtre minimale** : la bande de quatre compteurs ne déborde pas.
>
> **Vérifié à l'écran le 2026-08-28 : rien à signaler.** Les huit points sont
> passés — sélection unifiée qui ne surprend pas, badges et compteurs menant
> chacun à sa page, états empêchés de la carte de lancement portant l'action
> qui les lève, Réglages complets sans doublon de version. **La phase 1 tient
> ses revendications** — H-T4 est débloqué.
>
> **H-T4a (la liste) est livré et vérifié à l'écran le 2026-08-30.** Toolbar
> unifiée (recherche inline, bascule liste/grille persistée), rangée
> délittéralisée au glyph `pause.circle`, grille de cartes servie par
> `ModGridCardValues`. Trois défauts relevés à la vérification, corrigés dans
> la foulée : cartes nues (les captures Nexus dorment déjà dans
> `nexusCachedExtras` — **739 des 887 dossiers** en obtiennent une, et la
> carte dit désormais l'état, la catégorie et « FR »), glyph de bascule
> illisible, pastilles de filtre trop bavardes.
>
> Trois lots de polish ont suivi (`96ba974`→`0711fda`, poussés) : les six
> retours d'écran pris ce jour-là (vignette par défaut quand Nexus n'a rien
> servi, infobulle du problème, badge de profil, alignement pack/composant,
> icônes des menus de filtre, facettes comptées sur le cadrage affiché —
> « Tous », « Activés », « En pause », « Problèmes »), la date d'installation
> qu'un pack montre enfin, puis les attributs — anomalie, note, config de
> profil — qui quittent le flanc du nom pour fermer la bande de métadonnées
> en colonnes tenues, l'anomalie et la note s'ouvrant aussi au clic en
> popover, et la carte de grille portant les mêmes attributs que la rangée.
>
> **H-T4b (la fiche) livré et vérifié à l'écran le 2026-08-30.** Hero +
> bande fine + `StatStrip`, onglet « État » regroupant le diagnostic, pager
> ‹ › dans la barre d'outils de la fenêtre sur le cadrage courant,
> composants de pack cliquables, dossier du mod dans le Finder. Trois
> retours d'écran pris dans la foulée : chevrons montés hors du hero
> (blanc mort sur capture claire), interrupteur vert rétabli — le bouton
> bleu essayé se lisait moins bien —, bouton Finder ajouté. Deux bugs
> corrigés au passage : `renamingFolder` fait survivre le poids mesuré à la
> bascule (Core, TDD), et l'enum d'onglets ferme le deep-link « traduis ce
> mod » aux réordonnancements. **La case est cochée : le pilote Mods est
> complet.**
> **H-T5 livré le 2026-08-31, en quatre tâches sur autant de gates.** Les
> profils perdent titre de page et conteneur à bordure : « Ajouter » monte
> en toolbar fixe et la rangée mène par ses chiffres en colonnes tenues —
> Mods · Anomalies · Configs (`StatColumn`, composant partagé avec les
> rangées de sauvegardes) — la pastille FR et les orphelins de configs
> restant la ligne d'attention. Les sauvegardes suivent le patron Mods de
> bout en bout : recherche inline à la frappe (fin de `.searchable`), tri
> et filtre tag en chips, liste sortie du `Form` vers header fixe +
> défilement + footer à compte honnête, rangée fermier › ferme · date avec
> argent et total en colonnes, grille sans zoom de survol. La fiche
> s'ouvre sur un hero local (avatar du fermier — `HeroHeader` partagé
> intact) + `StatStrip` (date de jeu · argent · total) + bande fine
> portant l'historique ; le formulaire d'édition demeure verbatim. Les
> sheets annexes passent aux tokens : « Not installed » gagne son glyph
> (P6), « Branch » prend la teinte `installed`, crayon et corbeille à
> cible 18×18. Périmètre retenu au cadrage : tout, sheets comprises. La
> vérification écran reste à l'humain — scénario remis avec le lot ; cinq
> clés L10n nouvelles, cliquet relevé à chaque tâche (+1/+2, +4, +7/+7).
> **H-T5b livré le 2026-08-31 en huit tâches, refondu le 2026-09-01, revu et corrigé le 2026-09-02.**
> **Ce qui tourne aujourd'hui** : le hero de la fiche de sauvegarde porte le bandeau du splash (`nexus_banner_final`) voilé d'un dégradé, une vignette de ferme illustrée (8 PNG embarqués 190×200 découpés de `fermes.png`, ordre du wiki ; pictogramme SF Symbol pour une ferme de mod) et un avatar 44 pt — l'icône personnalisée de la sauvegarde si elle existe, sinon l'illustration du visage **fixe par sexe**. Le tooltip résolu affiche « Type de ferme : <nom> ».
> **Écart assumé** : coiffure, couleur de cheveux et peau sont lues dans la save mais **ne sont rendues que par le repli vectoriel**. Les teinter sur l'illustration est impraticable — ce sont des crops de l'affiche du jeu, où le brun des cheveux est celui du bois de la ferme derrière le personnage : aucun masque colorimétrique ne les sépare. Un portrait fidèle demanderait de recomposer la tête, pas de la teinter. → voir **H-T5c**.
> **Abandonné en route** (2026-09-01) : les glyphes vectoriels dessinés à la main, illisibles à cette taille, et `SaveFarmPalette` avec eux.
> **Corrigé à la revue** (2026-09-02) : lecture et écriture des champs du fermier par **enfant direct** de `<player>` (`SavePlayerFields`) — la première occurrence attrapait un monstre de quête imbriqué, ce qui affichait une fermière en homme et écrivait la santé du fermier dans le monstre ; `<whichFarm>` non entier reconnu comme ferme de mod (`SaveFarmType`) — `FrontierFarm` s'affichait « Ferme standard » ; icône personnalisée rendue au hero ; chevelure du repli replacée sur le crâne ; caches d'images sous `NSLock`.
> Corrige au passage un bug latent : `SaveManager.farmTypeName` retournait du thaï codé en dur depuis l'origine — désormais localisé via 10 clés `L10n.Saves.farmType*` + `heroFarmHelpFormat`. Architecture : `L10nResolver` protocole Core + `SaveFarmNameResolver` injecté (sans alourdir le ViewModel).


> **Ce qui tourne aujourd'hui** : un modèle de gravité pur et testé —
> `HealthIssue` (critique / avertissement / information) et
> `HealthIssueResolver`, qui agrège trois sources (diagnostics SMAPI,
> collisions de raccourcis, conflits entre mods) et trie par gravité
> décroissante, de façon stable. Le ViewModel expose `healthIssues` ;
> `systemAlertCount` en dérive, donc l'accueil, le badge de la barre
> latérale et l'écran d'alertes lisent tous la même résolution. Composant
> partagé `SeverityBadge` : glyphe **et** couleur **et** libellé, jamais la
> couleur seule. `SystemAlertsView` et `QuarantineView` sortent de
> `MainView.swift` (1519 → 1163 lignes) ; l'écran d'alertes devient une
> liste unifiée triée, avec un pied « N problèmes · M critiques ». Côté
> quarantaine : identités de ligne stables, couleurs aux tokens, troncature
> annoncée. Le rapport de restauration d'un backup d'installation quitte
> l'alerte pour un panneau à sept champs étiquetés ; `ModInstallBackupsView`
> et `ModConfigBackupsView` reviennent à un seul modificateur de
> présentation chacune (4→1 et 3→1).
> **Bug réel trouvé et corrigé en passant** : dans `ModConfigBackupsView`,
> le bouton « Restaurer » relisait la sauvegarde ciblée depuis un état déjà
> remis à `nil` par la fermeture de l'alerte — le bouton s'affichait, la
> confirmation s'ouvrait, rien n'était restauré. La suppression portait la
> même faille. Corrigé (commit `727d7e0`).
> **Écarts assumés** : la quarantaine ne fusionne pas dans la liste des
> alertes — deux questions différentes, deux onglets ; aucun changement de
> logique de détection, le lot présente ce que l'app sait déjà ; pas de
> filtre par source sur les alertes.
> **Suites après vérification à l'écran (H-T6b/H-T6c, 2026-09-02)** : l'auteur
> a constaté que l'écran signalait sans conduire — le bouton d'une ligne
> ouvrait la liste des mods entière, jamais le mod fautif, et « Voir les
> journaux » la vue générale. `HealthIssue.Action` porte désormais une cible
> (`.openMod(query:)` / `.openLogs(searchText:)`), transportée par
> `pendingModDetailFocus` et `pendingLogFocus`. `KeybindReportSection` et
> `ModConflictSection`, restées sans appelant, reviennent en feuilles depuis
> la barre d'outils de l'écran — le bouton « Écarter » d'un conflit est de
> nouveau atteignable. Mesuré ensuite sur le journal réel : une ligne
> intitulée « apiIntegration » (encart de SMAPI pris pour un mod) supprimée,
> les notices sans mod dotées d'un titre traduit, et le dossier d'un
> composant de pack redevenu résolvable.
> **Second tour d'écran (H-T6d, 2026-09-02, vérifié)** : pastille de compte sur
> chacun des deux panoramas (masquée à zéro), leur feuille élargie de 640×580
> à 980×720 — les deux alignent des noms tronqués à une ligne, un conflit en
> montre deux côte à côte. `HealthIssue.action` devient `actions: [Action]` :
> une information qui nomme un mod mène aux DEUX endroits (sa fiche et la
> ligne du journal), une ligne critique garde son chemin unique. Et
> `pendingDetailTab` ouvre la fiche sur l'onglet « État », pas sur la prose :
> c'est de l'état du mod que l'alerte parle. Sur le parc de l'auteur la
> pastille clavier affiche 78 (58 collisions + 20 conflits jeu), celle des
> conflits reste masquée.
> **Revue globale de branche (2026-09-02)** : 7 bloquants corrigés en une
> vague — la pastille comptait les notices SMAPI bénignes (`.info`) comme des
> problèmes (7 sur un parc sans le moindre échec ni conflit), pas de garde
> contre un mod à la fois `failed` et `skipped`, le bouton d'action annonçait
> toujours « Voir les journaux » même vers l'onglet Mods, les conflits
> affichaient des noms de dossiers au lieu de noms de mods, et
> `activeConflictCount` recalculait à part plutôt que de dériver de
> `healthIssues` comme le prévoyait la spec §6 bis. `[HealthIssue].actionableCount`
> (critique + avertissement, `.info` exclu) est la règle unique désormais lue
> par la pastille et le pied de liste.
**Risques** : cohabitation ancien/nouveau style pendant le chantier (bornée :
chaque lot livré est cohérent avec le système) ; `MainView` remet ses états
de détail à `nil` au changement d'onglet — tout nouvel écran suit le motif
« sheet interne à la vue » de Découvrir ; l'accueil puise dans le God module
(11 902 lignes au 2026-09-10) → touches minimales, logique pure côté `Models/`.
**Critère de succès** : plus aucun écran ne parle sa langue propre — mesurable :
zéro valeur de style hors tokens dans les vues migrées, un seul style d'item
de sidebar, Découvrir inchangé au closage.

---

> **Liste des mods continue (2026-12-27, livrée, validée à l'écran le 2026-12-27)** : la pagination à 12 mods est remplacée par une liste paresseuse aux bandeaux collants, avec menu de saut et tout replier / déplier ; plan `docs/superpowers/plans/2026-12-27-liste-continue-paresseuse.md`.

### Expérience utilisateur : navigation & accessibilité — **Axe I** · **rouvert le 2026-10-16** par l'audit UX de toutes les vues : **I-T25** (sûreté), **I-T26** (préalables), **I-T27** (navigation), **I-T28** (regroupements), **I-T29** (fonctionnalités), **I-T30** (écrans), **I-T31** (décisions), **I-T32** (finitions visuelles, a, b et c) et **I-T33** (barre latérale) livrés — avant : l'audit UX du 2026-10-02 est livré (I-T18, I-T19, à l'archive), I-T20 aussi (2026-10-07, à l'archive) ; I-T21 (groupes et corbeille d'une sélection), I-T22 (audit UX de l'onglet Performances) et I-T23 (plan de raccourcis) livrés et validés à l'écran, à l'archive ; **I-T24** (aide intégrée) livré et validé à l'écran le 2026-10-15, à l'archive ; l'accessibilité clavier et voix est cadrée le 2026-10-19 en **I-T34** (lots 1 et 2 livrés et validés, écoute guidée à faire)

Ce que H pose en **règles** (cibles ≥ 18×18, jamais la couleur seule, contraste
vérifié), I le transforme en **capacités** : naviguer au clavier, piloter à la
voix, aller partout sans souris. L'ordre n'est pas négociable pour une raison
d'économie : la bibliothèque de composants issue de H est le point d'entrée
unique — chaque trait d'accessibilité s'y pose **une fois par composant**,
au lieu d'une fois par écran sur une UI bientôt remplacée.

Cadrage volontairement léger ici : la spec SDD complète se fera à son tour,
sur les composants réels. Les tâches ci-dessous sont des hypothèses de
travail, pas des engagements.


**Audit UX du 2026-09-24** (skill `audit-ux`, rapport local
`docs/superpowers/specs/2026-09-24-audit-ux-phases2-4.md`, table de
conservation validée par l'auteur). Dans l'ordre de livraison recommandé :

**Logique et hiérarchie des actions et des informations** (demandé le
2026-09-24 au soir, règles au rapport §5 bis : un signal vit là où l'objet
se voit et porte son action ; la fréquence décide de la place ; la gravité
décide de l'ordre) :

**Audit UX du 2026-10-02 → I-T18, livré** (récit et mesures à l'archive) :
un seul langage visuel sur toutes les pages. Sa suite, **I-T19**, est livrée
aussi : l'en-tête des Mises à jour dit « tout est à jour » seulement sur un
zéro mesuré (à l'archive).

Écartées par l'audit, avec leur raison au rapport : centre de santé unique,
traduction unifiée, Mises à jour dans Découvrir (§6 d'`AGENTS.md`), vues de
parties, profils.

**Risques** : démarrer I avant H imposerait de refaire l'accessibilité sur
des écrans voués au remplacement ; la palette de commandes touche au routage
de `MainView` — le piège des états de détail remis à `nil` au changement
d'onglet s'applique à chaque saut.
**`§audit-stardrop-nativemac` — idées relevées le 2026-10-04**
([audit du concurrent natif](audit-stardrop-nativemac.md)) ; à cadrer avec le reste
de l'axe — l'un des rares domaines où le port devance nos écrans. I-T21 en est
issu, livré et archivé.

**Audit UX du 2026-10-16 — toutes les vues** (skill `audit-ux`, rapports
locaux `docs/superpowers/specs/2026-10-16-audit-ux-phase1.md` et
`…-phases2-4.md`). Objectif de l'auteur : simplifier la navigation, minimiser
les clics, regrouper logiquement, faciliter les parcours, proposer des
fonctionnalités utiles. Méthode : l'app lancée et pilotée en lecture seule
(430 captures, 17 parcours **mesurés** en clics), quatre rapports d'agents,
relecture Fable 5.1. Conclusion : **aucune page ne fusionne** (21 fusions
écartées avec leur raison) ; le gain est dans les portes (une sur deux arrive
à côté) et dans trois tâches impossibles aujourd'hui. **I-T25 (lot L0,
sûreté), I-T26 (L1, préalables) et I-T27 (L2, navigation) livrés le 2026-10-16**, **I-T28 (L3, regroupements), I-T29 (L4, fonctionnalités) et I-T30 (L5, écrans) le 2026-10-17**, à l'archive. Les identifiants de fiche
(N-xx, R-x, E-x, P5-x, X0–X6) renvoient au rapport.

**Audit visuel du 2026-10-18 — identité et finition de toutes les vues.**
Méthode : inspection statique de **254 fichiers SwiftUI / 310 types `View`**,
puis contrôle des **13 destinations principales** à la fenêtre minimale réelle
de **820×700**, en modes clair et sombre. Conclusion : **pas de refonte de
marque**. La direction retenue reste « macOS natif + identité StarHubFR
discrète » ; l'écart vient surtout des surfaces sombres, de la densité et de
rangées non adaptatives. Le défaut fonctionnel isolé **X137 est livré** ; les
finitions deviennent les trois passes de **I-T32**. **I-T32a est livré dans
son périmètre retenu** : surfaces neutres dynamiques et relief des cartes ;
l'auteur conserve les titres natif et de contenu en double. **I-T33 est livré**
avant les retouches des deux listes concernées, comme prévu. **I-T32b et
I-T32c sont livrés et validés à l'écran le 2026-10-19, lot validé : I-T32 est
clos** (récit à l'archive).

- [ ] **I-T34 — Clavier seul et VoiceOver, relevé du 2026-10-19.** Relevé
      statique (rapport local `docs/superpowers/specs/2026-10-19-accessibilite-releve.md`)
      depuis I-T3/I-T6 : 363 fichiers créés sans relevé dédié.
      - **Lot 1 — Noms VoiceOver**, *livré et validé à VoiceOver par l'auteur le 2026-10-19* :
        15 sélecteurs `labelsHidden` titrés (`L10n.A11y`, 13 chaînes, deux
        titres repris : catégorie, étiquette), choix de l'éditeur de config au
        nom de son option, case du plan de raccourcis au nom du mod, quatre
        boutons à icône nommés par `iconHelp` (corbeille d'une sauvegarde de
        config, annulation du téléchargement Nexus, avatars de l'éditeur de
        partie, index des sections du Diff, qui ne lisait que son compte).
      - **Lot 2 — Sorties clavier**, *livré et validé au clavier par l'auteur le 2026-10-19* :
        Échap ferme six feuilles qui n'avaient pas de sortie
        (`.cancelAction` sur « Annuler », ou `onExitCommand` quand Entrée
        tient déjà le bouton de fermeture ; jamais pendant le nettoyage d'une
        partie). « Copier la ligne » du journal reste au clic droit :
        « Tout copier », la sélection du texte et le menu de VoiceOver
        (VO-Maj-M) couvrent le besoin, et rendre 2 000 lignes focusables
        coûterait cher au défilement.
      - **Lot 3 — Écoute guidée par l'auteur** : tâches représentatives au
        clavier seul et à VoiceOver (mettre un mod en pause, mettre à jour,
        installer une traduction, lancer une mesure, restaurer une
        sauvegarde) ; trancher aussi le clic sur le graphique de fluidité
        (sans équivalent clavier) et la relecture des infobulles de
        `truncatedHelp`. · **M**

**Suites d'I-T32, hors lot** : poursuivre les migrations littéral → jeton
(149 couleurs nues et 367 `padding` littéraux relevés avant I-T32a) au fil des
vues touchées, **à valeur égale seulement** — un jeton qui change la mesure
change le rendu ; le littéral reste alors, avec sa raison en commentaire. À
trancher par l'auteur : le bouton de lancement de l'accueil est vert, couleur
que la règle d'identité réserve aux états. Pour la recette VoiceOver : `.help`
pose aussi l'aide d'accessibilité, donc un texte tronqué y est relu en
indication différée.

Hors audit, à instruire : la fermeture inexpliquée de l'app pendant la capture
(passage en grille de la liste, non reproduite).

**Critère de succès** : les tâches représentatives s'exécutent au clavier
seul, et VoiceOver restitue chaque écran majeur sans piège.

---

### Horizon 2.0 — Packs, distribution & pédagogie — **Axe E**

#### E1 — Packs

- [ ] **E1-T1** — Créer un pack distribuable (mods + versions + configs) et le réinstaller
      ailleurs ; création automatique d'un profil portant le nom du pack. · **L**
- [ ] **E1-T2** — Pack de configurations seules (sans les mods). · **M**

#### E2 — Distribution & documentation

> ✅ **E2-T1, E2-T2 et E2-T4 sont livrés.** Leur récit vit dans [`roadmap-archive.md`](roadmap-archive.md) ; l'index du §11 dit lesquels.

- [ ] **E2-T3** — Captures d'écran, page Nexus, distribution hors App Store (signature,
      notarisation, ou **Sentinel** pour lever la quarantaine côté utilisateur). · **M**
      *Le 2026-10-15* : la levée de quarantaine par Sentinel est documentée pour l'utilisateur
      (README FR/EN, guides) ; signature et notarisation restent ouvertes.
      *Le 2026-12-27* : proposé en tête des priorités (§8.5) avec les mises à
      jour automatiques par **Sparkle** — l'app n'est installable et tenable à
      jour qu'en contournant Gatekeeper, ce qui borne l'audience de la page
      Nexus. Sparkle exige une app signée : les deux vont ensemble.

#### E3 — Éditeur de sauvegardes *(à arbitrer avant engagement)*

- [ ] **E3-T1** — Décider du périmètre en s'inspirant de `colecrouter/stardew-save-editor`
      (inventaire, relations, recettes). Corruption de save = perte irréversible : n'ouvrir
      ce chantier qu'avec backup automatique et validation stricte. · **L**

**Le passage en 2.0.0** se justifie par le changement de nature du produit (StarHubFR
devient distribuable et partageable), pas par une rupture d'API.

---

### Horizon 2.x — Mutualisation communautaire — **Axe D3**

#### D3 — Diagnostics et mesures partagés entre utilisateurs (cf. `circinus.sh`)

**Volontairement non chiffré.** Ce n'est pas une tâche de développement mais une décision
produit. Trois verrous à lever *avant* d'écrire la moindre ligne :

1. **Infrastructure** — il faut un service serveur, donc un hébergement, une
   disponibilité, un coût récurrent et une maintenance. StarHubFR est aujourd'hui une app
   locale sans backend : c'est un changement de nature du projet.
2. **Données personnelles** — un log SMAPI contient des chemins de fichiers
   (donc le nom de session macOS), la liste complète des mods, parfois des noms de
   sauvegarde. Toute remontée impose anonymisation, consentement explicite, RGPD, et une
   politique de conservation.
3. **Modération et confiance** — des mesures agrégées non filtrées produisent des verdicts
   faux (« ce mod est lent ») fondés sur des configurations non comparables. Il faut un
   seuil de représentativité et une façon de contester.

- [ ] **D3-T1** — *(préalable)* Décider si StarHubFR devient un produit avec backend.
      Tant que la réponse n'est pas oui, les tâches ci-dessous n'existent pas.
- [ ] **D3-T2** — Étudier `circinus.sh` : quelles données remontent, sous quel consentement,
      quelle granularité d'agrégation. · **S**
- [ ] **D3-T3** — *(voie sans backend, à considérer d'abord)* Export/import d'un rapport de
      diagnostic anonymisé que les utilisateurs partagent **eux-mêmes** (forum, Discord).
      Livre 80 % de la valeur d'usage pour ~5 % du coût, et prolonge **E2-T1**. · **M**

---

## 6. Hors périmètre — et pourquoi

| Piste | Décision | Raison |
| :-- | :-- | :-- |
| Ingestion des données de **Performance HUD** (mod 40509) | **Écarté** | Overlay in-game, aucune sortie structurée parsable — le doc de veille le conclut lui-même. Reste en recommandation documentaire (**D1-T1**). |
| **Mesure FPS maison** par instrumentation du jeu | **Écarté, reformulé** | Impossible depuis une app externe : SMAPI n'expose ni FPS ni mémoire à un tiers hors du process. Remplacé par la mesure avant/après de la sonde (**D5-A**, **D5-C** ; D1-T5, sur Profiler, est clos), qui répond au même besoin — « quel est l'impact de ce nouveau mod ? » — avec des données réelles. |
| **xnbcli** / conversion d'assets `.xnb` | **Écarté** | Outillage de moddeur, hors de la promesse « gérer et traduire ses mods ». *Nuance* : la lecture de `Content/Strings/*.xnb` reste pertinente pour le glossaire de **C3-T4**. |
| **SMAPI-Android-Installer**, moteur de jeu open-source | **Écarté** | Sans rapport avec une app macOS de gestion de mods. |
| Copier les **profils Stardrop** tels quels | **Écarté** | Le clonage sans dimension FR reproduit un concurrent sans raison d'exister ; **B3-T4** relie au contraire profil, diagnostic et couverture de traduction. |
| *audit* Activation Stardrop par **junctions/symlinks** (`SMAPI_MODS_PATH`) | **Écarté** | Choix d'architecture différent du préfixe `X`/`.X` natif SMAPI : plus complexe et dépendant des permissions OS. Notre convention reste plus simple et fiable. Cf. `docs/audit-stardrop.md`. |
| *audit* **`SimpleObscure`** (chiffrement maison de la clé Nexus côté Stardrop) | **Écarté** | Obfuscation : clé AES + IV stockées en clair à côté du ciphertext. Inférieure au **Keychain macOS** que StarHubFR utilise déjà. |
| *audit* **Auto-update in-app façon Stardrop** (move + restart) | **Écarté (pour l'instant)** | Fragile sur macOS. Si on l'ouvre un jour → **Sparkle**, pas ce bricolage. *Proposé le 2026-12-27 avec E2-T3 (§8.5) : Sparkle, après la signature.* |
| **Plusieurs thèmes** (Stardop en a 12) | **Écarté** *(2026-12-27)* | Peu de valeur pour beaucoup de surface à tenir : chaque vue se vérifie déjà en clair et en sombre (axe H). |
| **D'autres langues d'interface** (le fork JordanQD ajoute le chinois) | **Écarté** *(2026-12-27)* | L'app parle `en` et `fr` (`AGENTS.md` §3) : le positionnement français est sa raison d'être, chaque langue de plus double la relecture. |
| **Backend communautaire** (D3) avant la voie sans serveur | **Reporté** *(2026-12-27)* | D3-T3 (rapport exporté, importé) se tente d'abord ; un serveur engage hébergement, consentement et maintenance. |
| Collections Nexus (complétude d'un modpack) | **Reporté** | Fort couplage à des collections mouvantes ; à reconsidérer après **E1**. |

*(La piste GMCM/Modern Config Menu a quitté cette section, a été instruite en **C4-T3**
le 2026-08-28, et y revient : **aucun des deux n'écrit de schéma hors du jeu**. Le spike
a en revanche trouvé la source qui manquait — le `ConfigSchema` de Content Patcher, en
**C4-T4**. Détail : `docs/audit-config-menus.md`.)*

---

## 7. Axe F — Dette technique (transverse, à répartir)

Ce n'est pas une release : c'est une contrainte qui traverse toutes les autres.

> **Méthode, ordre des extractions et état d'avancement : [`REFACTORING.md`](REFACTORING.md).**
> Ce document-ci ne garde que les tâches ; le comment vit là-bas.

- [ ] **F1** — **Découper le God module.** `StarHubTHViewModel.swift` fait
      **7 925 lignes** au 2026-10-16 (**7 999** le 2026-10-15 ; tranches 23 à 25 de `REFACTORING.md` §5 : le relevé des fonctions nées depuis le 2026-09-14 est épuisé ; **10 084** le 2026-09-14 ; **11 902** le 2026-09-10 et **4 296**
      au relevé initial du 2026-07-30 — la pente s'est inversée le 2026-09-10, quand
      le cliquet de taille par fichier a fermé les ~16 000 lignes de marge muette :
      **−1 818 lignes en quatre jours**, contre ~285 lignes/jour de croissance la
      semaine d'avant) et concentre profils, scan,
      Nexus, logs, configs et sauvegardes. ⚠️ **Le reste de ce paragraphe date du
      2026-09-10 et son mécanisme n'existe plus** : il portait **135 `@Published`**
      sur l'unique `ObservableObject` qu'observe toute la fenêtre — dont **70 sans
      `private(set)`**, soit les 75 du cliquet moins 5 ailleurs dans le dépôt —
      et **52 accès directs à `UserDefaults`**. Le chantier A les a **tous** convertis
      à `@Observable` le 2026-09-11 : **0 `@Published`** dans le fichier au
      2026-09-14 (les 26 que rend un `grep` nu sont **toutes** en commentaire — piège
      connu du dépôt). La grandeur qui a pris leur suite est l'état stocké du cliquet,
      `viewmodel_stored_state` : **128 → 82 (2026-09-12) → 76**. (Compté hors commentaires,
      comme `check_standards.py` : un `grep` nu gonfle ces deux nombres à 166
      et 73.) C'est un sixième des 71 956 lignes Swift du dépôt.
      ✅ **Point 1 du §5 livré le 2026-09-10 — le registre des mods installés.**
      `StarHubTH/Stores/InstalledModRegistryStore.swift` inaugure le dossier `Stores/`
      tranché le 2026-08-01 et jamais créé depuis ; il est inscrit aux `sources:` de
      `StarHubTHCore`, donc **testé** et pas seulement déplacé. 22 tests neufs, dont les
      trois mécanismes de sûreté que rien ne vérifiait (copie de secours à chaque
      écriture, restauration depuis le secours avec promotion, purge des blobs corrompus)
      — les sept mécanismes prouvés rouges par sabotage. VM **11 902 → 11 657**,
      `oversized_excess_lines` 27 414 → 27 169. **Écart assumé au plan** : le protocole
      `PreferenceStoring` de l'amont est **écarté** — `UserDefaults` entre déjà par
      l'initialiseur dans trois stores Core testés, et le port aurait ajouté une seconde
      façon d'injecter les préférences (raison au §3 de `REFACTORING.md`).
      ✅ **Point 2 du §5 clos le 2026-09-10 — la règle de cadrage de la liste.**
      `Models/ModListScoping.swift`, en trois lots : les prédicats à valeurs, la
      couverture française, puis la catégorie, la composition et le tri. **49 tests**
      sur la règle qui décide de ce que la liste montre *et* de ce sur quoi « Tout
      activer » agit (X57) — elle n'en avait aucun. Le plan annonçait cinq dépendances
      croisées ; neuf mesurées, mais **sept étaient des valeurs**, d'où deux closures
      seulement (`category(for:)`, `anomaly(for:)`), gardées **paresseuses** : les
      résoudre d'avance ferait un balayage inconditionnel des 949 mods sur le chemin
      même que **F3** met en cause. Trois déviations consignées au §6.
      ⚠️ **Ordre d'extraction re-dérivé le 2026-09-10** dans
      [`REFACTORING.md`](REFACTORING.md) §5 : l'ancien avait été écrit contre un VM de
      4 153 lignes et ne couvrait plus que 7 % du fichier. Le relevé s'y fait désormais
      sur les déclarations et **jamais sur les `// MARK:`** — elles mentent : la moitié
      du bloc de tête (`scanMods`, `L(_:)`, `selectGameDir`…) vit sous une étiquette
      « Couverture française d'un profil ».
      **Méthode imposée par l'environnement** : `swift test` est inutilisable ici, donc un
      refactor n'a pour filet que la **compilation** (`python3 build_app.py`) — ce qui
      exclut tout big-bang. Deux règles :
  - [x] **F1-T1** ✅ *(terminé le 2026-08-01 par `b25a550` — case corrigée le 2026-09-04, l'item se déclarait lui-même terminé)* — Extraire deux domaines nets et autonomes en types dédiés, chacun dans
        un commit isolé, sans changement de comportement. · **M**
        **Domaine 1 livré le 2026-08-01 — journal SMAPI**, en trois commits :
        `LogEntry` sort du ViewModel (sa présentation `Color` l'excluait du module testable),
        `SmapiLogParser` est extrait avec 9 tests, puis le bloc des mises à jour avec 4 tests.
        Le ViewModel passe de 4390 à 4239 lignes. **Sonde préalable décisive** : un
        `@MainActor final class … : ObservableObject` **compile dans `StarHubTHCore` et
        s'y teste** — c'est ce qui rend l'extraction de stores payante ici, et non un
        simple rangement sans filet. Vérifié puis retiré.
        **Domaine 2 livré le 2026-08-01 — catalogue des traductions** : le découpage du
        tableau Markdown passe en Core avec 11 tests (`ThaiTranslationTable`), et
        `ThaiTranslationMod` perd les deux méthodes qui prenaient le ViewModel en
        paramètre — un modèle remontant d'une couche, ce qui l'excluait du module
        testable (correction 2.1 de l'upstream). Une des deux était morte.
        **F1-T1 est donc terminé** : le ViewModel passe de 4390 à 4153 lignes sur la
        journée, avec 24 tests neufs là où il n'y en avait aucun.
        La suite de l'axe F relève de **F1-T2** (règle permanente : toute fonctionnalité
        neuve naît dans son propre type) — que le plan du hub de traduction respecte déjà,
        sa logique pure naissant directement en Core.
        **Audit de l'upstream** (`AppleBoiy/StarHubTH`, refactor phases 0-9 achevé le
        2026-07-25, postérieur à notre fork) : leur découpage par couches
        `Models/ → Services/ (protocole + Live) → Features/<X>Store → vues`, avec un
        `Tests/Stubs/` par protocole, est la référence. **Non repris** : XcodeGen, les
        tests `XCUIApplication` et la capture d'écran — ils dépendent d'une chaîne de build
        que nous n'avons pas. Leurs correctifs *pendant* le refactor valent plus que leur
        plan : c'est ainsi qu'a été trouvé le bloc de mises à jour jamais détecté (corrigé
        ici même) et le `uniqueId: ""` des groupes ci-dessous.
  - [ ] **F1-T2** — **Règle permanente** : chaque axe extrait ce qu'il touche. Une
        fonctionnalité nouvelle ne rentre plus dans le VM ; elle arrive dans son propre
        type, que le VM se contente d'appeler. *(Le risque noté en v1.15 disparaît alors
        de lui-même.)*
        ✅ **La règle est devenue opposable le 2026-09-10** — elle ne l'était pas :
        posée le 2026-08-01, violée par **tous** les axes livrés depuis, pour
        +7 606 lignes de ViewModel. `check_standards.py` porte désormais deux
        compteurs de taille de fichier (`oversized_files` 37,
        `oversized_excess_lines` 27 414), repris du `check_file_length` de
        l'amont **avec un écart nécessaire** : leur version ne compte que les
        fichiers en dépassement, donc elle serait restée figée à 37 pendant que
        le VM triplait. Le second compteur monte à chaque ligne ajoutée à un
        fichier déjà trop gros, et tombe dès qu'un découpage repasse sous le
        seuil. Une hausse délibérée demande un `--update` visible dans le diff.
        ⚠️ Cela ne *fait* pas le refactor : cela empêche seulement de l'annuler
        au fil de l'eau.
        **Première application du sens inverse (2026-09-07)** — extraire ce qu'on
        veut tester : les quatre enums de cadrage de la liste (`ModFilter`,
        `FrenchTranslationScope`, `CategoryScope`, `ModSortOrder`) descendent de
        `ModListView.swift` vers `Models/ModListFilters.swift`, et `NexusCategory`
        entre dans le module (`AppDesignCore` y prouve que SwiftUI compile).
        `ModListFilters` devient testable : **11 tests de caractérisation**,
        dont le contrat de pagination — tout critère qui change le nombre de
        résultats ramène à la page 1, le tri n'y touche pas, et `focus(on:)`
        lève tout filtre susceptible d'écarter. C'était le déblocage que X91
        avait laissé documenté. 2 370 tests verts.
- [ ] **F10** — **Un juge qui tourne à nouveau, et vite** *(proposé le
      2026-12-27)*. (a) CI macOS sans runner depuis le 2026-12-02 (arm64 et
      Intel, dépôt public : la facturation est hors de cause) : ticket au
      support GitHub, ou runner auto-hébergé sur le Mac de l'auteur — alors
      **d'abord** Settings → Actions → « Require approval for all external
      contributors », limiter le job à `push` ne protège rien (une PR de fork
      apporte ses propres workflows). (b) Suite de tests : ~25 min pour un
      seul `swift test --filter` en local (263 paquets) ; séparer une suite
      rapide (Core pur, à chaque changement) de la suite complète (nuit ou
      CI), et mesurer où passe le temps (compilation ou exécution) avant de
      découper. · **M**

---

## 7 bis. F7 — l'onglet Traduction met 1,7 s à s'ouvrir *(mesuré le 2026-09-12)*

**Le constat, de l'auteur** : ouvrir une fiche de mod depuis la couverture
française d'un profil a « un gros temps de latence ». Vérifié, mesuré sur le
parc réel — ce n'est pas une régression de P8, c'est préexistant.

**Mesure, chaîne complète du `.task` de `TranslationDiffView` :**

| mod | clés | `diffRows` | reste | total |
| --- | --- | --- | --- | --- |
| `.Bear Family Custom NPCs` (1,6 Mo, **pas de `fr`**) | 10 597 | **1 730 ms** | 42 ms | 1 772 ms |
| `[CP] Stardew Valley Expanded` (2,7 Mo) | 11 317 | **2 315 ms** | 70 ms | 2 385 ms |
| `[CP] Sunberry Village` (1,4 Mo) | 5 385 | **1 180 ms** | 58 ms | 1 238 ms |

`diffRows` fait **98 %** du temps. Sa décomposition, sur le fichier de
1 666 587 caractères :

| étape | temps | part |
| --- | --- | --- |
| décodage (`Data` → `String`) | 2 ms | — |
| **`I18nLenientParser.parse`** | **1 041 ms** | 63 % |
| **`I18nOutline.read`** | **543 ms** | 32 % |
| le diff lui-même (dictionnaires) | 90 ms | 5 % |

**La cause : six passes caractère par caractère sur le même fichier.** Le
parseur tolérant en fait cinq, chacune reconstruisant une `String` complète
(`stripComments`, `stripTrailingCommas`, `quoteBareKeys`,
`escapeRawControlCharacters`, `neutralizeDuplicateKeys`) avant
`JSONSerialization` ; puis `I18nOutline.read` en refait une sixième, pour
l'ordre et les sections.

⚠️ **Une hypothèse mesurée puis écartée** : `Array(text)` (la
matérialisation en `Character`, soupçonnée parce que `I18nOutline` indexe un
tableau de clusters) ne coûte que **16 ms** sur ce fichier — 12 ms en
scalaires, 0 ms en UTF-8. Le coût est dans les **boucles**, pas dans la
conversion.

**Deux remèdes possibles, à arbitrer :**

1. ~~**Un cache de diff par empreinte de fichiers.**~~ ✅ **Livré le 2026-09-12**
   (17e62d5 + 5a2f38f) — `TranslationDiffCache` (Core, trois entrées LRU, 11
   tests dont cinq sabotages) : gain mesuré **1 731 ms → 0,3 ms** à la
   réouverture. Son invalidation est **explicite**, pas déduite de l'empreinte :
   une correction de même longueur dans la même seconde la laisse identique.
   Sept chemins d'écriture câblés — six par l'entonnoir
   `invalidateFrenchCoverage(for:)`, un direct (`recoverTranslationKeys`,
   qui doit garder ses baselines ; trou trouvé par la vérification du
   câblage, corrigé dans le même mouvement). **La première ouverture coûte
   toujours 1,7 s.** À noter : la passe de couverture de profil vient de lire
   ces mêmes fichiers juste avant, pour un autre résultat.
2. **Fusionner les passes.** Une seule traversée rendrait les paires, l'ordre
   et les sections. Le gain porterait sur la première ouverture aussi, mais
   le parseur tolérant porte des règles mesurées et des bugs historiques
   (clé dupliquée → le jeu retient la dernière, commentaires bloc, clés
   nues, caractères de contrôle bruts) : y toucher demande que chaque règle
   reste prouvée.

Le 1 est livré et couvre le geste courant (rouvrir une fiche). Le 2 reste
ouvert — le faire si la première ouverture reste trop lente à l'usage.

## 8. Ordre recommandé et arbitrage

### 8.0 Priorité courante — **le risque de perte de données** (2026-09-04)

Les 73 items ouverts ont été confrontés au code le 2026-09-04, un par un : pas
lus, **vérifiés** — la condition que chacun affirme, cherchée là où il dit
qu'elle est. Résultat de la passe : **une case fausse** (`F1-T1`, terminé le
2026-08-01, son propre corps l'écrivait), **un doublon d'une tâche livrée**
(`R4` = `B3-T5`), **un constat neuf** (`X59`, trouvé en vérifiant `R2`) ; tous
les autres constats sont **encore vrais aujourd'hui**. `X59` a été **clos le
même jour, sans correctif** : la vérification qui l'a ouvert s'était arrêtée au
paramètre `completion`, sans lire les cinquante lignes où la méthode montre
elle-même l'alerte. Un constat n'est acquis qu'une fois le chemin lu **jusqu'à
l'écran**.

L'ordre ci-dessous répond à une question précise — *qu'est-ce qui peut détruire,
corrompre ou faire disparaître quelque chose sans le dire ?* — et non à
« qu'est-ce qui a le plus de valeur ». Les deux ne donnent pas le même ordre.

**P1 — peut faire perdre quelque chose**

| Rang | Item | Ce qui se perd | Ce que la vérification a établi |
|---|---|---|---|
| ~~1~~ | ~~**X55**~~ | ✅ **Corrigé le 2026-09-04** — politique « on efface tout » tranchée par l'auteur. 35 entrées fantômes mesurées dans les préférences réelles au moment du correctif ; les anciennes restent, les balayer heurterait X25. Voir l'archive |
| ~~2~~ | ~~**X25**~~ | ✅ **Livré le 2026-09-04** — l'écran « Entretien » : inventaire mesuré (1,80 Go de sauvegardes, 340 dossiers orphelins, 35 clés mortes, 1 seule copie protégée), purge par cran sous confirmation, nettoyage explicite des orphelins et clés — jamais de passe automatique. Voir l'archive |
| ~~3~~ | ~~**R6**~~ | ✅ **Livré le 2026-09-04** — la règle extraite dans `ProfileApplyPlan` (Core), 10 tests dont la propriété sur 200 parcs engendrés. Verdict : **idempotent**, la seconde passe ne redemande que ce que le disque a refusé. Ce que la propriété a mis au jour : `X60`. Voir l'archive |
| ~~4~~ | ~~**R2**~~ | ✅ **Livré le 2026-09-06** — garde jeu (refus net, quatre entrées), journal write-ahead + dialogue de reprise au lancement, blocage de l'adoption silencieuse après crash, desync marqué au saut jeu ouvert. Le « backup timestamped » RimManager écarté : l'état pré-apply = le plan, quelques Ko. Voir l'archive |
| ~~4bis~~ | ~~**R2bis**~~ | ✅ **Livré le 2026-09-07** — complément trouvé en vérifiant R2 : le bouton de lancement pouvait repartir une seconde instance dans la fenêtre aveugle où le jeu n'apparaît pas encore dans `NSWorkspace`. Refus net jeu ouvert + délai de 10 s (`GameLaunchGate`). Voir l'archive |

**P2 — masque une information, ou en affirme une fausse**

| Rang | Item | Ce qui est caché ou faux |
|---|---|---|
| ~~5~~ | ~~**X59**~~ | ✅ **Constat faux, clos le 2026-09-04** — l'alerte existe et nomme les mods : `applyProfileToFilesystem` appelle `showModal` avant de rendre la main, et `MainView` porte le `.alert` en permanence. Le `_` du changement de profil ne jette qu'un **compte**, pas le signal. Voir l'archive |
| ~~6~~ | ~~**X31**~~ | ✅ **Corrigé le 2026-09-04** — marqueur et journal départagés par leur date d'écriture (`SmapiVersionEvidence`, 13 tests). Voir l'archive |
| ~~7~~ | ~~**X54**~~ | ✅ **Corrigé le 2026-09-04** — deux clés neuves : l'ajout nomme le mod, l'import dit combien de favoris sont entrés. Voir l'archive |
| ~~8~~ | ~~**X49**~~ | ✅ **Corrigé le 2026-09-04** — jeton d'époque (`RequestEpoch`, Core, 6 tests) sur la recherche **et** sur la fiche, second exemplaire trouvé en câblant. Voir l'archive |
| ~~9~~ | ~~**F6-T4**~~ | ✅ **Livré le 2026-10-08, d'un bloc** — clé normalisée à l'écriture, migration à la lecture, lecteurs tenus par le type `ModVersionAnchors`. Toujours 0 observable sur le parc (413 ancres). Voir l'archive |
| 10 | ~~**X58**~~ ✅, ~~**X60**~~ ✅, ~~**C2-T4**~~ ✅, ~~**X47**~~ ✅ | ~~Ce qu'un mod garde en silence~~, ~~l'échange de noms de dossier qu'un profil ne peut pas faire~~, ~~les lots smapi.io abandonnés après un échec~~ *(corrigés le 2026-09-05 — voir l'archive)* et ~~les clés de config perdues à une mise à jour~~ *(livré le 2026-09-08 — la case C2-T4 ci-dessus porte le constat)* |

**P3 — latent : la condition est vraie, zéro exemplaire sur le parc**

~~`F4`~~ ✅ (clos le 2026-10-07, non reproduit),
~~`F6-T1`~~ ✅ (livré le 2026-10-08), ~~`F6-T3`~~ ✅ (livré le
2026-10-08). Vérifiés un par un : tous encore exacts, aucun ne se manifeste.
À traiter quand on passe à côté, pas pour eux-mêmes.

**P4 — chantiers et fonctionnalités** *(rien à perdre, tout à construire)*

Par lot, dans l'ordre de ce que l'axe « perte de données » recommande de faire
ensuite : **F2** (audit sécurité et perf — c'est lui qui trouverait les X à
venir), ~~**F5**~~ *(clos le 2026-09-10 : dossier de données, domaine de
préférences et Trousseau propres au fork — le plan du 2026-08-26 exécuté avec
re-mesures ; X105 pour `Backups/` livré le 2026-09-10, §11)*, puis ~~**C4**~~ *(clos le
2026-09-09 : T1 et T7 livrés, T8 réfuté et coché sans code — §8.2)*,
~~**H**~~ *(clos le 2026-09-09)*, ~~**A**~~ *(0 ouvert le 2026-10-08 : A5-T9 laissé sans code, le reste livré)*, **D2**
(télémétrie tierce) et la sonde (**D4/D5**), **C3/C5** *(C6 abandonnée le 2026-09-24,
mesure)*, **I** (accessibilité — **débloqué**, H est clos),
**E1–E3** et **D3** (horizon, sous décision produit).

**Non classés ici parce qu'ils attendent une décision, pas un développement** :
~~`X55`~~ *(politique de purge — **rien n'attend** : tranchée « on efface tout »
le 2026-09-04 et implémentée (`ModRemovalPurge`). Son seul reliquat assumé —
les 35 entrées fantômes déjà en place, à balayer « comme un ménage explicite,
jamais comme un automatisme » — est **couvert par X25** :
`MaintenanceInventory.stalePreferenceKeys` juge exactement les quatre magasins
que X55 a câblés, sous bouton, avec la garde du parc vide que X55 réclamait.
**Mesuré sur les préférences réelles le 2026-09-09 : 0 fantôme** sur 735
entrées — 537 horodatages d'activation, 188 identifiants Nexus, 10 configs de
profil, tous pointant sur un dossier existant. Ne pas rouvrir)*,
`X103` (suppression des mods : corbeille **et** rétention des archives Nexus
livrées le 2026-09-09 — corrigé ici le 2026-10-05, la case parlait d'autre
chose), `D3-T1`
(un backend ou non), `F1-T2` (règle permanente, pas une tâche).


L'ordre **A4 → C → B → A → D → E** se justifie ainsi :

1. **La bissection d'abord** parce qu'elle est en tête de la liste de l'auteur, qu'elle
   réutilise une mécanique existante, et qu'elle résout le problème le plus douloureux à
   grande échelle : trouver le mod fautif parmi des centaines.
2. **La traduction FR ensuite** parce que c'est la seule promesse du dépôt encore non
   tenue dans les fonctionnalités, et le seul axe introuvable ailleurs — sur macOS, la
   référence i18n existante est Windows uniquement. Tant qu'il n'est pas livré, StarHubFR
   reste un fork techniquement bon mais substituable.
3. **L'ergonomie (B)** ensuite : ce sont des dettes d'usage sur des fonctionnalités déjà
   payées (profils, backups, fiche mod), donc un fort rapport valeur/effort.
4. **La compatibilité (A2)** est utile mais dépend d'une source externe dont l'avenir est
   annoncé comme incertain : ne pas en faire un pilier.
5. **D et E** sont des extensions ; les ouvrir avant que C soit stable reproduirait
   exactement la dispersion que le doc de veille reproche.

**Cet arbitrage est tranché — par les faits.** La question posée ici était :
*réparer d'abord une modlist qui casse, ou tenir d'abord la promesse francophone ?*
Les deux ont été faits. La bissection est sortie en v1.11.0, et l'axe C a suivi sans
attendre : diagnostic (v1.13.0), éditeur (v1.15.0), glossaire et IA locale
(v1.16.0), les trois voies sans modèle local (v1.17.0). Le « plus petit incrément
qui rende le positionnement défendable » — `C1` + `C2` — est livré depuis la
v1.13.0.

**L'arbitrage ouvert aujourd'hui.** La pré-traduction est complète depuis la
v1.17.0 : locale, par son propre chat, par API distante, plus la traduction
d'une sélection — toutes validées à l'écran. Ce qui reste de C n'est plus une
promesse tenue à moitié mais des extensions : l'export ZIP, C4 la config
lisible, C5 le hub agnostique de la langue. Le raisonnement du point 3 ci-dessus
plaide pour **ouvrir B** (profils, backups, fiche mod — des dettes d'usage sur
des fonctionnalités déjà payées) dès que C est *stable* : il l'est.

**Où en est B (2026-08-24).** Ouvert le 2026-08-21, livré dans cet ordre :
**B4** en entier sauf T4 (page des sauvegardes navigable, compte rendu de
restauration, restauration qui remplace le mod là où il est), puis **B3-T1/T3**
(profil vide par défaut, duplication) et **B3-T4 partiel** (mods manquants).
Trois défauts trouvés en chemin, tous corrigés : l'application d'un profil
gelait l'interface, un échec d'application était écrit dans le profil comme s'il
avait été voulu, et une restauration déposait un second dossier du même mod.

**Ce qui a suivi, le même jour** : B3-T4 complété (dépendances non satisfaites,
en réutilisant `ModDependencyStatus` sur l'état *futur* du parc) et **B4-T4**
livré en entier — récupération d'un fichier isolé, puis clé à clé pour les
traductions. Le tout est sorti en **v1.18.0**.

**Ce que B garde de plus valeureux**, dans l'ordre où je le prendrais :
1. ~~**B2-T6**~~ et ~~**B2-T2**~~ *(livrés)* — deux affichages dont la donnée
   était déjà là. Chacun a ouvert une suite : **B2-T8** (la porte de back-off
   peut s'aligner sur l'instant de remise à zéro, désormais connu) et **B2-T9**
   (trier la liste des mods par poids — sur le parc réel, 12,7 Go dorment dans
   des mods en pause, et rien ne dit encore lesquels sans ouvrir 863 fiches).
   B2-T9 est livré à leur suite (poids par ligne, tri, total du cadrage).
2. ~~**B3-T2**~~ *(livré)* — favoris de mods, avec « importer les favoris dans
   ce profil ». L'import renseigne `ProfileModMetadata` dans la même passe :
   sans quoi le diagnostic de profil n'aurait plus su nommer les mods entrés
   par ce chemin, des mois plus tard.
3. ~~**B1-T3**~~ *(livré)* — pastilles d'anomalie dans la liste des mods.
   Ce que la mesure a tranché : compter toutes versions confondues aurait fait
   crier la pastille pour des problèmes déjà réglés par une mise à jour.
4. **B3-T5** (configs par profil) reste le plus gros et le plus risqué : il
   écrit dans les configs des mods. À instruire avant d'engager.

**Ce que B4-T4 laisse ouvert** : les sauvegardes de configs
(`Backups/ModConfigs`) comme seconde source de récupération, et une porte
d'entrée depuis l'onglet Traduction d'un mod — aujourd'hui la comparaison ne
s'atteint que depuis la page des sauvegardes.

**G — Découverte (2026-08-27 → 2026-08-28).** Spec rédigé puis relu
sceptiquement (deux erreurs de fait corrigées), spike mené sans clé — l'API
GraphQL v2 répond non authentifiée — puis les trois tâches livrées d'affilée.
Ce que le spike a coûté de ne pas avoir vu : son relevé de `ModsFilter` ne
listait que 4 champs sur 27, et il a fallu réinterroger l'introspection le
lendemain pour trouver `categoryName`. **Réinterroger `__type` en entier avant
de conclure qu'un filtre n'existe pas** — en curl, jamais en python
(Cloudflare, code 1010). Reste ouvert : les vignettes en cache d'une version
antérieure ne portent pas `categoryId` (pastille absente jusqu'au premier
rafraîchissement), et `languageName` existe au filtre — piste pour la sélection
FR sans passer par le tag.

### 8.1 Cadrage X103 — la suppression peut-elle se défaire ? *(instruit le 2026-09-09, **B tranché et livré le jour même** ; C livré le jour même aussi — le titre « encore ouvert » mentait depuis, corrigé le 2026-10-05)*

> **Arbitrage rendu le jour même (2026-09-09) : option B, livrée en séance** —
> type Core `ModTrash` (corbeille `Mods/_Trash_*`, 15 tests), « Remettre »
> en désactivé, purge nominative et « Vider » à l'écran Entretien, jamais de
> purge automatique. L'option C (rétention des archives Nexus) reste une
> suite possible, non planifiée.
>
> **Ce que l'option C coûterait, mesuré le 2026-09-09** — les chiffres
> manquaient au tableau ci-dessous, qui la jugeait « M-L » sans les avoir.
> Sur le parc de référence : **723 manifestes sur 1 102 (65 %) déclarent un
> `Nexus:<id>`** et sont donc éligibles ; ils pèsent **3,1 Go décompressés**
> sur les 13 Go du parc — les 379 restants, sans clé Nexus, en pèsent dix à
> eux seuls (gros packs de contenu). Une archive conservée par mod éligible
> ferait donc de l'ordre de **1,7 Go**.
> ⚠️ **Mais ce coût ne s'applique pas rétroactivement** : l'option ne peut
> garder que les archives des mods **installés depuis l'app**, à partir du
> jour où elle existe. L'empreinte part de zéro et croît à l'usage — ce qui
> change la nature de la décision : la question n'est pas « accepte-t-on
> 1,7 Go », mais « veut-on une rétention à régler, et sur quel critère ».
> Le geste existe déjà pour les sauvegardes (rétention par âge/taille de
> `ModInstallBackupManager`) et son écran aussi (Entretien, X25) : c'est
> autant de neuf en moins que ne le disait « nouveau magasin, nouvelle
> rétention, nouvelle UI ».

> Les faits ci-dessous sont relevés dans le code au jour dit, pas supposés.
> La question : supprimer un mod est définitif (`removeItem` direct, confirmé
> aux trois points d'entrée — `ModListView:558`, `ModListView:2093`,
> `ModDetailView:155`), là où le réparateur met en quarantaine et les
> sauvegardes se restaurent. L'uninstall Vortex, lui, reste réversible
> (archive conservée en staging, purge = geste séparé).

**Ce que la suppression laisse déjà derrière elle** (`deleteMod`,
`StarHubTHViewModel.swift:10796` + `forgetStores`) :

- les **sauvegardes d'installation** (`ModInstallBackupManager`) et de
  config (`ModConfigBackupManager`) **survivent** au mod supprimé — la
  restauration d'une sauvegarde d'installation recrée le mod **en
  désactivé** (`Mods/.X`) depuis le navigateur de sauvegardes. *Un chemin
  de retour existe donc déjà* — mais il n'est pas garanti : la rétention
  hybride (`cleanupOldBackups`, purge par âge/taille) peut emporter la
  dernière sauvegarde d'un mod qui n'est plus là pour la re-provoquer ;
- huit magasins + l'historique d'erreurs + la baseline de traduction +
  favoris + liste « à écarter » sont purgés nommément — les ramener du
  retour ne restitue pas favori ni verdicts : un mod restauré est un mod
  **neuf** pour l'app ;
- l'**archive Nexus** ne survit jamais : posée dans
  `tmp/StarHubFR-download-<UUID>/`, elle est effacée **à la fermeture de
  la feuille d'installation** — installée, annulée ou échouée
  (`MainView:304-312`). Réinstaller un mod supprimé = retélécharger.

> ✅ **Option C ouverte le 2026-09-09, à la demande de l'auteur**, avec un
> interrupteur pour la couper — voir `X103-C` ci-dessous.

**Trois issues** :

| Option | Geste | Coût | Ce qu'elle vaut / ce qu'elle risque |
|---|---|---|---|
| **A — permanence assumée** | rien, documenter (« la sauvegarde d'installation est votre corbeille, dans la limite de la rétention ») | ~0 | Zéro code, zéro surface. Risque : la rétention peut déjà avoir mangé le retour — promettre « réversible » serait mentir |
| **B — corbeille dédiée** | `deleteMod` déplace vers `Mods/_Trash_<horodatage>/` (le préfixe que le scanner skip déjà) ; purge = bouton Entretien ou rétention bornée ; restaurer = remettre en `Mods/.X` | **M** | Le retour devient garanti et à un geste. Le pattern `_Trash_` existe (`ModFolderRepairer.trashPrefix`, fail-safe X-épreuve). Attention : la corbeille grossit dans le dossier du jeu — la faire compter dans la mesure du poids et la purge automatique doit être explicite, jamais une heuristique silencieuse (leçon X25) |
| **C — rétention des archives Nexus** | garder l'archive dans un dossier d'application (pas tmp), rétention par âge/taille, « réinstaller depuis l'archive » sur un mod absent | **M-L** | L'équivalent Vortex exact : réinstallation instantanée, hors-ligne, même version. Nouveau magasin, nouvelle rétention, nouvelle UI — et ne sert qu'aux mods installés via Nexus |

**Recommandation de l'agent** : **B minimal**, le plus proche du geste déjà
posé par le réparateur — il rend le retour garanti sans créer de magasin
nouveau. **C** n'a de sens que si l'auteur veut la réinstallation instantanée ;
le faire seul (sans B) laisserait la suppression aussi définitive
qu'aujourd'hui pour un mod installé à la main. **A** reste défendable si la
page des sauvegardes gagne d'abord une porte « restaurer sur un mod
supprimé » — le retour existe, il n'est juste pas *trouvable*.

**X103-C — ce que le lot fait, et pourquoi il ne fait pas double emploi avec
la corbeille** *(ouvert le 2026-09-09)*

La corbeille (X103-B) garde le **dossier installé** : la remise rend exactement
les octets qui étaient sur le disque, `config.json` et `fr.json` compris.
L'archive garde le **zip d'origine**, tel que Nexus l'a servi. Ce ne sont pas
les mêmes besoins, et §8.1 nomme lui-même celui que B ne couvre pas :
« l'archive Nexus ne survit jamais […] Réinstaller un mod supprimé =
retélécharger ». L'archive sert quand la corbeille a été vidée, quand il n'y a
pas de réseau, ou quand on veut **la même version, propre**, plutôt que la
sienne avec ses réglages.

**Décisions prises à l'ouverture**, pour qu'elles soient discutables :

1. **La copie se fait au succès de l'installation, pas à la fermeture de la
   feuille.** Les deux sites d'effacement (`MainView:onDismiss` et le `defer`
   de `depositTranslation`) se déclenchent **aussi** à l'annulation et à
   l'échec : y brancher l'archivage stockerait des archives d'installations qui
   n'ont jamais eu lieu. Le point retenu est le bloc de succès de
   `ModInstallView.installSelected` — `discardDownloaded` reste inchangé.
2. **La clé est `UniqueID` + version, jamais l'identifiant Nexus.** 58 id sont
   partagés sur le parc, et l'id 8828 en couvre trois : indexer dessus a déjà
   effacé les mises à jour de trois mods.
3. **La rétention réutilise celle des sauvegardes d'installation**
   (`cleanupOldBackups`, hybride : tout ce qui a moins de 30 jours, plus le
   plus récent par mois au-delà). Inventer une seconde politique en ferait deux
   à tenir d'accord.
4. **Le réglage est INACTIF par défaut** — tranché par l'auteur le
   2026-09-09, après une première rédaction qui le mettait actif. La raison
   tient en une phrase : une fonction qui écrit sur le disque sans qu'on l'ait
   demandée fait croître l'empreinte en silence, ce que X25 existe précisément
   pour éviter. Conséquence à assumer dans la livraison : **la fonction ne
   montre rien tant qu'elle n'est pas allumée**, et une archive ne peut pas
   être récupérée rétroactivement — l'écran Entretien doit donc dire ce qu'elle
   *ferait*, pas rester vide sans explication.
5. **La réinstallation depuis l'archive fait partie du lot, elle n'est pas
   différée.** Sans elle, on garde des fichiers qu'on ne peut pas réutiliser :
   de l'occupation disque pure. Elle vit à l'écran Entretien, à côté de la
   liste des archives — c'est le seul endroit où un mod **absent** peut se
   voir, puisqu'il n'est plus dans aucune liste de mods.

⚠️ **Piège connu à rejouer** : toute extraction vers un dossier de mod doit
ouvrir les droits (le parc est en `0555` partout) — la réinstallation
emprunte ce chemin. *(Sans objet à l'arrivée : la réinstallation ne
décompresse rien elle-même, elle rouvre la feuille d'installation ordinaire,
qui porte déjà ce traitement.)*

✅ **Livré le 2026-09-09, en trois tâches.** `NexusArchiveStore` (Core, 12
tests, tous sur dossier temporaire), le réglage `keepNexusArchives` dans la
section Nexus des Réglages, l'archivage branché au succès de l'installation,
et la section « Archives Nexus » de l'écran Entretien — voir, réinstaller,
supprimer une archive ou vider le magasin.
**Le défaut le plus coûteux, évité de justesse** : la réinstallation passe par
une **copie** de l'archive. La feuille d'installation efface le fichier qu'on
lui confie à sa fermeture (`MainView:onDismiss` → `discardDownloaded`), et ce
ménage n'épargne que les dossiers au préfixe du téléchargeur — lui passer le
fichier du magasin l'aurait détruit. Réinstaller un mod aurait supprimé le
moyen de le réinstaller une seconde fois.
**Le cliquet des conventions a servi deux fois**, et ce n'était pas du bruit :
`try_optional` +8 a fait voir que `saveIndex` avalait son échec — une archive
copiée dont l'index n'est pas écrit est un fichier invisible qui pèse,
exactement l'occupation muette que le lot veut éviter ; et
`published_without_private_set` +1 sur `nexusArchives`. Les deux **corrigés**,
pas relevés.
> **À vérifier à l'écran (X103-C)** — 1. Réglages → Nexus : l'interrupteur est
> **éteint**, et l'écran Entretien n'affiche alors la section Archives que si
> elle contient déjà quelque chose. 2. L'allumer : Entretien affiche la
> section avec sa phrase « aucune archive pour l'instant ». 3. Installer un
> mod depuis Nexus : son archive apparaît, avec sa version et son poids.
> 4. Supprimer ce mod, puis « Réinstaller » depuis Entretien : la feuille
> d'installation habituelle s'ouvre, et **l'archive est toujours là après**
> — c'est le point où le défaut évité se verrait. 5. Installer un **pack**
> (plusieurs mods dans une archive) : rien n'est conservé, c'est l'abstention
> voulue. 6. Éteindre l'interrupteur : les archives déjà là restent
> listées et supprimables.

---

### 8.2 Cadrage C4-T8 — le journal SMAPI peut-il montrer la normalisation ? *(instruit le 2026-09-09, **tranché A le jour même**)*

> ✅ **Décision de l'auteur, 2026-09-09 : option A — clore sans code.** C4-T8 est
> cochée en constat réfuté. Les options B et C ne sont pas retenues ; la section
> reste ici pour porter la mesure, et le signal de réouverture est nommé dans la
> case (un **second** mod publiant un triplet *voulu / effectif / pourquoi*).

> **Verdict de la mesure : non, pas sur ce parc.** La tâche pariait qu'un mod
> journalise sa configuration *normalisée*, et qu'il suffirait de la comparer au
> `config.json` pour dire « le mod a ramené 8192 à 4096 » sans coder de borne.
> Les trois maillons du pari ont été vérifiés dans le journal réel de l'auteur, un
> par un. Les trois cèdent — le détail chiffré est dans la case **C4-T8** ci-dessus.

| Maillon du pari | Ce que la mesure donne |
|---|---|
| « Assez de mods journalisent leur config » | **2 sur ~966**, un seul hors `TRACE`. Un journal non verbeux — celui de la plupart des utilisateurs — n'en porte **qu'un** |
| « On rapproche la ligne du `config.json` » | **SLO, l'exemple qui a motivé la tâche : 3 clés communes sur 46.** Il renomme tout dans son journal. Le rapprochement demanderait une table par mod — qui périme comme les bornes qu'on refusait de coder. UIS2, lui, se rapproche à **85/85** |
| « L'écart révèle la normalisation » | **0 écart sur les 85 clés d'UIS2**, et les 5 clés SLO rapprochables à la main sont identiques au fichier. Le journal **reproduit** la config lue ; il ne montre pas de correction |

**Trois issues** :

| Option | Geste | Coût | Ce qu'elle vaut / ce qu'elle risque |
|---|---|---|---|
| **A — clore sans code** | décocher C4-T8 comme constat réfuté, garder la mesure ici | ~0 | Honnête, et daté : si le parc change (un second mod adopte l'idiome), la case se rouvre sur des chiffres. Risque : aucun — la fonctionnalité n'aurait rien affiché sur les deux seuls mods éligibles |
| **B — lire les triplets de SLO** | afficher tel quel `configured=X, effective=Y, reason=Z` sur les 3 options SLO qui le publient, sans rapprochement de clé | **S** | C'est la **vraie** normalisation, et elle se lit sans deviner. Mais **un seul porteur sur le parc** : une fonctionnalité écrite pour un mod, avec le risque que sa prochaine version change le format |
| **C — table de correspondance par mod** | écrire à la main `prefetchLimit ↔ PrefetchMaximumMegabytes`… | **M**, récurrent | Rendrait SLO rapprochable — mais c'est exactement la dette que la tâche disait éviter, et pour montrer **zéro écart** aujourd'hui |

**Recommandation de l'agent** : **A**. Le pari n'échoue pas sur la rareté seule
— il échoue sur le troisième maillon, celui qu'on ne peut pas contourner en
attendant plus de mods : là où le rapprochement fonctionne parfaitement (UIS2,
85/85), l'écart mesuré est nul. **B** est la seule piste qui apprend quelque
chose à l'écran, mais elle n'est pas cette tâche : elle ne compare rien, elle
répète ce qu'un mod unique déclare. À rouvrir si un second mod publie un triplet
*voulu / effectif / pourquoi* — c'est le signal à guetter, pas le nombre de mods
bavards.

---

### 8.3 Cadrage H-T5c — recomposer le portrait du fermier ? *(instruit le 2026-09-09, **abandonné le jour même**)*

> ⛔️ **Décision de l'auteur, 2026-09-09 : abandon.** H-T5c est fermé — ni
> option B ni option C : l'item ne migre pas vers un autre axe, il ne se fait
> pas. L'avatar garde son illustration fixe par sexe. La section reste ici pour
> porter la **réfutation du prérequis** : si la question revient, elle repart de
> ces mesures et non de la phrase fausse qu'elle a remplacée.

> **La question n'est pas « est-ce possible » — ça l'est — mais « est-ce que
> l'axe H a le droit de le faire ».** Le prérequis qui bloquait cet item est
> faux : les calques existent dans le `Content` du jeu installé, et le dépôt
> décompresse déjà le LZX. Les chiffres sont dans la case **H-T5c** ci-dessus.
> Ce qui l'arrête désormais, c'est le non-but §9 de la spec de refonte :
> « **aucune fonctionnalité nouvelle** ». Un lecteur de textures n'est pas du
> restylage.

**Ce que ça demanderait vraiment**, au-delà de ce qui existe :

| Brique | État | Ce qu'il faut écrire |
|---|---|---|
| Décompression LZX | ✅ existe (`Lzxd*`, 4 fichiers) | rien |
| Lecture XNB | ⚠️ partielle | le dépôt lit des **dictionnaires de chaînes**, pas des pixels : il manque le `Texture2DReader` (format de surface, dimensions, mips, RGBA) |
| Index des coiffures | ❌ | `<hair>` → région dans `hairstyles.xnb` / `hairstyles2.xnb`, avec le seuil de bascule entre les deux |
| Palette de peau | ❌ | `skinColors.xnb` (non compressé — le plus facile des trois) |
| Composition | ❌ | ordre des calques, teinte de `<hairstyleColor>`, cadrage tête |

**Trois issues** :

| Option | Geste | Coût | Ce qu'elle vaut / ce qu'elle risque |
|---|---|---|---|
| **A — laisser fermé dans l'axe H** | garder le repli actuel (illustration fixe par sexe), déplacer H-T5c hors de H | ~0 | Respecte §9 sans discussion. L'avatar reste faux pour qui a changé de coiffure — un défaut d'exactitude, pas d'esthétique |
| **B — exception §9 explicite** | ouvrir H-T5c comme lot, en assumant que l'axe H produit une capacité neuve | **L**, pas M | Le portrait devient juste. Mais c'est le plus gros morceau de code neuf de l'axe, et il ouvre une dépendance au format d'assets du jeu — qui change à chaque version majeure |
| **C — sortir de l'axe H** | en faire un item d'un axe « fonctionnalités » (D ou E), planifié pour lui-même | ~0 aujourd'hui | Honnête sur sa nature, et le fait juger sur sa valeur propre plutôt que dans un lot d'uniformisation où il détonne |

**Recommandation de l'agent** : **C**. La réfutation du prérequis vaut d'être
gardée — elle transforme un item « impossible » en item « faisable et
chiffré ». Mais le faire *sous l'axe H* obligerait à lire §9 comme une règle
qu'on contourne dès qu'un item est tentant ; et H-T9, le closage, aurait à
auditer la fidélité visuelle d'un écran qui aurait changé de nature pendant le
chantier. **A** revient au même si l'auteur ne veut pas de l'item du tout.

⚖️ **Contrainte à connaître avant de trancher, pas après** : lire le `Content/`
du jeu **installé sur la machine de l'utilisateur**, à l'exécution, ne
redistribue rien — c'est son propre exemplaire. En revanche l'app ne doit
**jamais embarquer** de sprites extraits dans son bundle ni dans le dépôt : ce
serait redistribuer des assets sous copyright ConcernedApe. Toute
implémentation lit à l'exécution, et échoue proprement si le dossier est
absent.

---


### 8.4 Cadrage A1-T7 — que préserver d'un mod qu'on met à jour ? *(instruit le 2026-09-14)*

> ✅ **Tranché A+C par l'auteur, A livré le 2026-09-15** (C était déjà en place).

#### Ce que la mise à jour fait aujourd'hui, exactement

`ModZipInstaller` (≈`:1257`) prend un instantané par `snapshotUserConfigs`, puis
`removeItemGrantingWriteAccess` **efface le dossier entier**, pose la copie neuve,
et `restoreUserConfigs` remet l'instantané. L'instantané est la liste blanche
`ModConfigFiles.preservable` — **18 noms**. Tout le reste disparaît.

✅ **Correction du 2026-09-14 — le filet existe.** Une première lecture de ce
cadrage annonçait qu'aucune sauvegarde ne rattrapait la perte : **c'était faux**,
et l'erreur venait de confondre deux magasins. Le `:1226` appelle
**`ModInstallBackupManager`**, pas `ModConfigBackupManager` : il fait un
`copyItem` du **dossier entier** (`ModInstallBackupManager.swift:235`), et son
commentaire est explicite — « The backup MUST succeed before the original is ever
touched ». Seul `.modNotFound` est toléré (le dossier avait déjà disparu : rien à
sauver). Rétention : **toutes** les sauvegardes ≤ 30 jours, puis la plus récente
par mois civil.

**Le défaut réel, donc** : les données ne sont pas détruites, elles ne sont
**jamais remises** dans le mod mis à jour — et **rien ne le signale**. Le joueur
relance une partie avec un mod amnésique, sans qu'aucun écran ne lui dise que ses
fichiers dorment dans une sauvegarde d'installation. C'est une perte *silencieuse*
et *réversible à la main*, pas une perte définitive.

#### ⚠️ Correction : le chiffre de 2 552 est faux

Le §3 quater de l'archive annonce « 2 552 fichiers sur 256 mods » détruits, comptés
par « mtime postérieure à celle du `manifest.json` ». **Le critère ne tient pas.**
Vérifié sur `.[CP] DSHi Food Retexture` : son manifeste date du 2025-06-15 et ses
assets s'étalent du 2025-01 au 2025-10 — ce sont les **dates de travail de
l'auteur**, empaquetées telles quelles par le zip. Les trois premiers « détruits »
du classement sont `content.json` (111) et les dossiers `assets/` (1 159) et
`Portraits/` (96) : du contenu **livré**. C'est la quatrième fois que le parc se
laisse mal mesurer par un critère de surface.

**Une vérité terrain, solide, celle-là** : un fichier dont le **nom porte l'identifiant
d'une sauvegarde réelle** (`Zofia_443716371`, `TestOK_444827372`…) n'a pu être
écrit que sur cette machine, par le mod. Il y en a **100, sur 52 mods** —
`FarmTypeManager`, les 40 packs `[FTM] *`, `BetterCrafting/savedata/seenrecipes/`,
`AnimalHusbandryMod/data/farmers/`, `.DeluxeGrabberFix/configs/`. C'est un
**plancher** (il rate `mod_history.json`, `companion.json`, tout ce qui ne se nomme
pas d'après une partie), mais chacun est certain, et chacun est de la progression
de jeu.

#### La règle proposée : *absent de l'archive neuve ⇒ donnée locale*

À l'instant du `snapshotUserConfigs`, l'installateur tient `sourcePath` — l'archive
neuve déjà extraite. Comparer les deux arbres est gratuit.

**Pourquoi cette règle ne rejoue pas le défaut d'`isAuthorLanguageFile`** : ce
défaut-là préservait un fichier **que la version neuve livrait aussi**, et figeait
donc l'anglais de l'auteur. Ici l'asymétrie l'interdit par construction — si le
fichier est dans l'archive neuve, il n'est jamais préservé. C'est la justification
de la règle, plus solide qu'un comptage.

**Ce qu'elle ne sait pas faire** : distinguer une donnée d'utilisateur d'un asset
que l'auteur a retiré en v2. Six paires réelles installé↔archive (GMCM, MCM,
Profiler, Radiance, SLO, UltraSmooth) n'ont montré **aucun** retrait d'auteur — mais
ces six mods n'écrivent que `config.json` et `i18n/fr.json`, donc l'échantillon ne
teste pas le cas intéressant. Le risque n'est pas mesuré, il est **borné** :

⚠️ **Le dossier `data/` est le point dur, et il est prouvé.** `FarmTypeManager/data/`
contient `default.json` (livré) **à côté** de `essai_448486987_SaveData.save` et
`test_443014860.json` (écrits). Aucune règle de nom, d'extension ou de dossier ne
les sépare — seule l'archive le fait.

#### Le garde-fou, qui est aussi l'exigence de l'item : **le dire**

Un fichier préservé à tort et **visible** se rattrape ; une suppression silencieuse
est précisément ce qu'A1-T7 reproche. Le canal existe déjà :
`InstalledModPath.keyDelta` remonte au ViewModel (`:6681`) puis à
`InstallReportSummary` (`Models/InstallReport.swift`, Core). Un compte
« N fichiers conservés » y roule sur les mêmes rails, sans nouvelle plomberie.
Et la restauration écrit dans **notre copie fraîche**, pas dans un dossier de mod
à 0555 : `restoreUserConfigs` n'a pas besoin d'ouvrir les droits (il fonctionne
déjà ainsi pour `config.json`).

> **X136 (2026-10-14)** — le tri A1-T11 gardait **tout** `config.json` (règle 1). Un fichier identique à celui d'une version de l'auteur ne porte pourtant aucun réglage : il prend désormais celui de l'archive neuve (règle 1b, voir l'archive).

#### Les trois options

| | Ce qu'on fait | Coût | Ce qu'on gagne / risque |
| --- | --- | ---: | --- |
| **A — la règle complète** | préserver tout fichier absent de l'archive neuve, et l'annoncer au bilan | **M** | Les 100 fichiers certains survivent, et tout ce que le plancher ne voit pas. Risque : un asset retiré par l'auteur survit — visible au bilan, donc rattrapable |
| **B — élargir la liste blanche** | ajouter `*_SaveData.save`, `mod_history.json`, `companion.*`… | S | Couvre le cas mesuré, **rien d'autre** ; c'est la liste blanche qui a déjà échoué, allongée d'un cran. Chaque nouveau mod écrivant ses données repart à zéro |
| **C — sauvegarder avant, tout le dossier** | ~~copier le dossier entier avant l'écrasement~~ | — | ✅ **Déjà livré** : `ModInstallBackupManager` le fait, en bloquant l'installation s'il échoue. Rien à construire |

**Arbitrage de l'auteur (2026-09-14) : A et C.** C se trouve **déjà en place** — la
vérification ci-dessus l'établit, donc seul **A** reste à écrire. B est écarté :
c'est le mécanisme en cause qu'on prolongerait.

**Ce que A doit faire, et que C ne fait pas** : C garde les octets hors de portée
du joueur ; A les remet là où le mod les cherche, et l'annonce. Les deux sont
complémentaires, et C étant acquis, une erreur de A reste réversible — ce qui
autorise A à préserver large plutôt que juste.

### 8.5 Ordre proposé le 2026-12-27 — revue « carte blanche » *(à valider par l'auteur)*

Proposition de l'agent, pas une décision : elle ne remplace pas le 8.0 tant
que l'auteur ne l'a pas tranchée. Si trois seulement : **1, 3, 4**.

1. **F10** — un juge qui tourne (CI macOS, suite de tests rapide).
2. **F1** — découper le ViewModel (8 090 lignes le 2026-12-27) : chaque
   fonction neuve paie ce poids.
3. **E2-T3** + **Sparkle** — signature, notarisation, mises à jour
   automatiques : l'app installable par n'importe qui.
4. **C7-T5**, **C7-T6** — traductions tenues à jour après une mise à jour
   du mod (clés ajoutées comptées, seules les manquantes complétées) :
   l'axe que personne d'autre n'a s'use en silence à chaque mise à jour.
   Puis **C8** (tous les fichiers de traduction), en commençant par sa
   mesure sur le parc.
5. **A7-T1** — mise à jour à l'essai, retour en un clic.
6. **A7-T2** — l'écart avec la dernière partie saine, avant la bissection.
7. **E1-T1**, **B5-T4** — profils partageables sans clés privées.
8. **B8-T1** — vérification avant une partie à plusieurs.
9. **B6, réordonné** — d'abord ce qui sert aux joueurs : qualité des objets
   (partie E), relations (**B6-T7**), sac illustré (**B6-T6**) ; la carte de
   la ferme (**B6-T9**, XL) et l'éditeur libre (**B6-T10**) en dernier.

Écartés ou reportés le même jour (thèmes, autres langues, backend avant
D3-T3) : §6.

## 9. Suivi

- Ce fichier est la référence ; le `CHANGELOG.md` reste le journal de ce qui est livré.
- Cocher une case **au moment du commit** qui livre la tâche, en citant l'identifiant
  (`feat(i18n): couverture de traduction par mod (C1-T1)`).
- Réviser la table de réconciliation (§3) à chaque release majeure : elle perd toute
  valeur dès qu'elle ment sur l'état réel du code.
- **Un plan ou une spec de `docs/superpowers/` ne vaut pas suivi.** Ce dossier est
  gitignoré : il n'existe que sur le poste qui l'a écrit. Toute décision qu'il porte et
  qui engage la suite doit être recopiée **ici, avec ses faits** — un renvoi seul
  disparaît au premier clone. Contrôle du 2026-08-28 : sur 29 plans et 27 specs,
  4 fichiers étaient cités depuis ce document, et le plan de migration d'identité
  (41 étapes, deux phases) n'y figurait nulle part → repris en **F5**.
- **Les cases des plans de `docs/superpowers/` ne sont jamais cochées.** Aucune, sur
  aucun plan — y compris celui de la découverte, sortie en v1.25.0. Leur état `- [ ]`
  ne dit rien de ce qui est fait ; seuls ce fichier et le code font foi.
- ~~**`UX_UI_Specifications.md` est périmé et orphelin.**~~ *(traité le 2026-08-28,
  H-T1)* Il s'épinglait au commit `a3937f6` (v1.6.0), soit 19 releases de retard, et
  aucun document du dépôt ne le citait. Ses 1318 lignes sont remplacées par un bandeau
  de renvoi vers la ROADMAP, le code, les tests et `docs/archive/design/` ; le contenu reste dans
  l'historique.

---

## 10. Veille concurrentielle — `SalehBusbait/RimManager` (2026-08-31)

Gestionnaire de mods **RimWorld** (.NET 10 + Avalonia 12, MIT, `1.0.0-beta.3`, 1 488 tests,
usage quotidien sur 565 mods). Domaine différent (RimWorld, Mono, XML) mais architecture
soignée et features originales exportables.

**Fait foi** : [`CLAUDE.md`](https://github.com/SalehBusbait/RimManager/blob/main/CLAUDE.md)
du dépôt, `docs/{sorting,conflicts,modlists-and-history,updates-and-workshop,sharing,rwlist-v1}.md`.
**Limite** : 0 ⭐, 0 fork, pré-release — observer, ne pas importer aveuglément.

### 10.1 Architecture de référence (à observer, pas à copier)

Séparation `Core` (pur, zéro I/O) → `Storage` (seul I/O disque) → `Integrations` (réseau
+ process) → `App` (UI). Règle absolue : *« Anything testable lives below the shell, not
in it. »* C'est la **cible** de notre **F1** mais le mapping avec notre monolithe
`StarHubTHViewModel` (8 389 lignes au 2026-08-28, dernier mesuré — voir **F1** pour la
tendance) demandera plusieurs itérations.

### 10.2 Traps documentés (anti-pattern book gratuit)

Le `CLAUDE.md` liste 9 pièges Avalonia trouvés en production. Le plus transposable tel
quel : *« A number on screen is a claim and has to be measured against a real install. »*
— c'est la même règle que **F2** (audit perf) énonce chez nous en creux. Leçon : un
audit outillé sans mesure sur la modlist de l'auteur ne vaut rien.

### 10.3 Six actions à pousser en roadmap

> R1 (clos sans objet le 2026-10-08), R2, R3, R5 (2026-10-09) et R6 sont à l'archive ; R4 reste ci-dessous, déjà livré sous **B3-T5**.

Périmètre : ce qui est **conceptuellement réutilisable** et **techniquement faisable**
sur macOS / SwiftUI. Les features trop spécifiques à RimWorld (Cecil analyzer,
`ModsConfig.xml` byte-exact, Steamworks bindings) sont écartées.

- [x] **R4** ✅ *(sans objet — c'est **B3-T5**, livré ; constaté le 2026-09-04)* —
      **Profils = modlist + configs isolées.** La veille RimManager a redemandé ce que
      l'axe B avait déjà livré : `profileManagedConfigMods` existe en production
      (`UDKey.swift:52`, `StarHubTHViewModel.swift:316`), la capture se fait au profil
      sortant et la restauration au profil entrant. Voir **B3-T5** dans l'archive.

### 10.4 Ce qu'on **n'importe PAS**

- **Conflict detection binaire (Cecil)** : trop spécifique à .NET. SMAPI détecte déjà
  ses propres conflits Harmony au runtime, et `SmapiLogParser` les parse. Notre
  valeur ajoutée reste dans le diagnostic, pas dans l'analyse statique.
- **Drift detection ModsConfig.xml** : on n'écrit pas dans un fichier que l'utilisateur
  peut modifier. Notre `installedModRegistry` (UserDefaults) est sous notre seul
  contrôle.
- **Rule editor 3-sources (auteur / communauté / utilisateur)** : pas de DB
  communautaire équivalente pour Stardew, et la granularité des deps est plus faible
  que sur RimWorld.
- **Workshop = externalisation totale** : RimManager délègue à Steam ; nous téléchargeons
  depuis Nexus, c'est correct (Stardew n'a pas de Steam Workshop). Mais le **principe**
  est confirmé : l'autorité, c'est **notre scan du disque**, pas Nexus — ce qu'on fait
  déjà.

---

## 11. Index des items livrés

Un item terminé n'occupe plus la roadmap : son récit, ses mesures et ce qu'il a
écarté au passage vivent dans [`roadmap-archive.md`](roadmap-archive.md). Cette
table dit seulement **quoi chercher et où** — les identifiants sont ceux que
citent le code et les messages de commit, et un `grep` dessus dans l'archive
rend le texte complet.

⚠️ **Deux exceptions à cette table.** Un item coché reste sur place quand le
sortir perdrait son sens : les sous-items d'un parent ouvert (`F1-T1` — au §7, sous son parent ;
`F6-T2` est parti avec **F6**, clos le 2026-10-08, `F2-T1` et `F2-T2` avec **F2**, clos le 2026-10-16) et `R4` au §10.3, qui n'existe que
pour dire à la prochaine lecture de la veille que cette action-là est déjà
livrée sous le nom `B3-T5`. Et un identifiant qui ne se trouve ni ici
ni dans l'archive n'a jamais existé sous cette forme — vérifier la casse et le
suffixe (`H-T5b`, pas `H-T5B`).

**4. Correctifs identifiés — à traiter en premier**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **X1** | 2026-07-30 | Le copier/coller fonctionne dans le champ NexusID comme ailleurs dans l'app (vérifié par l'utilisateur, 2026-07-30).… |
| **X2** | — | Le rendu des descriptions casse sur du BBCode réel |
| **X4** | — | Toute archive créée sous Windows est refusée à l'installation |
| **X5** | — | RAR non pris en charge dans le flux de mise à jour |
| **X6** | — | Tout le parcours d'installation parle de « zip » alors qu'il accepte aussi le RAR |
| **X7** | — | La mise à jour d'un mod échoue si ses dossiers sont en lecture seule |
| **X8** | 2026-08-31 | Le MAIN pris pour référence sur files.json peut être obsolète |
| **X9** | 2026-08-31 | Le check compare le manifeste installé au libellé Nexus posé par l'auteur — deux vocabulaires différents |
| **X3** | 2026-07-30 | Bouton « Activer » de la page dépendances sans effet |
| **X10** | 2026-09-03 | L'accord en genre était traité comme une marque intouchable |
| **X11** | 2026-09-03 | Une version affirmée illisible vidait un lot de 150 mods |
| **X12** | 2026-09-03 | « Je l'ai déjà » était un aller sans retour, et invisible |
| **X13** | 2026-09-03 | Rien ne disait qu'un dossier était disputé par deux mods |
| **X14** | 2026-09-03 | Deux sauvegardes différentes rendaient la même empreinte, et l'une était supprimée |
| **X15** | 2026-09-03 | Un champ composé de balises auto-fermées se lisait comme un scalaire — et l'écriture détruisait sa structure |
| **X16** | 2026-09-03 | Un 403 de lien expiré accusait la clé API |
| **X17** | 2026-09-03 | Déposer un contenu reconnu dans un hôte en 0555 échouait sans recours |
| **X18** | 2026-09-03 | Le framework qu'exige un content pack manquait à ses dépendances, à l'installation |
| **X19** | 2026-09-03 | Une dépendance installée dans un pack était annoncée manquante |
| **X20** | 2026-09-03 | L'ancrage d'après-installation visait un dossier qui n'existe pas, pour un composant de pack |
| **X21** | 2026-09-03 | L'app rendait la sauvegarde sans la marque d'octets que le jeu y met |
| **X22** | 2026-09-03 | La restauration d'un composant de pack fabriquait un pack jumeau |
| **X23** | 2026-09-03 | Supprimer une sauvegarde de composant laissait son dossier horodaté vide |
| **X24** | 2026-09-03 | Le ménage automatique ne réparait pas les droits avant de supprimer |
| **X26** | 2026-09-04 | Le balayage des résidus posait deux questions au disque par entrée avant de regarder le nom |
| **X27** | 2026-09-04 | La garde du premier niveau du réparateur n'énumérait que les résidus fichiers |
| **X30** | 2026-09-04 | Une réponse refusée par l'installateur SMAPI figeait l'app en avalant la mémoire |
| **X33** | 2026-09-04 | Le filet de la récupération de fichiers bloquait la récupération d'un mod en pause |
| **X34** | 2026-09-04 | La restauration d'une config écrivait au nom logique, la sauvegarde lisait le nom physique |
| **X35** | 2026-09-04 | Le filet d'avant restauration ne couvrait pas ce qu'il écrasait |
| **X36** | 2026-09-04 | Un fichier impossible à écrire abandonnait toute la restauration de configs |
| **X37** | 2026-09-04 | Une restauration de configs annonçait « restaurée » même quand elle avait tout sauté |
| **X42** | 2026-09-04 | Trois lectures divergentes du champ Version d'un manifeste |
| **X44** | 2026-09-04 | Quel mod on trouve quand deux dossiers déclarent le même UniqueID dépendait de l'ordre du dossier Mods/ |
| **X46** | 2026-09-04 | Une vérification amputée était enregistrée comme un passage réussi du parc entier |
| **X48** | 2026-09-04 | Une branche du lancement pouvait laisser l'app sans aucune fenêtre |
| **X50** | 2026-09-04 | Tranche des fichiers racine de StarHubTH/ terminée |
| **X51** | 2026-09-04 | « Tout activer » supprimait définitivement le mod qui portait le même nom de dossier |
| **X52** | 2026-09-04 | La vérification des mises à jour se déclarait terminée pendant la reprise Nexus |
| **X53** | 2026-09-04 | Le hub thaï cherchait sous le nom logique |
| **X56** | 2026-09-04 | Le filet de compatibilité était muet sur les mods dont il ne connaît que la mise à jour non officielle |
| **X57** | 2026-09-04 | La bascule en masse agissait sur le parc entier, depuis une liste filtrée |
| **X55** | 2026-09-04 | Le ménage à la suppression d'un mod était partiel — quatre magasins survivaient au dossier |
| **X25** | 2026-09-04 | 340 dossiers de sauvegarde orphelins et 35 clés de préférences mortes — l'écran « Entretien » les nomme avant de les retirer, jamais automatiquement |
| **X59** | 2026-09-04 | Constat faux, clos sans correctif : l'alerte de fin d'application nomme déjà les mods restés du mauvais côté |
| **R6** | 2026-09-04 | Le plan d'application d'un profil extrait dans Core et prouvé idempotent sur 200 parcs engendrés |
| **X54** | 2026-09-04 | Le journal annonçait « profil créé » sur un ajout de mod et sur un import de favoris |
| **X31** | 2026-09-04 | La version de SMAPI affichée restait celle que l'app avait installée, même après une mise à jour faite ailleurs |
| **X49** | 2026-09-04 | Deux recherches Nexus rapprochées pouvaient revenir dans le désordre, et une réponse tardive ressuscitait une liste fermée |
| **X61** | 2026-09-04 | Le résidu écarté par la bascule en masse restait chargé par SMAPI, faute du point de tête que l'autre chemin posait |
| **X62** | 2026-09-04 | « Je l'ai déjà » ne tenait pas quand la version affirmée était une étiquette Nexus libre — 15 mods sur 38 revenaient à chaque vérification |
| **X76** | 2026-09-05 | Un index de sauvegardes absent ou corrompu rendait orphelines toutes les sessions réelles — 203 corbeillées d'un clic |
| **X47** | 2026-09-05 | Un lot smapi.io en échec sacrifiait les suivants — 795 mods livrés au quota Nexus pour un 503 qui ne les visait pas ; continuer, puis une seconde chance avec retrait |
| **X72** | 2026-09-05 | Le renommage offert à un composant de pack en collision était mort par construction — l'offre ne se fait plus (tranché par l'auteur) |
| **X75** | 2026-09-05 | L'inventaire étiquetait « traduction » le `i18n/fr.json` d'auteur d'un mod dès qu'un *autre* mod avait sa traduction au même chemin — 59 fichiers, protections fantômes en attente |
| **X74** | 2026-09-05 | Les préférences posées sur un en-tête de pack étaient jugées mortes — l'écran Entretien ne comptait que les composants |
| **X73** | 2026-09-05 | « Nom (A→Z) » triait par scalaires Unicode quand les six autres tris comparaient comme macOS — 190 des 951 mods du parc changeaient de place, et les deux sens du tri n'étaient pas inverses |
| **X71** | 2026-09-05 | Un `Mods/` illisible rendait un lot vide que le balayage purgeait sans condition — 1 097 entrées de registre et 251 ancres, copie de secours comprise |
| **X70** | 2026-09-05 | Le ménage jugeait mortes **toutes** les préférences quand aucun mod n'était lu — 616 entrées du parc effaçables d'un clic |
| **X69** | 2026-09-05 | Le registre des traductions suivait un renommage mais survivait à une suppression — un orphelin réel sur le parc |
| **X68** | 2026-09-05 | Le fond servant à corriger le contraste était lu sans apparence : blanc même en thème sombre, la correction partait à l'envers |
| **X67** | 2026-09-05 | La recherche GraphQL et le téléchargement voyaient un `429` sans armer le délai d'attente partagé, et ignoraient `Retry-After` |
| **X66** | 2026-09-05 | Trois chemins réécrivaient un `config.json` sans périmer le rapport de raccourcis ; seul l'éditeur le faisait |
| **X65** | 2026-09-05 | Le filet de sécurité des 30 s révélait la fenêtre sans délivrer les liens `nxm://` en attente |
| **X64** | 2026-09-05 | Le budget de re-découpage épuisé rendait un lot vide en silence, et la passe smapi.io se déclarait quand même complète |
| **X63** | 2026-09-05 | Installer un mod neuf effaçait le mod en pause qui portait le même nom de dossier — ni sauvegarde ni message |
| **X58** | 2026-09-05 | Le champ `warnings` du dump était ignoré en bloc ; il est désormais tamisé par plateforme et rendu en ligne « à savoir » |
| **X28** | 2026-09-06 | Un dossier de résidu OS niché dans un mod était vidé fichier par fichier mais sa coquille restait pour toujours — il part désormais en bloc, comme au premier niveau |
| **X43** | 2026-09-06 | Le dialogue de conflit de `config.json` n'a jamais existé à l'écran — ses enums et son champ de sélection, vestiges d'une bascule de conception, sont retirés ; la préservation automatique reste le comportement livré |
| **X45** | 2026-09-06 | Le dépliage des packs restait réécrit à la main en dix sites après la consolidation de `flattenedMods` — `ModItem.components` couvre désormais la forme à un seul mod, et les dix sites l'appellent |
| **X29** | 2026-09-06 | La détection de doublons sur disque gardait une quatrième copie de la lecture de manifeste (regex aveugle aux chaînes) — elle lit par `ManifestJSON.decode` comme le scan ; parité mesurée : 1 101 manifestes, zéro divergence |
| **X32** | 2026-09-06 | L'installateur SMAPI se pilotait par quatre réponses à l'aveugle dont l'ordre était supposé stable — invoqué par ses drapeaux `--install/--uninstall --game-path`, une seule question reste et un dossier refusé rend son diagnostic |
| **X77** | 2026-09-06 | La présence de SMAPI se jugeait sur `StardewValley-original`, jamais posé par une installation propre — elle se juge désormais sur `smapi-internal/`, partagé avec les preuves de réussite de l'installateur |
| **X78** | 2026-09-07 | La file Nexus écrasait l'entrée Premium d'un `fileId` par une `nxm://` arrivée ensuite avec clé bornée — le payeur voyait son téléchargement refusé pour un partage de session |
| **X79** | 2026-09-07 | « Traduction espagnole de X » passait pour une traduction française dans les annonces Nexus — les variantes longues des autres langues annulent désormais le match |
| **X80** | 2026-09-07 | La clé `nxm://` n'était protégée que partiellement dans l'URL — le percent-encoding couvre `&`, `=`, `+`, `;` et `%` |
| **X81** | 2026-09-07 | Un double-clic sur « Installer SMAPI » faisait partager fichiers de travail et téléchargement entre deux passes — dossier temp nommé par UUID, créé à la demande, nettoyé par `defer` |
| **X82** | 2026-09-07 | Les trois `Process` de l'installateur SMAPI (`unzip`, `xattr`, installateur .NET) héritaient de la locale système — `en_US_POSIX` posé, le verdict de succès lit des chaînes anglaises |
| **X83** | 2026-09-07 | Le download GitHub de SMAPI n'avait aucun timeout — session dédiée et éphémère, 30 s par ressource, 60 s global |
| **X84** | 2026-09-07 | DeepL ignorait le `Retry-After` d'un 429 et jetait la traduction après un délai fixe — le délai du serveur est lu et appliqué, borné à 60 s |
| **X85** | 2026-09-07 | Le LLM local tronquait toute source de plus de ~700 caractères (`max_tokens` 1024, `finish_reason=length`) — plafond 4096, dérivé de la source (2 × `source.count`, plancher 64) |
| **X86** | 2026-09-07 | La requête smapi.io ne gardait pas `platform` : `"macOS"` rend un HTTP 200 et une liste vide en silence — une `precondition` au plus près de la sérialisation fait tomber le test rouge au geste fautif |
| **X87** | 2026-09-07 | smapi.io n'avait pas de mur de rate-limit entre les lots — un 429/503 arme une porte de 30 s, désarmée au premier lot réussi, et un `fetch` concurrent est sérialisé |
| **X88** | 2026-09-07 | Le download SMAPI ne distinguait pas 4xx et 5xx — « fichier indisponible » contre « réessayez dans quelques minutes » |
| **X89** | 2026-09-07 | Le renommage d'un mod avalait l'échec de persistance du suivi des traductions (`_ =` au site 12 de X60) — le registre relu gardait l'ancien hôte, la désinstallation ne retrouvait plus les fichiers ; les huit autres sites qui écrivent ce registre le disaient déjà |
| **X90** | 2026-09-07 | `ModConfigBackupManager.saveIndex` se taisait en échec — sauvegarde complète sur disque mais invisible dans la liste, et purgable comme orpheline ; aligné sur le `print` CRITICAL du manager jumeau (`dd6b4d1`) |
| **X91** | 2026-09-07 | Trois fichiers de `Models/` n'ont jamais été listés dans `Package.swift` (`ModCompatibilityStore`, `ModDetailCache`, `NexusFileDownload`) — compilés dans l'app, invisibles de `swift build` et des tests ; ajoutés, preuve par 2 359 tests verts. `ModListFilters`, extrait du VM pour être testable, reste bloqué : il dépend de `FrenchTranslationScope` défini dans une vue |
| **X92** | 2026-09-08 | `loadBlacklistedMods()` n'a jamais eu d'appelant — la marque « à écarter » s'écrivait mais repartait à vide à chaque ouverture ; chargée au démarrage dans le lot des magasins, symétrique des favoris (`799382c`) |
| **X93** | 2026-09-08 | La barre latérale était une pile plein-fixe sans défilement : en fenêtre basse, son bas (poids de `Mods/`, thème, langue) était écrêté — groupes déportés dans un `ScrollView`, pied épinglé (`ff7c154`) |
| **X94** | 2026-09-08 | Le snapshot des clés parsait les i18n en JSON strict : 125 des 241 fichiers EN/FR du parc (commentaires, virgules finales) refusés que le jeu charge — le composant disparaissait et le delta comptait faux dans les deux sens ; `I18nLenientParser.lenientObject` (une valeur numérique reste lisible), `config.json` reste strict (`400ade8`) |
| **X95** | 2026-09-08 | « Voir la fiche » posait les pendings puis `currentTab = "Mods"` depuis… l'onglet Mods : aucune affectation ne change, le `.onChange` ne tourne jamais — fiche fantôme au prochain changement d'onglet et `pendingDetailTab` imposant « État » à la fiche suivante ; ouverture directe quand on y est déjà (`5e0187e`) |
| **X96** | 2026-09-08 | Les paires de config s'affichaient au point plein vert (signal sûr) alors qu'elles ne viennent QUE de l'heuristique de nom — la config n'a pas de signal par valeur ; point creux (`3bf2a87`) |
| **X97** | 2026-09-08 | Le garde d'écriture (config.json changé sous nos pieds), un fichier illisible ou un échec d'écriture rendaient `[]` → « Rien à reporter », indistingable du lot vide ; `KeyRenameReportOutcome` distingue appliqué / rien / annulé (`3bf2a87`) |
| **X98** | 2026-09-08 | La fiche relisait le delta sur disque et rejouait tout le rapprochement des renommages à chaque republication du VM — O(retirées × ajoutées) Levenshtein sans pré-filtre sur le fil principal ; caches par uniqueId+révision et pré-filtre de longueur normalisée (`a89e204`) |
| **X99** | 2026-09-08 | Supprimer un pack ne purgeait pas les deltas de ses composants : l'en-tête de groupe a `uniqueId` `""`, `remove` visait un fichier « .json » inexistant — fiches ressuscitant l'ancien install après réinstallation (X55 rompu pour ce store) ; `removeAll` passe les enfants (`d6633bd`) |
| **X100** | 2026-09-08 | Un report de traduction dont la paire CHANGE de composant écrivait la forme brute de la nouvelle clé dans le fr.json de l'ANCIEN — orpheline chez l'ancien, cible non traduite, paire passée réconciliée en silence ; `RenameReport.routeByOldComponent` les écarte et l'écran les annonce (`d50d2e6`) |
| **X101** | 2026-09-08 | Les préfixes de composants du report venaient de `mod.children` — nil sur la fiche d'un enfant imbriqué (les descendants d'un groupe vivent à plat sous l'en-tête) : clés qualifiées affichées mais « Rien à reporter » à jamais ; dérivés de l'arbre scanné par préfixe de folderName (`d50d2e6`) |
| **X102** | 2026-09-08 | Le snapshot ne découvrait les composants qu'à UN niveau contre `maxModDepth` pour la traversée de référence (commentaire « même convention » faux) — 6 mods imbriqués sur le parc dont 3 avec i18n se taisaient dans le delta ; récursion, composant nommé par chemin relatif (`d50d2e6`) |
| **X103** | 2026-09-09 | *Question de conception, sortie de la grille de revue des écritures (F2)* — supprimer un mod est définitif (`removeItem` direct, confirmé aux trois points d'entrée) là où les sauvegardes vont à la corbeille et le réparateur quarantaine ; l'archive Nexus est effacée après install — l'uninstall Vortex, lui, reste réversible (archive conservée). À trancher : quarantaine des mods supprimés, rétention des archives ? — **cadré en §8.1 puis tranché B le jour même, livré** : corbeille `Mods/_Trash_*` (type Core `ModTrash`, 15 tests, marqueur qui distingue la corbeille de la quarantaine du réparateur — même préfixe), « Remettre » en désactivé, purge explicite à l'écran Entretien, zéro purge automatique ; l'option C (rétention des archives Nexus) reste une suite possible |
| **Bilan+Release** | 2026-09-09 | *Demande de l'auteur* — le popup post-mise-à-jour (écran de succès interne de la feuille d'installation) était petit, figé, pauvre ; et l'app ne savait pas qu'une nouvelle release d'elle-même sortait. **Livré le jour même** : fenêtre de bilan dédiée et redimensionnable (`InstallReportWindow`, scène `installReport`), résumé chiffré en tête (`InstallReportSummary`, Core — les renommages suggérés sortent du compte à traduire), « Voir la fiche » sans refermer (canal `reportDetailFocus`, décidé par MainView qui seule lit `currentTab`), dépôt multiple chaîné depuis le bilan (file migrée en VM, `InstallDropQueue` en Core) ; et le check de release GitHub (`AppReleasePolicy` en Core, réutilise `NexusUpdateChecker.compare` et `UpdateCheckPolicy`), alerte en sheet au lancement accrochée à `onReveal` (leçon X65), priorité aux feuilles fonctionnelles, état + vérification manuelle en À propos, clés `starhubFR.` namespacées. L'accusé de récupération de fichiers reste dans la feuille — un message, pas un bilan. Spec + plan : `docs/superpowers/` (gitignorés) |
| **X104** | 2026-09-09 | Déposer une traduction Nexus laissait son dossier `StarHubFR-download-<UUID>` vide en tmp — le `defer` n'effaçait que le fichier, quand le flux des mods passe par `discardDownloaded` (fichier + dossier) à la fermeture de la feuille ; **corrigé en séance** : `discardDownloaded` au `defer` — l'archive y vient toujours du téléchargeur, le geste est sûr sans condition (`MainView:onDismiss` déjà au pattern) |
| **X156** | 2026-11-05 | Le Dock n'acceptait un `.rar` que si une app tierce déclarait le type, inconnu de macOS. `Info.plist` l'importe (`UTImportedTypeDeclarations`) |
| **X157** | 2026-11-27 | Repasser le sac effaçait 101 éléments `_…` de la partie (`.documentTidyXML`) ; lecture et écriture en `.nodePreserveAll` |
| **X158** | 2026-11-27 | Une partie éditée gardait son ancien nom à l'écran de chargement : `updateSave` recopie le fermier dans `SaveGameInfo` |
| **X155** | 2026-11-05 | ⌘O restait sans effet depuis une fiche ou l'éditeur de config, puis la feuille s'ouvrait à leur fermeture. Feuille et demande passent de la liste à `MainView` |
| **X154** | 2026-11-05 | La mesure « après » présélectionnait le premier fermier de la liste et pouvait comparer deux fermes sans alerte. Elle propose la partie chargée dans la session de la mesure « avant » |
| **X153** | 2026-11-05 | L'aide GMCM des mini-stats annonçait le coin haut droit et un effet au prochain lancement : elles s'affichent en haut à gauche, dès l'enregistrement |
| **X152** | 2026-11-05 | Sauvegarde du plan introuvable : `AutoLoad.Try` repartait à chaque tick, 60 lignes `Warn` par seconde. Une tentative par plan et par lancement (`GuidedAutoLoad`) |
| **X151** | 2026-11-05 | Retour au titre pendant une mesure : le plan relu à la minute suivante rechargeait la partie, et le pilotage restait sans warp. La tentative est dépensée, le warp repart au chargement manuel |
| **X150** | 2026-11-05 | La réponse `y` de `release.py` posait le tag sans le numéro de build, resté hors commit, et publiait des notes automatiques. Le script ne publie plus : il affiche les commandes |
| **X149** | 2026-11-05 | `check_sources.py --update --changelog-reviewed` ignorait `--update` en rendant 0. La combinaison est refusée |
| **X148** | 2026-11-05 | Le renommage d'un dossier oubliait trois magasins indexés par nom : familles de raccourcis, résultats de traduction écartés, verdicts de conflits. Chacun a son `migrate`, avec sa politique en collision |
| **X147** | 2026-11-05 | Les contrôles de session interrompue, pensés pour le lancement, repassaient à chaque réouverture de la fenêtre principale : mesure guidée arrêtée, plan du benchmark effacé, parc verrouillé en fin de série. Les trois runners gardent une série en vol |
| **X146** | 2026-11-05 | `healthIssues` en cache depuis F3 lisait l'index Content Patcher avant son arrivée : un conflit prévu restait hors du badge et de l'accueil jusqu'à l'événement suivant. L'index prévient quand ses paires changent (`onRefreshed`) |
| **X145** | 2026-11-05 | Notes de Keybind Sheet dans `assets/catalog.json`, fichier livré : vérifié, rien à corriger. Le tri A1-T11 le garde comme retouche quand le journal porte la référence ; sans référence, la version neuve le remplace et l'ancien reste dans la sauvegarde d'installation |
| **X144** | 2026-11-05 | Une mise à jour renaissait quand le libellé de la page dépasse le manifeste (Taum's Inventory Hotkeys : même archive réinstallée trois fois). `NexusFallbackCheck.rows` lit le fichier posé dans le journal (`ModHistory.installedFile`) |
| **X138** | 2026-11-04 | Une partie modifiée par l'app perdait ses modifications avec PureBinarySave. L'app écarte les `.bin` après écriture, refuse et explique quand le `.bin` porte la partie, lit la partie dans le `.bin` pendant le talon, et alerte quand un `.bin` retarde sur sa partie (`PureBinarySave+File`) |
| **X143** | 2026-11-04 | La sonde lisait `KeybindSetting.Get`, réduit au premier bouton : un raccourci MCM à plusieurs touches ne concordait plus avec `config.json` et perdait son nom et son aide. Sonde 0.9.32, `GmcmExportRule.McmGetter` |
| **X142** | 2026-11-02 | L'éditeur n'affichait ni nom ni aide pour PureBinarySave, UltraSmooth et la sonde : les deux premiers s'inscrivent à MCM au lieu de GMCM, et les clés i18n de la sonde ne suivaient pas son `config.json`. Sondes 0.9.29 et 0.9.30 |
| **X141** | 2026-11-02 | Restaurer des configs pendant que le jeu tourne ne prévenait de rien, alors qu'un mod chargé réécrit son `config.json` : la confirmation nomme les mods concernés (`ConfigRestoreWhileRunning`) |
| **X140** | 2026-11-02 | La ligne de résumé qu'UltraSmooth écrit à la place des lignes répétées du journal SMAPI devenait une entrée trace datée « UltraSmooth » et imputée à un mod « Optimizer » ; l'erreur répétée ne comptait que cinq fois par série. Le lecteur reconnaît le résumé et rend ses répétitions à la dernière entrée quand la citation la désigne |
| **X137** | 2026-10-18 | La recherche du lot ZIP de traduction calculait les bons résultats pour « Tout sélectionner », mais la liste affichait encore tous les mods et le compteur portait sur toute la modlist. Lignes, compte et sélection partagent désormais le même périmètre filtré |
| **X136** | 2026-10-14 | À la mise à jour, un `config.json` jamais modifié — identique à celui livré par l'auteur — était gardé (règle 1 du tri A1-T11) : StardewOptimizer tournait avec les défauts agressifs de sa 1.0.0 après deux mises à jour. Règle 1b : empreinte d'auteur + archive neuve différente ⇒ le neuf, annoncé au bilan ; sinon gardé |
| **X135** | 2026-10-14 | La fin d'une série pilotée effaçait l'état sur disque (`GuidedPilotStateStore.clear` à `.reporting`) : quitter l'app avant de trancher perdait le retour arrière, le parc restait côté B sans trace. État gardé jusqu'à `dismiss` ou retour arrière réussi |
| **X134** | 2026-10-14 | « Revenir au réglage d'avant » d'un composant de pack écrivait `Mods/<pack>/config.json` (la tête, via `target`) et rendait `.reverted` — le réglage du composant restait inchangé, 78 packs du parc concernés. `configOwner` + `configURL` (dossier réel, pack en pause compris), pilotage et analyse |
| **X133** | 2026-10-11 | Installer la sonde depuis la carte SLO échouait en silence (`catch { return }`) et sans garde jeu ; le volet Stardropium ignorait le jeu ouvert aussi — les deux jumeaux du geste (carte Sonde, Réglages) gardaient et affichaient. Garde + messages distincts, clés existantes réutilisées |
| **X132** | 2026-10-11 | Une mesure guidée lancée sur un profil partait même si `applyEnabledFolders` échouait : le `BisectionRestoreOutcome` était jeté (`{ _ in launchGame() }`) quand `BenchmarkRunner` et `BisectionRunner` le vérifient — jeu sous le mauvais parc, « avant » faussé en silence. `.complete` exigé, message `perf_guided_profile_apply_failed`, pas de lancement |
| **X131** | 2026-10-10 | Une archive livrant ses composants dans un wrapper nommé « Mods » (mod 47995) voyait ce wrapper devenu pack : `Mods/Mods/MajoraMask`, un dossier nommé comme le vrai `Mods` en pause ; un parent partagé nommé « mods » (casse indifférente) est écarté, la collection s'installe à plat — l'instruction de l'auteur. Rejeté en vérif écran de X129 |
| **X130** | 2026-10-10 | Finitions du guide de premier lancement (revue E2-T4) : l'échec de création du dossier Mods s'affiche sous le bouton qui reste cliquable, au lieu de le remplacer ; `@AppStorage(UDKey.onboardingCompleted)` mort retiré de `MainView` ; clé `onboarding_title` inutilisée retirée ; le littéral de la page de clé Nexus unifié en `NexusRequestBuilder.apiKeyPageURL` (4 exemplaires) |
| **X129** | 2026-10-10 | Une archive Nexus sans dossier racine (`flatRoot`) donnait son nom de téléchargement au dossier du mod — date et jeton compris (« StardewOptimizer 53663 1 2026-10-09T19-37Z arMRSFD62 ») ; le dossier prend le `Name` du manifeste (caractères interdits remplacés), repli `UniqueID` puis ancien comportement ; helpers dans `ModZipInstaller+FlatRoot.swift` |
| **X128** | 2026-10-09 | La page Quarantaine lisait le rapport de réparation en mémoire, perdu au relancement et remis à nil par une réparation à vide, quand son badge comptait le disque (X114) : badge à 1, page vide. Liste lue sur le disque, source unique avec le compte (`ModTrash.quarantineEntries`) ; raisons gardées dans chaque `_Trash_` (`.starhubfr-repair-report.json`) ; v1.61.1 |
| **X127** | 2026-10-09 | `ProfileApplyPlan.isCovered` comparait les `UniqueID` avec la casse, contrairement aux diagnostics du profil et à SMAPI : un mod dont l'identifiant change de casse était mis en pause ; minuscules des deux côtés (latent, 0 cas sur le parc) |
| **X126** | 2026-10-09 | Les deux index de sauvegardes, relus vides s'ils étaient abîmés, étaient réécrits avec la seule nouvelle sauvegarde — l'entretien proposait alors de jeter tout l'historique comme orphelin ; index mis de côté, état « non lisible » tenu tant qu'il l'est |
| **X125** | 2026-10-09 | Six appels de `scanMods` (synchrone, lourd) depuis l'interface — installation de la sonde, fin de diagnostic, réparation de manifeste — gelaient l'app ; un seul chemin d'arrière-plan, `rescanInBackground` |
| **X124** | 2026-10-09 | `release.py` sortait en 0 sur chacun de ses cinq échecs ; `sys.exit(create_release())`, 1 sur toute erreur |
| **X123** | 2026-10-09 | L'index des archives Nexus, relu vide s'il était abîmé, faisait oublier les archives déjà gardées ; reconstruction depuis `files/`, index abîmé mis de côté |
| **X122** | 2026-10-09 | L'impact par mod gardait l'état actif/en pause de sa dernière relecture ; redérivé depuis l'historique gardé à chaque bascule |
| **X121** | 2026-10-09 | Une clé d'API effacée pendant le tri de « Vérifier sur Nexus » laissait la vérification « en cours » pour la session ; le garde relit le Trousseau et referme la passe |
| **X120** | 2026-10-09 | Fermer la feuille d'un téléchargement de dépendance laissait l'attente en place : fausse alerte sur l'archive suivante ; effacée avec la source |
| **X119** | 2026-10-03 | La santé des accroches de la sonde (`loads.jsonl`, champ `Health`) disait « missing » à la fois pour la panne et pour « rien à observer » : Content Patcher absent (43/43 enregistrements de benchmark) ou aucun rappel d'asset vu affichaient à l'écran des diagnostics faux ; « absent » et « idle » séparent désormais, l'app ne réagit qu'à « missing » (sonde 0.9.1) |
| **X118** | 2026-09-29 | Le croisement de la liste noire au disque (X116) relisait tout le parc à chaque lancement (9,3 s) : un registre des mods vérifiés propres, par empreinte (taille + date du dossier, du manifeste, du DLL), ne relit que les mods changés — 0,9 à 1,2 s ; relecture complète si la liste change ou toutes les 24 h |
| **X117** | 2026-09-29 | `ProbeAnalysis` ramenait le coût direct en ms par tick à 60 ticks/s : la cadence mesurée de chaque côté (`Update.Count / WallSeconds`) la remplace — 35 à 50 ticks/s sur le parc réel, pas variable sous UltraSmooth 2.3.9 |
| **X116** | 2026-09-29 | La liste noire générée par smapi.io (SMAPI `d6f868e`) admet des entrées par empreinte du DLL d'entrée et des fichiers par extension, que le décodeur écartait en silence ; les fichiers piégés n'étaient jamais vérifiés (fonctions sans appelant depuis A2-T7). `SmapiBlacklistScan` croise le disque selon les règles de SMAPI |
| **X115** | 2026-09-25 | Chaque événement de corbeille `Mods/_Trash_*` était un « Skipped mods » `ERROR` de SMAPI à chaque lancement : la corbeille vit sous `<jeu>/_StarHubFR_Corbeille/`, les anciens événements marqués migrent. Au passage, le badge X114 lisait `Mods/` où le réparateur n'écrit jamais : toujours 0 |
| **X112** | 2026-09-24 | « Vider les mods désactivés » effaçait ~720 dossiers sans retour, hors corbeille : `ModTrash.trash` met le lot en un événement (partagé avec `deleteMod`), « Tout remettre » le rend avec ses données |
| **X111** | 2026-09-24 | Après « Effacer », chaque ligne du journal de l'app jetait la tête du bloc SMAPI (ses `ERROR` de démarrage) : `LogBudget.appending` jette l'entrée de l'app la plus ancienne, sinon le bruit SMAPI |
| **X110** | 2026-09-24 | La corbeille ne purgeait pas un mod en 0555 (`Code=513`, « Vider » bloqué au premier) : purges par `removeItemGrantingWriteAccess`. 1 mod du parc, Toothless Pet |
| **X109** | 2026-09-24 | « Tout activer / désactiver » vidait le profil actif si `Mods/` était illisible (disque externe éjecté) : `ProfileRecovery.adoptDiskState` refuse une lecture illisible |
| **X108** | 2026-09-24 | Snooze « jusqu'à la prochaine version de Stardew » réveillé à la première lecture du journal quand la version était inconnue ; au passage, deux silences d'écriture du report C2-T4 journalisés et la sauvegarde de config une-par-jour unifiée |
| **X107** | 2026-09-24 | Un favori ou une marque « à écarter » orphelins restaient pour toujours : purge unique dans `forgetStores`, et l'Entretien juge six magasins (`folderKeyedPreferenceKeys`). 1 orphelin sur le parc, SVE |
| **X106** | 2026-09-13 | Un `NSLock` sous contexte async — aucun `await` dans les sections critiques (verdict mesuré), mais la migration Swift 6 les aurait cassées : helpers synchrones, X87 épinglé par sabotage. Contient la clôture P5 et Swift 6 L1–L6 (453/202 → 49/0 bloquants, mode 6 tenu après la tranche d'isolation) |
| **X105** | 2026-09-10 | `Backups/` sous `StarHubFR/`, l'ancien dossier disparaît à la migration ; 220 chemins absolus repointés avant le rename |
| **B1-T1** | 2026-08-01 | Boutons Activer/Désactiver et Supprimer sur la fiche mod (parité avec la liste, mêmes confirmations). Absents pour un… |
| **B1-T2** | 2026-08-01 | Tri, filtres, catégorie, page et recherche portés par ModListFilters dans le ViewModel. La remise à la page 1 est por… |

**Bissection guidée — Axe A · livrée en v1.11.0**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **A4-T1** | — | Modèle de session de bissection (Core, testable) : ensemble de départ, partition en deux, verdict utilisateur (« ça p… |
| **A4-T2** | — | Application d'une étape : activer/désactiver la moitié courante en réutilisant la machinerie de profils, avec instant… |
| **A4-T3** | — | UI de session dans l'onglet Diagnostic : étape n sur ~log₂(N), liste des mods de l'essai courant, boutons de verdict,… |
| **A4-T4** | — | Respect des dépendances : ne jamais désactiver un framework dont un mod actif de l'essai dépend (sinon les faux posit… |
| **A4-T5** | — | Conclusion : l'écran final nomme le mod trouvé, le laisse en pause (tous les autres sont réactivés) et offre « tout r… |
| **A4-T6** | — | Actions sur le mod trouvé : page Nexus, fiche du mod (où vit son historique d'erreurs), et « garder ce mod en pause »… |

**Hub de traduction FR, phase 1 : diagnostic — Axe C · livrée en v1.13.0, C2-T4 le 2026-09-08**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **C1-T1** | — | Calculer, pour chaque mod, la couverture i18n : clés de i18n/default.json (ou en.json) présentes/absentes dans i18n/f… |
| **C1-T2** | — | Badge de couverture dans la liste des mods, branché sur le filtre FrenchTranslationScope existant. Livré (c6d4fec, be… |
| **C1-T3** | — | Section « Traduction » sur la fiche mod : compteur, date du dernier fr.json, lien vers l'éditeur. · M Livré (v1.13.0)… |
| **C1-T7** | — | Isoler les mods partiellement traduits : sur le parc, 392 sont complets et 31 ne le sont qu'en partie. Livré (6755f22… |
| **C1-T4** | — | ~~Test structurel « mod de traduction pure »~~ → requalifié et livré autrement (46ce633), après mesure sur le parc. -… |
| **C1-T5** | 2026-08-01 | Signaler qu'un fr.json disparu existe encore dans une sauvegarde. Mesuré le 2026-08-01 sur le parc réel : 92 mods ont… |
| **C1-T6** | — | Décoder les i18n/.json comme le fait SMAPI, dont le comportement a été mesuré sur la DLL du jeu : File.ReadAllText ho… |
| **C1-T8** | — | Un mod dont la seule traduction est fr-FR.json (variante régionale) s'affiche « traduit en français » dans le filtre… |
| **C2-T1** | — | Vue côte à côte : clé, valeur EN, valeur FR, état (traduite / manquante / identique à l'EN / obsolète). · M Livré (85… |
| **C2-T2** | — | Détection d'obsolescence : une valeur FR est suspecte si la valeur EN a changé depuis la dernière écriture du fr.json… |
| **C2-T3** | — | Recherche et filtre par état. Livré avec la vue diff (8538c17) : un cadrage par état dont le libellé porte le compte,… |
| **C2-T5** | — | Regrouper les lignes du diff par section de commentaire du fichier. Répond au besoin de « voir les dialogues par pers… |
| **C2-T4** | 2026-09-08 | Delta des clés de config et de traduction après mise à jour (`UpdateKeySnapshot`, `KeyRenameMatcher`), section « Dernière mise à jour » sur la fiche ; l'anglais du mod ne se fige plus |

**Hub de traduction FR, phase 2 : édition & assistance — Axe C · livrée par morceaux (v1.15.0 → v1.17.0), clos le 2026-10-02**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **C3-T1** | — | Édition en place depuis la vue diff (écriture atomique, backup systématique via ModConfigBackupManager). · M · risque… |
| **C3-T3** | 2026-08-19 | Pré-traduction assistée. Deux voies, l'une n'exclut pas l'autre : API distante (DeepL/Claude/Google, clé au trousseau… |
| **C3-T4** | 2026-08-19 | Glossaire de termes du jeu pour la cohérence (noms de PNJ, objets, saisons), amorcé depuis les traductions officielle… |
| **C3-T5** | 2026-09-24 | Lot de traduction : export/import `.json` (2026-08-21), puis fusion entre traducteurs avec arbitrage et lot ZIP (`e417b916`) |
| **C3-T6** | 2026-08-18 | I18nLenientParser garde la première occurrence d'une clé JSON dupliquée ; le jeu (Newtonsoft) garde la dernière. Trou… |
| **C3-T7** | 2026-08-20 | Secours de traduction en ligne (DeepL) |
| **C3-T8** | 2026-08-21 | Traduire une sélection de la source |
| **C3-T9** | 2026-10-15 | Ne bloquer que les marques qui cassent le jeu (mesuré dans la DLL) : portraits, `@`, `#$b#`, variables `%` en avertissement ; `#` nu bloquant ; chaque écart dit manquant ou en trop ; IA relancée dans le bon sens. Parc 3 477 → 374 lignes bloquées ; validé à l'écran |
| **C3-T10** | 2026-10-15 | `$` suivi d'une majuscule est du texte (relu dans `Dialogue` : commandes en minuscules) — fautes de frappe d'auteur `$I`, `$There.` ; parc 374 → 341 lignes bloquées ; `{{Random:…}}` non engagé ; validé à l'écran le 2026-10-16 |
| **C4-T4** | 2026-08-28 | §audit-config-menus — Lire le ConfigSchema de content.json (Content Patcher) : type, valeur par défaut, valeurs admis… |
| **C4-T5** | 2026-08-28 | §audit-config-menus — Sortir l'éditeur de JSONSerialization. Défaut indépendant des menus de config, trouvé en instru… |
| **C4-T6** | 2026-09-04 | Dire quand le fichier va être réécrit sous nos pieds |
| **C4-T1** | 2026-09-09 | Étiqueter les options des mods C# avec les libellés `config.*` de leur `i18n/` (FR champ par champ, repli clé brute) — `ConfigLabelResolver` + `groups(labeledBy:)`, 12 tests |
| **C4-T7** | 2026-09-09 | Angles morts keybind : co-déclenchements sous-ensemble (`SubsetOverlap`, jamais intra-mod), catégorie manette (`isGamepad`), collisions latentes des mods en pause (hors `problemCount`), R4 pour tous — 11 tests |
| **C4-T8** | 2026-09-09 | Constat réfuté, clos sans code (option A de §8.2) : le journal SMAPI ne montre pas la normalisation. 2 mods sur ~966 publient leur config entière, un seul hors `TRACE` ; SLO — l'exemple qui a motivé la tâche — renomme ses clés (3 communes sur 46) ; et là où le rapprochement est parfait (UIS2, 85/85), l'écart mesuré est **nul**. Le journal reproduit la config lue |
| **C4-T2** | 2026-08-29 | Champs de raccourcis clavier : validation des noms SButton, détection des collisions entre mods. · M §audit-config-me… |
| **C4-T3** | 2026-08-28 | Spike mené le 2026-08-28. Verdict : non-go sur les menus de config — et une meilleure source trouvée à côté. §audit-c… |
| **C4-T9** | 2026-09-15 | Un mod de remap n'est pas en conflit avec le jeu : liste d'UniqueID sans la casse (`vanillaRemapModIds`), seul faux positif GCSR écarté — 16 lignes de conflit jeu sur 12 mods ; collisions mod-mod conservées, note `remapModsIgnored` |
| **C4-T10** | 2026-09-15 | Les 466 raccourcis du parc passent du champ texte au contrôle de capture : `Control.keybind` porte l'orthographe d'origine, R4 partagée, session sticky, AZERTY « a · Q » (`UCKeyTranslate`), annotation « lié à » (signatures canoniques, conflit jeu prioritaire, manette distinguée) |
| **C4-T11** | 2026-09-15 | Les listes déroulantes des enums de DLL : lecture live des métadonnées à l'ouverture de l'éditeur (`DotNetMetadata`), cache par empreinte, oracle `tools/gmcm_options.py` (122 mods, 0 écart), dataset figé en filet |
| **C4-T12** | 2026-09-24 | Le conflit se voit dès la capture : l'annotation « lié à » lit toutes les liaisons actives (`KeybindReport.activeUses`), plus les seules collisions — une touche portée par un seul autre mod est nommée tout de suite ; même mod exclu |
| **C4-T14** | 2026-09-24 | Les entrées des listes déroulantes prennent le libellé que le mod publie : `config.<clé>.values.<valeur>` des packs CP (617 listes sur 1227, 59 packs en français) et `config.<clé>.<valeur>` des mods C# ; seules les valeurs admises sont cherchées |
| **C5-T2** | 2026-09-23 | README : bannières rapatriées de `stardew-thai-translations` dans `assets/banners/`, changelog intégré « deux dernières versions », A1-T6/T8 décrits ; le hub thaï n'y figurait déjà plus |
| **C7-T1** | 2026-11-19 | Lien d'une traduction hors Nexus prouvé par empreinte de clés (`TranslationLinkProposal`) |
| **C7-T2** | 2026-11-19 | Doublon de traduction détecté avant écrasement (`TranslationDuplicateGuard`) |
| **C4-T18** | 2026-11-05 | Valeur par défaut d'un réglage de mod C# : la sonde 0.9.33 exporte une config neuve, et l'éditeur en tire le badge « Modifié » et le bouton de retour (`GmcmModOptions+Defaults`) |
| **C4-T22** | 2026-11-02 | Clés d'API et mots de passe masqués dans le formulaire de l'éditeur (`ConfigSecretField`), sur des formes précises de noms |
| **C4-T21** | 2026-11-02 | Touches rejouées : `Tabs[].Keybinds` de Taum's Inventory Hotkeys sort des collisions (`emitted`), et un bouton sans mod actif pour sa touche est signalé (`KeybindScanner.relays`) |
| **C4-T20** | 2026-11-02 | L'app garde la dernière capture de chaque mod (`GmcmCaptureArchive`) : un mod en pause ou absent de la dernière partie garde ses libellés et sa présentation |
| **C4-T19** | 2026-11-02 | L'éditeur reprend sections et ordre du menu du jeu (sonde 0.9.31, `GmcmModOptions+Layout`) ; ce que le menu ne montre pas reste à la fin |
| **C4-T17** | 2026-10-03 | Conflits de raccourcis selon le contexte : touche de modification maintenue, réglage inerte, contexte d'écoute relevé dans le code des mods (`assets/keybind-contexts.json`, `KeybindContexts`) ; l'éditeur décide comme le rapport ; parc 38 → 19 (SOURCES §6 ter) |
| **C4-T16** | 2026-10-02 | Écran des raccourcis simplifié : une couleur par sorte de conflit (`ConflictKind`), cartes par gravité, tuiles qui mènent, inventaire « Liés » par défaut, touches en capuchon, relief et survol |
| **C4-T15** | 2026-10-02 | Vue clavier / souris / manette du rapport de raccourcis, née de la maquette validée : géométrie MacBook ISO/ANSI (Core), placement par la règle de la capture, conflit du rapport, popover → éditeur sur la clé ; rien ne se perd (« Sans touche dédiée ») |
| **C4-T10 (correctif)** | 2026-10-02 | La capture de raccourci nommait la touche par sa position US ; le jeu Mac (MonoGame) lit son libellé — mesuré dans l'IL, la SDL du jeu, et en jeu sur AZERTY. `MacKeyCodeMap.capturedName` + refus des touches que le jeu ne voit pas |
| **C4-T13** | 2026-10-02 | Saut au réglage précis (l'engrenage scrolle l'éditeur sur la clé, surlignée) + export Markdown du rapport (`KeybindReportExport`, Core testé) ; C3-T2 pesé et non engagé — axe C clos |
| **C3-T2** | 2026-10-02 | Scan élargi aux assets Content Patcher pesé et **non engagé** : cas clos sans code, à rouvrir sur un parc qui le demande |
| **C5-T1** | 2026-09-24 | Page « Traductions FR » à la place du hub thaï (il n'était exposé par aucun réglage) ; énoncé redéfini le même jour |

**Profils, favoris & backups exploitables — Axe B · B4 livré en v1.18.0, B3 aux trois quarts**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **B3-T1** | 2026-08-24 | Choix à la création : profil vide (défaut demandé) ou instantané des mods actifs. · S · validé à l'écran le 2026-08-2… |
| **B3-T2** | — | Favoris de mods, avec « importer les favoris dans ce profil ». Livré : étoile sur chaque ligne de premier niveau et s… |
| **B3-T3** | — | Duplication d'un profil. · S · ProfileFactory.duplicate, la copie porte son propre identifiant et n'est pas activée |
| **B3-T4** | 2026-08-24 | Diagnostic de profil au changement : mods manquants, dépendances non satisfaites, couverture FR (réutilise C1-T1). ·… |
| **B3-T5** | 2026-08-27 | Configurations par profil |
| **B3-T7** | 2026-08-27 | Supprimer un profil laisse son magasin de configs derrière lui. deleteProfile (StarHubTHViewModel.swift:7002) retire… |
| **B3-T6** | 2026-08-27 | Notes libres par mod, persistées au profil (annotations contextuelles : « désactivé en multi car désync », « à mettre… |
| **B4-T1** | 2026-08-22 | Regroupement par mod puis par version, tri (dernier backup, A→Z, Z→A), recherche. · M · livré le 2026-08-22 (7c9efce)… |
| **B4-T2** | 2026-08-24 | Retour utilisateur explicite après restauration (ce qui a été écrit, où). · S · validé à l'écran le 2026-08-24. ModIn… |
| **B4-T3** | 2026-08-24 | Garantir qu'une restauration met à jour le registre : version, écrasement du dossier existant, recréation s'il a disp… |
| **B4-T4** | 2026-08-01 | Récupérer un fichier isolé depuis une sauvegarde |
| **B2-T1** | 2026-08-27 | ETA et débit pendant les téléchargements Nexus, et panneau de downloads observable : statut par téléchargement, %, vi… |
| **B2-T2** | — | Poids par mod, total de Mods/, espace disque restant (en pied de barre latérale). Livré : Models/ModsFolderSizer.swif… |
| **B2-T3** | 2026-08-26 | Boutons de rafraîchissement sur la quarantaine et les alertes système ; sur la fiche mod, rafraîchissement automatiqu… |
| **B2-T4** | 2026-08-25 | Guidage quand unrar/unar/7z manque. Socle déjà en place : l'accueil affiche l'état d'installation de unar avec la com… |
| **B2-T5** | 2026-08-25 | ~~Reprendre l'affichage des dates d'un mod~~ → requalifié en ajout, puis livré. · S Revérifié le 2026-08-25 : ce n'ét… |
| **B2-T6** | — | Quota Nexus quotidien visible (header x-rl-daily-remaining). Livré : les six en-têtes x-rl- sont relevés sur toute ré… |
| **B2-T10** | 2026-08-27 | Re-vérifier par Nexus les mods que smapi.io n'a pas pu juger. La détection des mises à jour est intégralement délégué… |
| **B2-T9** | — | Trier la liste des mods par poids. Livré : chaque ligne porte sa taille (teintée au-delà de 100 Mo — 22 dossiers du p… |
| **B2-T8** | 2026-08-25 | Cesser d'émettre quand le quota est à zéro. NexusRateLimitGate replafonne son back-off à 15 min (maxBackoff) : sur un… |
| **B2-T7** | 2026-08-25 | UpdateCautionMessage : si un manifest installé expose ce champ (extension SMAPI tolérée, absente = pas d'alerte), ale… |
| **B1-T4** | 2026-08-25 | Réunir les problèmes dans l'onglet qui porte ce nom |
| **B1-T3** | — | Pastilles d'anomalie dans la liste des mods. Livré : une pastille orange près du nom réunit les trois signaux — erreu… |

**Fiabilité du registre & compatibilité — Axe A · 3 items ouverts**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **A1-T3** | — | Installer une archive sans manifest.json |
| **A2-T1** | 2026-08-25 | Client de l'API smapi.io/api/v3.0/mods : POST ModSearchData (UniqueID + version installée + update keys + version SMA… |
| **A2-T2** | 2026-08-25 | Afficher le statut, brokeIn et le lien de mise à jour non officielle / mod de remplacement sur la fiche mod et dans l… |
| **A2-T3** | 2026-08-31 | Fallback sur Pathoschild/SmapiCompatibilityList (mods.jsonc, jointure sur UniqueID) quand smapi.io est injoignable, e… |
| **A2-T4** | 2026-08-25 | Cache persistant + update check incrémental |
| **A3-T7** | 2026-09-25 | Description et historique de la fiche sans clé : repli v2 GraphQL (`NexusModDetailV2`) quand la v1 revient vide ; 609 versions sur 609 identiques à la v1 sur 31 fiches |
| **A3-T5** | 2026-08-26 | Ce qui est posé se voit, se suit et ne se propose plus |
| **A3-T1** | 2026-08-25 | Recherche automatique des NexusID manquants (correspondance nom + auteur, proposition validée par l'utilisateur, jama… |
| **A3-T2** | 2026-08-25 | Client de recherche Nexus (GraphQL v2) |
| **A3-T3** | — | Trouver les traductions françaises des mods installés |
| **A3-T4** | 2026-08-25 | Trouver les suppléments d'un mod installé |
| **A3-T6** | 2026-08-29 | Déclarer une traduction que l'app n'a pas posée |
| **A5-T1** | 2026-08-29 | Lire les conflits que Content Patcher journalise |
| **A5-T2** | 2026-08-30 | Signaler soi-même une incompatibilité, ou en écarter une |
| **A5-T3** | 2026-08-29 | Le paragraphe de compatibilité de l'auteur, sur la fiche |
| **A1-T7** | 2026-09-15 | La mise à jour d'un mod ne perd plus ses données de partie : `PreservedModData` compare ancien dossier et archive neuve avant l'effacement, remet les extras, échecs nommés au bilan (règle §8.4 : absent de l'archive neuve ⇒ donnée locale) |
| **A2-T7** | 2026-09-15 | Un mod de la liste noire SMAPI (malveillants) signalé avant le lancement : `SmapiBlacklist` lit le JSONC, croisement sans la casse, illisible ⇒ `nil` jamais liste vide, alerte critique + bandeau rouge, jamais de suppression |
| **A1-T8** | 2026-09-23 | Mettre en pause chiffre ce que le mod laisse dans les sauvegardes et suspend la bascule derrière l'avertissement (Zofia : 757 objets pour Alchemistry en pause) — lecture seule ; masse et désinstallation restent muettes |
| **A1-T6** | 2026-09-23 | La fiche d'une sauvegarde nomme les mods en pause qui y ont laissé du contenu (objets, bâtiments, données), chaque rangée ouvre la fiche du mod — résolution contre le parc entier, doublon actif ⇒ muet ; absents hors périmètre |
| **A1-T9** | 2026-09-23 | La fiche d'une sauvegarde nomme aussi les mods **disparus** du parc qui y ont écrit (clés `smapi/mod-data/<uid>` à uid exact, `legacy-migrated` écarté) ; familles arbres et locations lues ; scan de 37 Mo partagé entre sections |
| **A1-T5** | 2026-10-03 | Le mod d'une archive qui vit dans un bundle `.app` (Stardew Save Launcher) n'est plus installé seul en silence : refus nommé, l'application est le produit ; layout `.app`+`Contents` exigé, le cas voisin reste un mod |
| **A1-T4** | 2026-10-02 | Exemples et gabarits sous un vrai mod ne sont plus listés comme composants : règle de traversal copiée du code SMAPI (`ModFolderTraversal`) ; 15 entrées fantômes mesurées à l'activation simulée |
| **A1-T1** | 2026-10-02 | Dépendances requises absentes du disque : plan (Core), feuille récapitulative, page Nexus exacte (dump Pathoschild), contrôle d'identifiant de l'archive ; + `"IsRequired"` en texte lu comme SMAPI |
| **A1-T10** | 2026-09-24 | « Nettoyer… » retire d'une sauvegarde les clés des mods disparus : feuille clé par clé, sous le verrou des saves, backup vérifié seulement s'il y a à retirer, écriture atomique BOM préservé ; item atypique laissé et compté (Zofia : 35 clés, 1,2 s) |
| **A1-T12** | 2026-10-07 | Les mods internes de SMAPI (`ConsoleCommands`, `SaveBackup`, `ErrorHandler` des vieux parcs) ne sont plus mis en pause par « Tout désactiver », les profils ni la bissection ; suppression refusée (`ModItem.isSmapiBundled`) |
| **A2-T5** | 2026-10-07 | 3e source hors ligne : `smapi-internal/metadata.json`, bornes de version lues (`SmapiLocalMetadata`) ; sans elles, 14 faux signaux sur le parc pour 1 réel |
| **A3-T8** | 2026-10-07 | Approuver un mod Nexus depuis sa fiche, refus typés (`NexusEndorsement`) ; nombre d'approbations en fiche, liste et grille, tris associés |
| **A1-T2** | 2026-10-08 | Manifeste illisible : ligne critique aux Alertes, restauration du manifeste seul depuis le backup le plus récent, sinon réinstallation Nexus ; le mod reste listé, le geste suit le rescan |
| **A5-T10** | 2026-10-10 | Catalogue A5-T7 remesuré sur les versions du parc (UltraSmooth 2.4.15, Radiance 2.3.1, Stardropium 0.2.2-beta) : 4 méthodes communes de plus, StardewOptimizer entre au catalogue (4 méthodes avec UltraSmooth dont `Monster.update` par balayage dynamique) ; 6 paires, puis 7 avec SO × US |
| **A5-T5** | 2026-10-08 | Signal des conflits élargi, mesuré source par source : le parseur lit `.03`, `'…'` et `,,` en tableau (13 fichiers CP + 9 i18n gagnés, 0 paire nouvelle) ; `Load` à jetons et `EditData`/`EditImage` mesurés et clos sans alerte |
| **A5-T4** | 2026-10-08 | Conflits `Load` exclusifs Content Patcher prévus depuis les fichiers : porte d'activation unitaire, ligne « Prévu » dans le rapport ; 3 duos dormants, 0 actif. Vérifié dans l'app par l'auteur le 2026-10-08 ; gestes en masse → **A5-T8** |
| **A5-T8** | 2026-10-08 | « Tout activer », la sélection et l'activation d'un profil annoncent les paires en conflit qu'ils rendraient actives, deux mods réveillés ensemble compris ; une confirmation récapitulative (`newConflicts`, `BulkConflictGateStore`) |
| **A5-T6** | 2026-10-08 | Dépendances cachées sur le code d'un autre mod : chaînes `#US` résolues contre les `TypeDef` réels (161 paires, 21 actives non déclarées) ; fiche et aperçu de mise à jour. Vérification à l'écran par l'auteur en attente |
| **A5-T9** | 2026-10-08 | `Load` exclusifs sous `When` de config mesurés : 0 paire active, 3 couples nouveaux seulement si des packs en pause revenaient (Dizzi Force × Choice, 91 cibles) ; laissé sans code, décision de l'auteur |
| **A5-T7** | 2026-09-26 | Deux mods de performance qui patchent les mêmes méthodes : catalogue décompilé (marche 1), puis carte Harmony de la sonde (marche 2) — Stardropium × UltraSmooth 6, pas 9 |

**Éditeur de sauvegardes complet — Axe B6 · en cours**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **B6-T1** | 2026-11-27 | Partie lue une fois en arbre XML (`SaveDocument`), écrite d'un coup sous garde d'empreinte, jeu lancé revérifié à l'écriture |
| **B6-T2** | 2026-11-27 | Parties PureBinarySave éditables : partie vraie lue dans le `.bin`, écrite en XML complet, `.bin` à la Corbeille |

**Découverte de nouveaux mods — Axe G · livré en v1.25.0**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **G-T1** | 2026-08-25 | Spike de validation API : mods triés (endossements, mise à jour, création), filtre par tag French, champ endossements… |
| **G-T2** | — | Onglet « Découvrir » : trois sections (une requête chacune, cache 24 h, rafraîchissement manuel seul), recherche par… |
| **G-T3** | — | Install direct depuis la fiche : pipeline des mises à jour appliqué à un mod non installé. API réservée Premium — 403… |

**Cohérence UI : un seul langage pour toute l'app — Axe H · ✅ clos le 2026-09-09** *(12 livrés, 1 abandonné)*

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **H-T1** | — | Châssis |
| **H-T2** | — | Navigation |
| **H-T3** | — | Accueil tableau de bord |
| **H-T4** | — | Mods, pilote du reskin |
| **H-T5** | 2026-08-31 | Lot Parties |
| **H-T5b** | 2026-08-31 | Hero de sauvegarde illustré |
| **H-T5d** | 2026-09-02 | Lecture d'une sauvegarde : la queue au lieu du fichier entier |
| **H-T6** | 2026-09-02 | Lot Santé & secours |
| **H-T7** | 2026-09-09 | Lots Journaux & Réglages, deux releases : `LogsView` 26 tailles littérales → 0, `SettingsView` 53 → 0 ; tokens monospace ; onze sections rangées en quatre groupes par un type Core sous test ; état vide qui dit s'il est filtré ; quatre infobulles de toolbar rendues atteignables (cible ~13 pt → 18×18, elles ne sortaient jamais) |
| **H-T8** | 2026-09-09 | Hub de traduction, reskin de continuité : 74 littérales → 0 sur cinq vues, deux tokens monospace de plus (10 et 9 pt). Le reste du lot est un **constat** — accessibilité et états vides étaient déjà tenus, six faux positifs sur six ; aucun correctif inventé. `ThaiTranslationHubView` écarté : `C5-T1` doit le refondre |
| **H-T5e** | 2026-09-09 | Vignette illustrée d'une ferme de mod : image de l'auteur recadrée sur mesure (profil de luminance pour situer cartouche et bordure) au format exact des sept autres ; le SF Symbol reste le filet |
| **H-T5c** | 2026-09-09 | ⛔️ **Abandonné** (décision de l'auteur, §8.3). Son prérequis était faux — les calques du fermier existent dans le `Content` du jeu installé — mais un lecteur de `Texture2D` est une capacité neuve, que §9 exclut de l'axe H |
| **H-T9** | 2026-09-09 | Closage : audit de fidélité de Découvrir à **zéro écart** (29 valeurs de style identiques v1.25.0 ↔ aujourd'hui, tokens résolus ; 21 « écarts » initiaux tous faux, dus à un périmètre trop étroit), artboard `Screens` ajouté à `/design`, trois images mortes retirées du bundle |

**Dette technique — §7**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **F9** | 2026-09-25 | `check_sources.py --fetch-changelogs` lit les changelogs Nexus par l'API v2 GraphQL sans clé (`modFiles.changelogText`) ; `--use-keychain` et la lecture du Trousseau retirés |
| **F2** | 2026-10-16 | Audit optimisation & sécurité clos : inventaire 2026-08-05 rattrapé, grille d'écritures Vortex sur 151 sites, extraction d'archives, perf & concurrence (zéro nouveau défaut) ; **F2-T1** quick wins de build, **F2-T2** compilation incrémentale par défaut (×26 à ×64 à chaud) ; correctifs portés en F3 |
| **F3** | 2026-09-12 | Le lag de frappe venait d'`inferTag` relancé par frappe (~150 regexes sans mémoïsation, ~0,7 s de fil principal par lettre, nommé par capture Instruments) — tag calculé une fois à l'init ; A/B trois témoins : défaut préexistant. **Passe groupée livrée le 2026-10-10** : `healthIssues` stockée et recalculée aux entonnoirs (§7, F2), export de lot hors fil principal |
| **F5-T1** | 2026-09-10 | Données sous `~/Library/Application Support/StarHubFR/` derrière l'accesseur `AppSupport`, migration reprenable déclenchée par `static let` ; `Backups/` reste derrière (X105) |
| **F5-T2** | 2026-09-10 | Identité `com.mrbabilo.StarHubFR` + schéma `nxm` ; 45 clés UserDefaults recopiées jamais écrasées, Trousseau basculé avec lecture de secours sur l'ancien service |
| **F7** | 2026-09-09 | `currentTab` de `String` à `SidebarDestination` (Core, 15 cas), `MainView` switche sans `default:` — une 16ᵉ destination sans page casse le build |
| **F4** | 2026-10-07 | Clos non reproduit : l'en-tête de pack n'est jamais indexé ; garde structurelle, `DependencyIndex.build` n'indexe plus la clé vide |
| **F6-T1** | 2026-10-08 | Une mesure de couverture FR plus ancienne n'écrase plus une plus récente (re-mesure ciblée, invalidation après mise à jour) : tampon par mod dans `FrenchCoveragePass.State` |
| **F6-T3** | 2026-10-08 | Un seul lecteur du journal SMAPI : les alertes du volet santé passent par `SmapiLogParser` (`header(of:)`, `smapiErrors`), scanner du ViewModel retiré |
| **F6-T4** | 2026-10-08 | Ancres de version : `UniqueID` comparé sans la casse de bout en bout (`ModVersionAnchors`), ancres existantes fusionnées à la lecture ; clôt **F6** |
| **F8** | 2026-10-06 | L'échec du gate L10n nomme le fichier JSON, la ligne et la colonne, sans pile Python |

**Performance mesurée — Axe D · en cours**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **D1-T1** | 2026-10-02 | Détection de Profiler (Core) et carte de guidage dans l'onglet Performances : absent / en pause / actif |
| **D1-T2** | 2026-10-03 | Abandonné : lecteur `[RawLog]` écrit puis retiré, la sonde mesure la même chose sans seuil |
| **D1-T3**, **D1-T4**, **D1-T5** | 2026-10-03 | Remplacés par la sonde : impact par mod (**D5-C**), mesure guidée et chargements (**D5-A**, **D5-B**) |
| **D2-T1** | 2026-10-06 | `SloOptimizerConfig` (Core) lit la ligne `[OPTIMIZER CONFIG]` de SLO, format relevé dans la DLL ; forme changée = `nil` |
| **D2-T2** | 2026-09-26 | Abandonné sur mesure : les rapports d'UltraSmooth ne nomment aucun mod et leurs chiffres centraux sont faux |
| **D2-T3** | 2026-10-06 | Carte « Environnement » : SLO, menus de config, poids des packs CP ; lecteur Newtonsoft commun (57 faux illisibles → 0), `Include` au vrai format (2 371 → 21 252 modifications) |
| **D2-T4** | 2026-10-07 | « Lancer avec diagnostics » : sonde et mesures SLO activées le temps d'une session, rapport corrélé au retour, réglages restaurés |
| **D2-T5** | 2026-10-07 | Carte « Mémoire — Stardropium » : relevés matinaux avant/après, lancement guidé et restauration ; essai guidé validé par l'auteur |
| **D4-T1** | 2026-09-26 | Sonde v0.3 → v0.4.2 : coût propre et allocations par gestionnaire d'événement et par mod ; options GMCM bornées relevées |
| **D4-T2** | 2026-09-26 | L'app lit `harmony-map.json`, `timings.jsonl`, `mod-costs.jsonl` (`ProbeSessions`, `ProbeHarmonyMap`, `ProbeFiles`) |
| **D4-T3** | 2026-10-03 | La sonde est construite par `build_app.py`, embarquée dans l'app, installée ou mise à jour depuis la carte « Sonde » (`ProbeBundle`) |
| **D4-T4** | 2026-09-28 | Avant/après entre deux sessions de la sonde (quatre plans) ; validé à l'écran le 2026-10-04 |
| **D4-T5** | 2026-09-26 | Coût des patches Harmony par mod, opt-in (v0.4.1 → v0.4.8), validé en jeu |
| **D4-T7** | 2026-09-27 | L'éditeur de config lit `gmcm-options.json` : curseur pour les options bornées |
| **D4-T8** | 2026-10-05 | Mémoire du processus par minute (sonde 0.9.12) : RAM, pic suivi par tick (`PeakWorkingSet64` rend 0 sur macOS), réservée ; livré en code |
| **D4-T9** | 2026-10-06 | Charge de la scène par minute (sonde 0.9.21), validée en jeu |
| **D5-A** | 2026-09-29 | Mesure guidée en jeu depuis l'onglet Performances (sonde 0.5.0 → 0.5.2), validée en jeu le 2026-09-29 ; textes 0.9.2 à confirmer |
| **D5-B** | 2026-09-30 | Temps de chargement du jeu et des sauvegardes (sonde 0.6.0) ; validé en jeu le 2026-10-04, panneau de suivi et décompte à confirmer |
| **D5-C** | 2026-10-01 | Score par mod tiré des mesures de la sonde (`ModImpactSources`, `ModImpactHistory`) ; badge et filtre de liste le 2026-10-04 |
| **D6** | 2026-10-12 | Mesure pilotée d'un clic : la sonde 0.9.25 conduit la session (warp, nuit sautée, sortie), `GuidedPilotRunner` enchaîne avant, geste, après et rapport, reprise après plantage ; « Benchmarker ce mod » depuis les chargements et l'analyse. Sorti en v1.63.0, validé à l'écran le 2026-10-16 |

**Packs, distribution & pédagogie — Axe E**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **E2-T1** | 2026-10-04 | Rapport de modlist exportable (Markdown/HTML) depuis l'onglet Santé de Diagnostic |
| **E2-T2** | 2026-10-02 | `GUIDE.md` : coexistence des gestionnaires, `X` / `.X`, désinstallation propre |
| **E2-T4** | 2026-10-09 | Guide de premier lancement en huit étapes (dossier du jeu, dossier des mods scanné, SMAPI, clé API Nexus, IA locale, mods principaux et outils), rejouable depuis les Réglages ; v1.61.0. Vérifié à l'écran par l'auteur le 2026-10-10 |

**Expérience utilisateur : navigation & accessibilité — Axe I · en veille**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **I-T1** | 2026-09-09 | ⌘1…⌘9 + menu « Aller » sur `SidebarOrder` (Core, source unique) ; la navigation au focus reste ouverte en **I-T6** |
| **I-T2** | 2026-09-09 | Palette ⌘K : navigue seulement (jamais d'écriture), recherche sous-séquence sans accents, 4,5 ms par frappe (`CommandPaletteSearch`, 18 tests) |
| **I-T18** | 2026-10-02 | Audit UX : en-tête commun et cartes sur toutes les pages (`PageChrome`), fiche en six onglets avec relevé Santé (`ModHealthChecklist`), Alertes en onglets, astérisques des descriptions 103 → 8 ; v1.53.0 |
| **I-T19** | 2026-10-02 | En-tête des Mises à jour : un zéro jamais vérifié ou avec des mods sans verdict ne disait pas d'où il venait ; `UpdateCheckVerdict` (Core) + âge de la dernière passe complète |
| **I-T20** | 2026-10-07 | Multi-sélection dans la liste : clic, ⌘clic, ⇧clic, ⇧↑↓, ⌘A, Échap, Espace ; bandeau dès deux mods, même chemin que « Tout » (`ModListSelection`) |
| **I-T21** | 2026-10-14 | Corbeille d'une multi-sélection (dépendants actifs nommés, sonde et SMAPI refusés, garde jeu ouvert) et groupes pliables à soi (`mod_groups.json`, « Regrouper par : Aucun / Mes groupes / Catégorie », tout activer d'un groupe) ; validé à l'écran le 2026-10-15 |
| **I-T22** | 2026-10-14 | Audit UX de l'onglet Performances en quatre lots : une ligne d'état, bloc « Mesurer », outils tiers repliés si absents, une seule conclusion, motifs de grisage avant le clic, entrées depuis liste/fiche/palette/Santé (`NavigationStore.openPerformance`) ; validé à l'écran |
| **I-T23** | 2026-10-15 | Plan de raccourcis : conflits déplacés vers des touches libres par famille (lettres action, chiffres info, F rares), deux modes, décochage, famille corrigée gardée (`KeybindFamilyStore`), sauvegarde avant écriture et annulation, bandeau après bascule de profil (`KeybindPlanner`) ; validé à l'écran |
| **I-T24** | 2026-10-15 | Aide intégrée : guide utilisateur FR/EN dans une fenêtre (sommaire, recherche sur le texte rendu, liens internes), bouton « ? » vers la section de la page, menu Aide ⌘?, palette ⌘K ; sections repérées par marqueur, parité contrôlée au build (`HelpGuide`, `HelpTopic`) ; validé à l'écran |
| **I-T25** | 2026-10-16 | Audit UX, lot L0 (sûreté) : supprimer une sauvegarde d'installation ou de configuration passe par la Corbeille du Mac (c'était définitif), garde « seule copie » de l'Entretien à la confirmation ; page des sauvegardes sans « 0 » avant sa lecture ; confirmation de « Désinstaller » SMAPI ; lien Markdown des Réglages rendu |
| **I-T26** | 2026-10-16 | Audit UX, lot L1 : extractions imposées par les plafonds (`ProfileRow`, `NexusUpdateRow`, `ModBulkToggleMenu`, pieds de la barre latérale, composants des Alertes ; 45 → 42 fichiers trop gros) ; E1 (barre de la liste à 821 pt sans chevauchement, vérifié à l'écran) ; N-00 (`NavigationHistory` en Core, 8 tests : le ✕ d'une fiche ouverte par un saut ramène à l'origine, Retour/Avancer au menu Aller) ; décodage tolérant d'`ActivationHistory` |
| **I-T27** | 2026-10-16 | Audit UX, lot L2 (navigation) : règle d'arrivée unique `DetailArrival` (Core, 5 tests) — chaque porte ouvre la fiche sur l'onglet utile, problème de dépendance → Dépendances ; pager qui garde l'onglet ; `.jumpToMod` ouvre la fiche si le mod est unique ; menus Jeu (⌘R, ⇧⌘U) et Fichier (⌘O) ; « Fermer » (⎋) de l'éditeur de config ; nom d'une ligne de Mises à jour → fiche ; collision de raccourcis → le réglage, et le saut à la clé défile enfin |
| **I-T28** | 2026-10-17 | Audit UX, lot L3 (regroupements) : « À finir » des Traductions FR (R3), versions de config dans l'éditeur (R8), Alertes ↔ Santé avec l'âge du journal et un seul compte (R2), `NexusAccessNote` pour la clé manquante et garde Premium (R7), colonne Configs → feuille du profil qui compare (R4), geste qui satisfait une dépendance sur l'encart (R9), « Opération interrompue » sur l'Accueil et « Revenir » gardé pendant une recherche ou un benchmark (R5) |
| **I-T29** | 2026-10-17 | Audit UX, lot L4 (fonctionnalités) : voir un profil sans l'activer (P5-1), messages de traduction qui mènent aux Réglages (N-11), dépôt d'archive sur la fenêtre (P5-5a), mises à jour des mods en pause repliées (P5-6a), écarter un faux résultat FR (P5-4), badge Traductions FR (P5-10), « Réactiver ces mods » depuis une partie (P5-8), pastilles d'état anormal d'un profil (P5-9), lignes de diagnostic qui conduisent (N-09) |
| **I-T30** | 2026-10-17 | Audit UX, lot L5 (écrans) : éditeur de traduction à un seul ascenseur (E6), « À régler » dans l'onglet Dépendances (E7), Entretien en un geste et barre en accent (E11 + C2b), phrase de rétention unique et renvois Entretien ↔ Sauvegardes (suite de R1), bande de fiche (E3), résultats FR (E12), compte du zip des parties (E13), pluriels (E8), noms VoiceOver (E9b–e), teintes de sens (C2a, C2c), ligne de mod étroite (E2) |
| **I-T31** | 2026-10-18 | Audit UX, lot L6 (décisions de l'auteur) : journal relu à la fermeture du jeu, mises à jour actives, garde des configs, liens natifs, packs, dépôt sur le Dock, gestes de palette et profils, page des parties, Accueil sans rescan systématique ; N-10 clôt le lot avec Diagnostic en ⌘9, Réglages épinglé, navigation complète et libellés courts |
| **I-T32a** | 2026-10-18 | Fondations visuelles : surfaces neutres dynamiques testées en clair/sombre, cartes communes et cartes de mods mieux détachées ; titres natif + contenu conservés en double par décision de l'auteur après essai à l'écran |
| **I-T36** | 2026-11-02 | L'accueil propose la mise à jour de la sonde dès que l'app en livre une plus récente (`HomeProbeUpdateNotice`) |
| **I-T35** | 2026-11-02 | Signaler un bug sur GitHub depuis le menu Aide ou la coccinelle de la barre latérale (`BugReportLink`, formulaire `bug_app.yml`) |
| **I-T33** | 2026-10-18 | Barre latérale fluide sur Mises à jour et Entretien : sections et rangées Nexus hors écran rendues paresseuses, sans déplacer leurs états ; build, suite complète et vérification écran verts |
| **I-T32b** | 2026-10-19 | Densité et adaptation : Diagnostic à un seul défilement, mods en pause lisibles, rangées de Mises à jour, Diff, éditeur de traduction, fiche mod, chronologie, inventaire, Entretien, corbeille et quarantaine repliées en fenêtre étroite ; liste vide qui nomme son filtre ; textes tronqués avec infobulle (`truncatedHelp`) ; validé à l'écran |
| **I-T32c** | 2026-10-19 | Identité maîtrisée : repli de `HeroHeader` sans image, lexique français unifié (vouvoiement, « en pause », « partie » contre « sauvegarde ») ; bandeau d'accueil et slogan conservés par décision de l'auteur ; lot I-T32 validé à l'écran, I-T32 clos |

**10.3 Veille RimManager — actions livrées**

| Item | Livré | Ce qui était en cause |
|---|---|---|
| **R1** | 2026-10-08 | Clos sans objet : couleurs de catégorie = constantes du code, rien de persisté, aucun thème |
| **R2** | 2026-09-06 | Écriture atomique + apply guard pour l'application de profil : garde jeu (refus net), journal write-ahead, reprise au lancement ; le « backup timestamped » de RimManager écarté — récit en archive §4 |
| **R3** | 2026-09-07 | Snooze d'updates Nexus : 1 semaine / prochaine version du mod / prochaine version de Stardew ; expire seul, retire de la liste « updates » sans masquer |
| **R5** | 2026-10-09 | Revenir à l'état actif/en pause d'avant un geste de masse (« Tout activer », sélection, profil) : instantanés 30 j, épinglables, retour par dossier sous les mêmes portes |
