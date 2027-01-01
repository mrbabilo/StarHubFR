# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

The SMAPI diagnostics owe a lot to [SMAPILogDoctor.py](https://github.com/ZeroXPatch/Projects-for-Nexus-Mod/blob/main/SMAPILogDoctor.py)
by ZeroXPatch (the idea of a player-facing SMAPI log doctor), to SMAPI's own
[log parser](https://smapi.io/log/), and to the [SMAPI sources](https://github.com/pathoschild/SMAPI)
where the exact log format was verified.

## [Unreleased]

### Added

- Save editor: item quality (normal, silver, gold, iridium) shown and editable for objects in the backpack and in chests.
- Save editor: preserved items (jams, wines, dried herbs) can now be edited like other objects and show their tinted icon; a line announces that mod items are loading.
- Save editor: weapons, tools, hats, boots, shirts, pants and furniture now show their game icon (read-only, as before).
- Save editor: silver, gold and iridium items show a quality star on their icon.
- Save editor: rings, torches, smoked fish, and the hats, boots and furniture added by Content Patcher mods now show their icon; dyed shirts and pants show their colour.
- Save editor: the backpack and editable chests are shown as a grid of item slots; the selected slot is edited below the grid.
- Save editor: an empty slot can receive a new item picked from the game's and mods' items (search by name or ID, categories, Mods filter, quantity, quality). Objects and craftables only; flavored items such as jams and wines are not offered yet.
- Save editor: a Sort button arranges the backpack or a chest in the game's order, without ever merging stacks or changing quantities.

### Fixed

- Save editor: icons of mod items no longer stay missing when the editor is opened before the mod list has finished loading.
- Leaving a save with unsaved changes (another sidebar page, Back or Forward) now asks before discarding them; it used to drop them silently.

### Changed

- Save editor: mod items and icons are now cached for all mods and kept between launches; only a mod whose version or files (included files too) changed is read again, and the cache fills in the background as soon as the mod list is loaded, so opening a save no longer waits about a minute.
- Save editor: item icons are kept between launches and prepared in the background before the backpack and chests are shown; a game or mod update redraws only the icons of the sheets that changed.
- Performance overlap warnings: UltraSmooth and Stardropium now share 23 patched methods instead of 21 (crafting ingredient check and collision test), measured on UltraSmooth 2.9.23, Radiance 2.5.2 and Stardropium 0.4.0.
- Profiles, quarantine, recoverable files, config backups and install backups are now native sortable macOS tables, with context menus and double-click actions (contributed by JordanQD, #10).
- The mod config editor and the save editor now use grouped macOS forms (contributed by JordanQD, #11).
- A profile anomaly is shown as a warning icon with its explanation; clicking it opens a menu naming the fix instead of applying it straight away.

## [1.75.0] - 2026-12-27

### Added

- Mods list: one continuous list instead of 12-mod pages, loaded as you scroll (590 MB on a 1,157-mod folder, against 640 MB paged). Section headers stay pinned at the top while scrolling.

- Mods list, grouped view: a “Jump to…” menu at the bottom of the list goes straight to a category or group, and “Collapse all” / “Expand all” fold every section at once.

- Save editor: items added by Content Patcher mods now show their icon and their name (from the mod's translation) in the bag and chests; game items show first, mod items follow once the Mods folder is read.

- Save editor: items in the backpack and chests show their in-game icon
  (vanilla sheets).

- **Game item names in the save editor's bag and chests (B4)**: items now
  show the name the game itself displays, in the game's language (read from
  the installed game's files, `startup_preferences` language, else the app's) —
  “Panais” instead of “Parsnip”. Placed big objects are looked up in their own
  table (a stored Chest is not the Tuna). Weapons, tools and mod items keep
  the save's name; if the game folder can't be found or read, one line above
  the bag says so. Display only: names are never written into the save.

- **Chest contents in the save editor (A4)**: the save page's Chests segment
  lists placed chests, fridges, building chests and the Junimo inventory by
  location; quantities can be changed and slots emptied, saved with the
  farmer sheet and the bag by the single “Save changes (n)” button — one
  write, one backup, refused if the save changed since it was opened. Mod
  inventories, mod buildings' chests and chests pointing at a shared
  inventory (placed Junimo chests) stay read-only.

- **Farmer's current stats and skills in the save editor (B6-T3)**: current
  health and stamina (capped at their maximum) and the six skills —
  edit the experience points, the level follows the game's thresholds and a
  level gained this way offers its profession at bedtime, as in play. A modded
  level above 10 is kept.

- **Saves kept by PureBinarySave can be edited (B6-T2)**: when the real save
  sits in the mod's `.bin` — the XML reduced to a placeholder at bedtime, or
  older than the `.bin` — the editor now reads the `.bin`, writes the edited
  save back as a full XML and moves the `.bin` files to the Trash; the mod
  rebuilds its binary from the XML at next launch. The load screen's
  `SaveGameInfo` is restored from its own `.bin` when needed, and the write
  is refused if it could not be. The Saves page shows that same version. The
  app never writes a `.bin`; an unreadable one still blocks editing (X138).

- **Duplicate guard before overwriting a translation (C7-T2)**: installing a
  French translation for a mod that already carries one now asks
  Replace/Keep first, naming what exists — the app-installed translation,
  a declared external translation pack (Replacing also pauses that pack,
  reversible), and parc packs also targeting the same mod (informational).
  Same-identity installs (updates) stay silent, as do ghosts whose files a
  mod update already wiped. Keep writes nothing.

- **Link proposals for translations installed as mods (C7-T1)**: when a pack
  that looks like a French translation (name marker, French values, strong
  key-set overlap with another installed mod) arrives or sits on the parc
  without a declared link, the app proposes the host — from the pack's
  detail page and through a discreet counter in FR Translations. Confirming
  creates the registry declaration; **nothing is written to the mods**, and
  dismissals are remembered per pack (a modified or reinstalled pack becomes
  proposable again). Packs without a Nexus identity link **without version
  tracking** (the registry accepts an id-less declaration carrying the pack
  folder), and the card says so before the click.

### Fixed

- Mods list, grouped by category: collapsing a category near the end of the list now works — the page used to jump back before the collapsed header could be seen.
- The version of a mod whose `manifest.json` contains a banner comment (`//****`) is read again after a Nexus update: such a line used to hide the `Version` field.
- **The save editor no longer loses half of your edits**: the farmer sheet
  and the backpack had two separate Save buttons, and saving one dropped
  what was typed in the other; closing the editor dropped everything
  silently. There is now one "Save Changes (n)" button (⌘S), enabled only
  when something changed, writing sheet and backpack together with a single
  backup; closing with unsaved changes asks first.

- **Saving the inventory or the farmer sheet never overwrites newer progress
  (B6-T1)**: the save is now read once into a tree and written in one go, and the write is
  refused — nothing touched, not even the backup — when the file changed on
  disk since the inventory was shown (SHA-256 of the bytes, checked again
  right before the replacement). Before, a game autosave between opening the
  editor and clicking Save was silently reverted. Confirming "overwrite
  anyway" still works when the save changed since opening; while Stardew
  Valley is running the write is refused outright (no overwrite option), each
  refusal with its own message, and the editor now stays open so nothing
  typed is lost.

- **Editing a save's inventory no longer erases quest text (X157)**: the
  save was re-parsed in a "tidy" mode that silently dropped every element
  whose name starts with an underscore — on a real 37 MB save, the title,
  description and objective of all 33 quests in the journal, plus two map
  fields — and squeezed whitespace inside texts such as letters. The file
  is now read and written as-is, and no longer re-indented (it grew from
  36 to 90 MB). Saves edited before this fix keep their pre-edit backup
  next to them.

- **An edited save shows its new name on the game's load screen (X158)**:
  the editor only wrote the main save file, while the load screen reads
  `SaveGameInfo` — the farmer's name, farm name and money stayed old there
  until the game saved again. Every field the editor changes (except golden
  walnuts, which belong to the farm) is now copied into `SaveGameInfo` too,
  keeping its byte-order mark.

## [1.74.1] - 2026-11-12

### Fixed

- **UltraSmooth retrouve ses réglages après une mesure, même si SMAPI a réécrit sa config.** SMAPI réécrit le `config.json` d'UltraSmooth à chaque lancement du jeu : il retire les commentaires, remet les réglages dans son ordre et ajoute ceux qui manquent. L'app prenait ce fichier réécrit pour une modification faite pendant la mesure : elle ne rétablissait pas l'original, signalait à tort un changement, et les deux options restaient coupées. Elle compare désormais les réglages eux-mêmes, et ne laisse le fichier tel quel que si vous avez vraiment changé un réglage pendant la partie.
- **Les incompatibilités déclarées par un mod sont lues d'une seule façon.** Les Alertes et les fiches des mods s'appuyaient sur deux lectures différentes du journal SMAPI : une même ligne pouvait apparaître dans les Alertes sans jamais être signalée sur les fiches. Il n'en reste qu'une, et seules les vraies erreurs comptent ; un simple avertissement ne déclare plus d'incompatibilité. Au passage, le journal n'est plus lu deux fois.

## [1.74.0] - 2026-11-11

### Added

- **Les téléchargements Nexus sont vérifiés avant l'installation.** L'archive reçue est comparée à l'empreinte que Nexus publie pour ce fichier : un téléchargement incomplet ou altéré est jeté au lieu d'être installé, et l'app vous invite à le relancer. Les fichiers anciens, pour lesquels Nexus ne publie pas d'empreinte, s'installent comme avant.
- **L'installation prévient quand une archive est trop ancienne pour vos mods.** Quand un mod actif exige d'un autre mod une version plus récente que celle de l'archive, la feuille d'installation le signale avant que SMAPI ne refuse ce mod au lancement, et propose de chercher la bonne version sur Nexus. Le cas se présente surtout avec un mod repris par un autre auteur sous le même identifiant : StardewUI, par exemple, dont la page d'origine s'arrête à la 0.6.1 alors que plusieurs mods réclament la version reprise.
- **Les incompatibilités déclarées par un mod se voient.** Quand un mod refuse de se charger en présence d'un autre (« Incompatible Mod Detected » dans le journal SMAPI), « Alertes système » affiche la ligne avec les deux mods concernés, et chacun ouvre sa fiche ; la paire est aussi déclarée comme incompatibilité sur les fiches, avec le message du journal pour preuve. Une paire que vous avez vous-même écartée n'est jamais réécrite.

### Changed

- **Les mesures de la sonde règlent UltraSmooth elles-mêmes.** Deux options d'UltraSmooth lui font traiter à son rythme le changement d'heure et les lieux hors écran, ce qui fausse ce que la sonde attribue à chaque mod. Pendant une mesure guidée, pilotée ou une série de benchmark, l'app les coupe et remet la config d'origine à la sortie du jeu, même après un plantage. Elle ne touche à rien si les options expérimentales d'UltraSmooth sont actives, et ne réécrit pas sa config si elle a été modifiée pendant la mesure : dans les deux cas, elle le dit.

### Fixed

- **Les erreurs d'UltraSmooth ne passent plus inaperçues.** Depuis sa version 2.8.0, UltraSmooth rattrape certaines de ses erreurs et ne les écrit qu'une fois, parmi les lignes de détail du journal SMAPI. L'app les ignorait : elles manquaient aux Alertes, à l'historique d'erreurs du mod et à son badge dans la liste, et pouvaient même être retirées du journal affiché. Elles comptent désormais comme des erreurs, et les Journaux expliquent sous chacune pourquoi son niveau n'est pas celui du fichier brut.
- **« Nettoyer les anciens fichiers » signale ce que Nexus ne fournit plus.** Nexus ne fournit plus le contenu de ses fichiers les plus anciens. Le nettoyage proposait alors une liste plus courte sans prévenir, et pouvait affirmer qu'une version n'existait pas sur Nexus. Il le dit désormais, et retrouvera seul ces fichiers si Nexus les fournit de nouveau.

## [1.73.1] - 2026-11-05

### Fixed

- **« Restaurer (n) » ne compte plus que les éléments réellement restaurés.** Les cases cochées puis masquées par la recherche, ou sans config à restaurer, faussaient le nombre et pouvaient laisser le bouton actif pour rien.
- **Vous pouvez déposer un `.rar` sur l'icône du Dock sans app tierce.** macOS ne connaît pas ce format : l'app le déclare désormais elle-même, au lieu de compter sur une app comme The Unarchiver ou VLC.
- **⌘O fonctionne depuis la fiche d'un mod et l'éditeur de config.** Rien ne se passait, puis la feuille d'installation s'ouvrait toute seule à la fermeture de la fiche.
- **Le bruit affiché en fin de mesure correspond à ce qui décide de la stabilité.** Le bandeau donnait celui des trames, qui saute d'un palier de synchronisation à l'autre : une mesure stable pouvait afficher 50 %.
- **Sauvegardes de configuration : message corrigé quand la recherche ne trouve rien.** La page annonçait qu'il n'y avait aucune sauvegarde, alors qu'elles étaient seulement écartées par la recherche.
- **Une mesure guidée est de nouveau refusée en écran partagé.** La sonde 0.9.37 le vérifie partie chargée : avant, elle ne regardait qu'au lancement du jeu, trop tôt pour le voir.
- **La mesure « après » propose désormais la partie de la mesure « avant ».** La feuille présélectionnait le premier fermier de la liste : sans y prendre garde, on comparait deux fermes différentes, et rien ne le signalait.
- **Revenir à l'écran titre pendant une mesure guidée ne relance plus la partie toute seule.** Environ une minute plus tard, la sauvegarde choisie se rechargeait, même si vous parcouriez le menu de chargement. Le plan reste disponible et la mesure repart quand vous chargez vous-même une partie ; pour une mesure pilotée, le jeu vous amène alors au bon endroit. La correction arrive avec la sonde 0.9.37.
- **Le journal SMAPI ne se remplit plus quand la sauvegarde d'une mesure guidée est introuvable.** Si la partie avait été renommée ou supprimée, la sonde recommençait à chaque image et ajoutait une soixantaine de lignes par seconde. Elle n'essaie plus qu'une fois.
- **L'aide des mini-stats est corrigée.** Dans le menu de configuration du jeu, elle les plaçait en haut à droite et annonçait un effet au prochain lancement, alors qu'elles s'affichent en haut à gauche dès l'enregistrement.
- **Renommer le dossier d'un mod ne fait plus oublier vos choix.** La famille de touches corrigée, les résultats de traduction écartés et les verdicts sur les conflits suivent désormais le mod.
- **Rouvrir la fenêtre principale n'interrompt plus une mesure en cours.** Une mesure guidée s'arrêtait comme après un plantage, et un benchmark pouvait perdre son plan et laisser le parc verrouillé à la fin de la série.
- **Un conflit prévu entre deux mods actifs apparaît désormais tout de suite dans le badge et sur l'accueil.** Après la mise à jour d'un mod, l'alerte pouvait n'arriver qu'à l'action suivante, alors que la page des conflits l'affichait déjà.

## [1.73.0] - 2026-11-05

### Added

- **L'éditeur tient compte des valeurs par défaut des mods C#.** Un réglage modifié s'accompagne du badge « Modifié » et d'un bouton qui rétablit sa valeur d'origine, comme pour les packs de contenu. Il faut pour cela la sonde 0.9.33, une partie chargée et un mod inscrit à GMCM ou à Modern Config Menu.
- **Une alerte quand le fichier `.bin` de PureBinarySave est en retard sur la partie.** Comme le mod charge ce fichier dès qu'il existe, les jours joués sans lui seraient perdus au prochain chargement. L'alerte indique les parties concernées et le retard en jours de jeu, et un bouton permet de mettre ces fichiers à la Corbeille. Elle est critique si le mod est actif, et devient un simple avertissement s'il est en pause.

### Changed

- **Le catalogue des recouvrements est à jour pour UltraSmooth 2.7.6.** Les nouveaux patches de ce mod ne recoupent aucun autre mod de performance : les paires restent les mêmes.

### Fixed

- **Les options de la sonde apparaissent enfin dans le menu de configuration du jeu.** À cause d'une erreur sur l'API de GMCM, la sonde abandonnait sans rien signaler, et ses trois réglages n'y ont jamais figuré. La correction arrive avec la sonde 0.9.34.
- **Une mise à jour déjà installée n'est plus proposée à nouveau quand la page Nexus et le mod n'ont pas la même numérotation.** Taum's Inventory Hotkeys, par exemple, indique 1.0.3 dans son manifeste et « 9 » sur sa page : l'app proposait sans cesse le fichier déjà installé. Elle le reconnaît désormais grâce au journal du mod, y compris pour les installations passées.
- **Avec PureBinarySave, quand l'app refuse de modifier une partie, elle en donne désormais la raison**, au lieu d'un message d'échec générique.
- **La page Parties ne montre plus un fermier « Unknown » juste après le coucher.** Tant que PureBinarySave n'a pas recopié la partie, l'app la lit dans son fichier `.bin`.
- **Retirer les mods absents d'une partie ne ramène plus en arrière une partie gardée par PureBinarySave.** Si le `.bin` est plus récent que la partie, l'app refuse l'opération au lieu de le mettre à la Corbeille.
- **Une copie de partie ne reprend plus les fichiers `.bin` de l'original**, devenus inutiles.
- **L'éditeur affiche désormais le nom et l'aide des raccourcis à plusieurs touches inscrits à Modern Config Menu.** La sonde n'en lisait que la première touche : la valeur ne correspondait plus à `config.json`, et l'app ignorait le réglage. Il faut la sonde 0.9.32 ; chargez une partie une fois pour que les textes apparaissent.

## [1.72.0] - 2026-11-03

### Added

- **L'éditeur de configuration reprend la présentation du menu du jeu** (GMCM ou Modern Config Menu) : mêmes sections, même ordre, l'aide sous chaque réglage ; ce que le menu ne montre pas reste à la fin. L'app garde la dernière description de chaque mod : un mod en pause, ou absent de la dernière partie chargée, garde ses libellés et sa présentation.
- **L'accueil propose la mise à jour de la sonde** dès que l'app en contient une version plus récente que celle du dossier Mods, avec la même confirmation que l'onglet Performances.
- **Signaler un bug sur GitHub depuis l'app** (menu Aide, ou le bouton coccinelle en bas de la barre latérale, à côté des Réglages, du journal et des raccourcis). Le formulaire de bug du dépôt s'ouvre dans le navigateur, avec la version de StarHubFR, celle de macOS et le processeur déjà remplis. Rien d'autre n'est envoyé : vous relisez le formulaire avant de l'envoyer.
- **Les boutons de Taum's Inventory Hotkeys ne passent plus pour des conflits.** Ses boutons rejouent les raccourcis d'autres mods : l'analyse des raccourcis les exclut des collisions et l'indique en pied de page. Elle signale aussi un bouton qui ne déclenche plus rien, parce qu'aucun mod actif n'utilise sa touche. Ses propres commandes, lues seulement sur ses boutons de l'inventaire, ne sont plus en conflit avec les contrôles du jeu.
- **Les clés d'API et mots de passe sont masqués dans l'éditeur de configuration.** Keybind Sheet, par exemple, garde ses clés de traduction en clair dans son `config.json`. Elles restent visibles dans l'onglet JSON brut.

### Fixed

- **L'éditeur de configuration affiche le nom et l'aide des réglages de PureBinarySave, d'UltraSmooth et de la sonde.** Quand Modern Config Menu est installé, PureBinarySave et UltraSmooth y déclarent leurs réglages plutôt que dans GMCM, et la sonde ne lisait que GMCM : l'éditeur ne montrait que leurs noms de champs. La sonde 0.9.31 lit les deux menus. Ses propres réglages avaient bien leurs textes, en français comme en anglais, mais sous des noms qui ne correspondaient pas à ceux de son `config.json`. Mettez la sonde à jour (depuis l'accueil ou l'onglet Performances), puis chargez une partie une fois : les textes sont ceux que les mods déclarent en jeu, en anglais pour PureBinarySave et UltraSmooth.
- **Le catalogue des recouvrements est à jour pour UltraSmooth 2.7.2 et Radiance 2.4.5.** Radiance patche désormais l'éclairage des lampes et des fenêtres, déjà patché par UltraSmooth et Stardropium : deux méthodes de plus dans sa paire avec UltraSmooth, une dans celle avec Stardropium. PureBinarySave, le nouveau mod de sauvegarde de l'auteur d'UltraSmooth, n'entre dans aucune paire.
- **Les modifications de l'app ne se perdent plus quand PureBinarySave est actif.** Ce mod charge sa copie `.bin` de la partie dès qu'elle existe, sans regarder le fichier que l'app venait de modifier. Après une modification de l'app (éditeur de partie, inventaire, retrait des mods absents, copie de partie), les fichiers `.bin` de la partie partent à la Corbeille, et le mod les recrée depuis la partie modifiée. L'app refuse de modifier une partie dont la seule copie complète est le `.bin`.
- **Une alerte critique quand PureBinarySave, avant sa version 1.0.8, tourne sans SpaceCore.** Dans cette configuration, sur Mac, on a constaté que le mod ne mettait jamais à jour son `.bin` : chaque chargement ramenait la partie au jour où il l'avait convertie. L'auteur l'a corrigé en 1.0.8 : à partir de cette version, l'alerte ne s'affiche plus.
- **Toutes les erreurs répétées sont de nouveau comptées avec UltraSmooth.** UltraSmooth remplace dans le journal SMAPI les lignes identiques au-delà de cinq par une ligne de résumé : l'app la lisait comme une entrée à part, imputée à un mod « Optimizer », et ne comptait l'erreur que cinq fois. Les répétitions annoncées par ce résumé sont désormais ajoutées à l'erreur qu'il cite.
- **La sonde signale UltraSmooth comme incompatible avec ses mesures.** Son étalement du changement d'heure, actif par défaut, appelle lui-même les mods à la place de SMAPI : la sonde ne les chronomètre plus, et leur coût passe au compte d'UltraSmooth. L'alerte conseille de désactiver cette option pendant les mesures, et peut être écartée comme n'importe quelle paire.
- **L'app prévient quand vous restaurez des configurations pendant que le jeu tourne.** Un mod chargé réécrit son `config.json` au prochain enregistrement de ses réglages, ce qui annule la restauration. La confirmation indique désormais les mods actifs concernés, comme dans l'éditeur de configuration.

## [1.71.1] - 2026-10-19

### Fixed

- **Le catalogue des recouvrements est à jour pour UltraSmooth 2.6.2, Stardropium 0.3.0 et Radiance 2.3.4.** L'ancien relevé laissait de côté les méthodes que ces mods trouvent par leur nom ou en parcourant les types du jeu : Stardropium et UltraSmooth en partagent vingt, dont deux sur l'écriture de la partie.

## [1.71.0] - 2026-10-19

### Added

- **Installer en déposant une archive sur l'icône du Dock**, même quand l'app est fermée : la feuille d'installation s'ouvre avec cette archive, comme pour un dépôt sur la fenêtre. StarHubFR ne devient pas pour autant l'app par défaut des fichiers `.zip`, `.7z` et `.rar`.
- **Sauvegardes de configuration : avant la suppression, l'app signale ce qui serait perdu.** Si la sauvegarde est la dernière copie de certains fichiers, absents du dossier Mods, la confirmation les nomme, comme pour les sauvegardes d'installation.

### Changed

- **Meilleure prise en charge de VoiceOver et du clavier.** VoiceOver annonce désormais le rôle des sélecteurs à onglets et des boutons à icône seule, et Échap ferme six fenêtres impossibles à quitter au clavier.
- **Un vocabulaire français unifié.** L'app vouvoie partout, emploie « en pause » pour un mod que le jeu ne charge pas, et réserve « sauvegarde » aux copies : une partie du jeu s'appelle désormais une partie, page Parties comprise.
- **Fiches sans illustration plus lisibles.** Sans image, ou si elle ne se charge pas, la fiche d'un mod affiche un fond coloré au lieu d'une bande grise vide.
- **Les dernières rangées denses restent lisibles en fenêtre étroite.** Les actions des fichiers récupérables, des traductions et des mises à jour écartées ou en veille sont repliées. Dans toute l'app, le survol affiche en entier un nom, un chemin ou un message coupé.
- **Filtres de mods et carte Sonde plus clairs.** Une liste vide indique désormais le filtre en cause et permet de réinitialiser le cadrage ; dans Performances, une action Sonde n'est plus répétée dans deux cartes.
- **Entretien et quarantaine plus souples en fenêtre étroite.** Dans les archives Nexus, les événements de corbeille et les éléments à examiner, les actions sont repliées sans écraser les noms, dates ni chemins ; les résumés de quarantaine restent entiers.
- **Fiche mod et sauvegardes plus lisibles en fenêtre étroite.** Les métadonnées d'un mod, les cartes d'historique et les lignes d'inventaire se réorganisent sans tasser leurs libellés ni couper les noms d'objets.
- **Diff et éditeur de traduction plus souples en fenêtre étroite.** Filtres, actions, marques du jeu et termes du glossaire passent proprement à la ligne ; recherche et validation gardent leur place sans tronquer les libellés.
- **Diagnostic, mods en pause et mises à jour restent lisibles en fenêtre étroite.** La Santé défile désormais avec le reste de sa page, les lignes en pause ne sont plus entièrement estompées, et les actions d'une mise à jour passent sous son nom quand la largeur manque.
- **Barre latérale plus fluide sur Mises à jour et Entretien.** L'app ne remesure plus leurs longues listes hors écran à chaque image de l'animation ; défilement, replis et réglages restent inchangés.
- **Une identité visuelle plus nette, en clair comme en sombre.** Les cartes adoptent des fonds neutres, celles des mods se détachent mieux, et la Quarantaine garde son repère violet.
- **Navigation plus compacte et complète.** Diagnostic vient désormais après Alertes, avec le raccourci ⌘9 ; Réglages reste épinglé au pied de la barre latérale. Les libellés longs ont une version courte dans la barre, le menu Aller affiche les 14 destinations et la palette les trouve sous les deux noms. Le badge Alertes devient rouge dès qu'une alerte est critique.
- **Accueil : « À régler » et « Récemment installés » sous les tuiles.** Les cinq alertes les plus graves y figurent, et un clic conduit à l'endroit où les régler ; un clic sur l'un des cinq derniers mods installés ouvre sa fiche sur l'Aperçu.
- **Parties : une page par partie, en trois segments.** Détails pour modifier la partie, Mods pour voir ce qu'elle doit aux mods (en pause ou disparus) et Historique pour ses sauvegardes de secours. Une modification en cours est conservée quand vous passez d'un segment à l'autre.
- **Parties : un seul menu d'actions par partie.** Le menu « … » de la rangée et le clic droit, sur la rangée comme sur la carte, proposent la même liste dans le même ordre : Modifier, Historique, Dupliquer, Ouvrir le dossier, Supprimer.
- **Palette (⌘K) : trois actions et l'accès direct aux parties.** Vous pouvez y saisir « Vérifier les mises à jour », « Installer des mods… » ou « Lancer le jeu » comme un nom de page ; une saisie courte ouvre toujours d'abord le mod correspondant. ↩ sur une partie ouvre sa page.
- **Palette (⌘K) : ↩ sur un profil affiche son aperçu** sans rien activer ; ⌘↩ l'active. Le rappel figure sous le nom du profil.
- **Mise à jour des mods : le badge ne compte que les mods actifs.** La tuile de l'Accueil aussi ; l'en-tête de la page indique « 1 mise à jour en attente · 5 en pause ».
- **Alertes et Santé à jour dès la fermeture du jeu**, quelle que soit la page affichée : l'app relit le journal SMAPI sans attendre le retour à l'Accueil.
- **Un seul style de lien dans toute l'app**, le lien natif de macOS.
- **Packs : le chevron est un vrai bouton**, utilisable au clavier et avec VoiceOver ; un clic sur la ligne déplie toujours le pack.

### Fixed

- **Fiche d'un mod : l'indicateur de chargement ne tourne plus sans fin** quand Nexus renvoie autre chose qu'une image ; la fiche affiche alors son fond de repli.
- **Fiche d'une partie : les segments Mods et Historique répondent de nouveau.** Le contenu actif passe au-dessus de l'éditeur conservé en mémoire, sans perdre les modifications en cours.
- **Lot ZIP de traduction : la recherche filtre vraiment la liste.** Lignes, compteur et sélection portent désormais sur les mêmes résultats ; effacer le champ réaffiche tous les mods.
- **Accueil : plus de rescan complet à chaque passage.** L'app relisait les 966 mods, les parties et Steam à chaque retour sur l'Accueil (13 s de calcul) ; elle ne le fait plus que si le dossier Mods ou Saves a changé. « Actualiser la liste des mods » (⇧⌘R, menu Fichier) le relance à la demande.
- **Parties : des pluriels justes.** Le segment Mods affiche « 1 objet » et « 1 lieu », l'Historique « Il y a 1 minute » et « 1 sauvegarde », au lieu de « 1 objets » ou « sauvegarde(s) ».
- **Page d'une partie : le nom du fermier se lit sans gêne.** L'illustration du bandeau, qui contient le titre « StarHubFR », est floutée. Le lien vers l'historique, qui faisait double emploi avec le segment, disparaît.

## [1.70.0] - 2026-10-17

### Changed

- **Gestion des mods en fenêtre étroite : des lignes plus serrées.** Sous ~640 pt de liste, catégorie, auteur et version prennent leur largeur naturelle ; la bande ne garde que poids, FR et attributs, les dates et les langues passent à l'infobulle. Au large, les colonnes restent alignées.
- **VoiceOver nomme les boutons à icône seule** (fermer l'éditeur de partie, note, corbeilles, épingle, annuler un téléchargement, menus ⋯) ; les chevrons des parties et des sauvegardes de mods disent s'ils déplient. Journal groupé : ✕ 3 et ⚠ 2 au lieu d'un point de couleur seul.
- **Des teintes qui disent le bon sens.** Les groupes de Sauvegardes des mods passent du rose à l'accent, la Quarantaine vide au violet de la page au lieu du vert, la section Nexus des Réglages au bleu au lieu de l'orange.
- **Des pluriels justes, plus de « (s) ».** Un pack affiche « 1 mod » (et non « 1 mods », en anglais) ; les en-têtes disent « 10 problèmes · 1 critique », « 1 profil », « 1 mise à jour en attente ».
- **Fiche d'un mod : la bande chiffrée lisible.** Date sur deux lignes au lieu d'être tronquée, « 226 442 » approbations avec séparateur ; sur un composant de pack, les colonnes vides cèdent leur place au lieu d'aligner des tirets.
- **Traductions FR : deux résultats voisins se distinguent.** Titres sur deux lignes, coupés à la fin ; le menu ⋯ n'est plus rogné ; « Voir la fiche » en lien.
- **Zip des parties : le compte dit vrai.** « 3 parties et 15 copies de secours » au lieu de « 18 parties » ; l'archive emporte toujours tout le dossier.
- **Sauvegardes et Entretien se renvoient l'un à l'autre.** Une seule phrase dit la rétention automatique, sur les deux écrans. La légende de l'Entretien ouvre le segment Installations ou Configuration ; Sauvegardes mène à « Libérer de la place » et à la corbeille des mods.
- **Entretien : « Libérer de la place » en un seul geste.** Un choix « Garder 1 / 3 / 5 par mod », limité aux crans qui libèrent quelque chose, puis « Mettre dans la Corbeille du Mac… ». Barre de stockage en bleu d'accent au lieu du rose, « Supprimer » d'une archive à l'écart de « Réinstaller ». Les tailles nulles s'écrivent « 0 ko ».
- **Onglet Dépendances : « À régler » en tête.** Les requises en pause ou manquantes, avec « Activer » ou « Installer » en bouton plein ; l'arbre en dessous replie ses sous-niveaux. L'onglet dit « Dépendances (1 · 1 à régler) ». Couleurs d'état de l'app, la carte s'ouvre au clavier.
- **Éditeur de traduction : un seul ascenseur, des en-têtes lisibles.** La table défile avec la fiche au lieu d'un cadre de 460 pt ; l'en-tête de section épinglé est opaque, les clés ne passent plus au travers. La fraîcheur de l'anglais n'est plus dite deux fois.

## [1.69.0] - 2026-10-17

### Added

- **Conflits, recouvrements, archives : « Voir le mod ».** Une ligne qui oppose deux mods ouvre la fiche de l'un ou de l'autre (menu nommé par mod) ; une archive Nexus d'Entretien ouvre la fiche du mod installé sur Historique. « Inconnu de smapi.io » dit ce qu'il veut dire en infobulle.
- **Santé : chaque conseil porte son bouton.** « Ce que vous pouvez faire » installe la dépendance manquante, ouvre la fiche du mod en cause ou mène à « Trouver le mod responsable ». Grisé, avec la raison, quand la cible n'existe plus depuis le journal.
- **Profils : une pastille quand un profil est dans un état anormal.** « Application interrompue », « Appliqué à moitié » ou « Configs non réécrites », chacune avec son remède d'un clic : reprendre, ou réécrire les configs une fois le jeu fermé.
- **Parties : « Réactiver ces mods ».** La section des mods en pause d'une sauvegarde les remet en jeu d'un geste, packs entiers et dépendances requises compris si le chaînage est actif. « Revenir à un état d'avant » annule.
- **Badge « Traductions FR » dans la barre latérale.** Il compte les mods actifs dont la traduction posée a une mise à jour, ou qui ont une traduction confirmée à installer. Lu sur le dernier balayage, il ne lance aucune recherche ; les résultats « par nom » n'y comptent pas.
- **Traductions FR : écarter un faux résultat.** Le pouce baissé d'un résultat « par nom » ou « lié, à vérifier » le retire, même après un re-balayage ; un mod sans autre résultat passe à « Rien trouvé ». Le repli « Écartés (n) » en bas de page les rétablit.
- **Installer en déposant une archive sur la fenêtre**, depuis n'importe quelle page : la feuille d'installation s'ouvre sur elle, puis « Archive suivante (n) ». Refusé, avec la raison, pendant une installation, un téléchargement Nexus ou une opération qui tient le parc.
- **Profils : voir un profil sans l'activer.** La colonne « Mods » d'un profil (ou « Aperçu… » de son menu) ouvre sa feuille sur ce que l'activation ferait : dossiers à activer, à mettre en pause, conflits qu'elle rendrait actifs. Rien n'est renommé.

### Changed

- **Une bague de focus clavier plus fine.** Avec la navigation clavier de macOS, le bouton sélectionné porte une bague de 2 pt qui suit son arrondi, au lieu de l'encadré système épais et rectangulaire.
- **Mises à jour : les mods actifs d'abord.** Les mises à jour des mods en pause passent dans un groupe « Mods en pause (n) », replié par défaut et mémorisé. La pastille dit « En pause » en gris, sans fond orange.
- **Éditeur de traduction : « Ouvrir les réglages de traduction ».** Sans clé DeepL, clé refusée ou sans IA locale, le message d'échec mène aux Réglages. Grisé tant qu'une modification n'est pas enregistrée. Quota et rythme DeepL n'ont pas de bouton : ils ne se règlent pas là.
- **Fiche d'un mod : « Voir dans Fichiers récupérables ».** La note « traduction dans une sauvegarde » ouvre la liste filtrée sur ce mod, avec « Tout afficher ».
- **Accueil : un encart « Opération interrompue ».** La recherche du mod responsable, le benchmark A/B et la mesure pilotée laissés en plan s'y signalent, chacun avec « Tout remettre comme avant ».
- **« Revenir à un état d'avant » depuis Gestion des mods** (menu ⏻). La recherche du mod responsable et le benchmark y laissent désormais leur état de départ. « Revenir » est grisé tant que l'une de ces opérations tient le parc.
- **Dépendance requise : le geste est sur l'encart de la ligne.** « Activer Nature.RITS » pour une dépendance en pause, « Installer … » ou « Page Nexus de … » pour une dépendance manquante, sinon « Chercher … ». L'onglet Dépendances de la fiche propose les mêmes gestes.
- **Profils : la colonne « Configs » ouvre la feuille du profil.** Section « Configs mémorisées » : la liste complète, les mods désinstallés signalés, et « Comparer avec le profil actif », dans la feuille avec « ‹ Retour ». La pastille FR ouvre la feuille sur la traduction.
- **Clé API Nexus absente : un seul remède partout.** Mises à jour, Traductions FR, fiche d'un mod (traduction, compléments, fiche Nexus) proposent « Ouvrir les réglages Nexus », comme Découvrir, puis « Obtenir une clé API » en second.
- **Traductions FR : « Installer » respecte le compte Premium.** Sans Premium, le bouton est grisé avec son explication, comme dans la fiche ; le bouton Nexus à côté prend le relais. Même règle pour « Réinstaller depuis Nexus » dans les Alertes, qui gagne un bouton Nexus vers l'onglet Fichiers.
- **Alertes système et Santé se renvoient l'une à l'autre.** Les Alertes datent le journal SMAPI et mènent au « Rapport complet » ; la Santé annonce « N alertes à traiter ». Le segment « Alertes » compte comme la pastille.

### Fixed

- **Mettre des mods en pause : une barre pendant la lecture des sauvegardes.** « Revenir à un état d'avant » ou une pause restait plusieurs secondes sans rien afficher avant l'alerte des empreintes. Une partie lue et non rejouée ne se relit plus.
- **Activer un mod et « Réactiver ces mods » ne figent plus l'app.** Le calcul des dépendances relisait tout le parc pour chacune : jusqu'à 10 s sans réaction sur une partie, environ 250 ms par mod basculé. Il passe par un index fait une fois.
- **Une bascule groupée montre sa progression d'où qu'elle parte.** « Réactiver ces mods » d'une partie, « Revenir à un état d'avant » ou un groupe déplaçaient les dossiers sans barre d'avancement, qui n'existait que dans Gestion des mods.
- **Traductions FR : l'app ne plante plus pendant un re-balayage.** L'anneau de répartition ne s'anime plus quand les comptes changent ; seul le total central suit en douceur.

## [1.68.0] - 2026-10-16

### Added

- **Menu « Jeu » : Lancer le jeu (⌘R) et Vérifier les mises à jour (⇧⌘U).** Menu Fichier : « Installer des mods… » (⌘O) ouvre la feuille d'installation depuis n'importe quelle page.
- **Éditeur de configuration : bouton « Fermer » (⎋).** Il demande confirmation si des modifications ne sont pas enregistrées.
- **Traductions FR : segment « À finir ».** Les traductions commencées mais incomplètes ou à revoir, triées au choix par clés restantes, % restant ou nom, avec « Traduire » qui ouvre la fiche. La recherche Nexus passe dans le segment « Sur Nexus ».

### Changed

- **La fiche d'un mod s'ouvre sur l'onglet utile.** Problème de dépendance : Dépendances ; mise à jour : Historique ; Traductions FR : Traduction. Le passage au mod suivant (⌃ ⌄) garde l'onglet affiché.
- **Les liens vers un mod ouvrent sa fiche.** Journal, Santé et nom d'une ligne de Mises à jour mènent à la fiche, et non plus à la liste filtrée, quand le mod est identifié sans ambiguïté.
- **Collision de raccourcis : « Ouvrir le réglage »** mène à la clé concernée dans l'éditeur, et la ligne affiche la touche en cause.
- **Liste en vue réduite : le nombre d'approbations s'affiche au-dessus du pouce.**
- **Éditeur de configuration : « Restaurer » à menu.** Un clic charge toujours la sauvegarde la plus récente ; le chevron propose les cinq dernières versions, toutes les sauvegardes du mod (segment Configuration, filtré) et le retour aux réglages par défaut.
- **Sauvegardes de configuration : vue « Par mod » et recherche.** Chaque mod liste ses versions, de la plus récente à la plus ancienne ; « Comparer » montre ce qui diffère du fichier actuel, et chacune se restaure seule. La vue par date reste à un clic, filtrée par la même recherche.
- **La fiche reprend les traductions déjà trouvées par la page Traductions FR**, sans relancer la recherche. Le lot pour traducteur passe dans un menu d'en-tête.

### Fixed

- **Restaurer une configuration ne touche plus aux traductions.** Seul `config.json` est remis ; un ancien `default.json` décalait les textes d'un mod à jour, un ancien `fr.json` effaçait le travail fait depuis. Les traductions se récupèrent depuis « Fichiers récupérables ».
- **Sauvegardes de configuration : rien n'est coché d'office.** Déplier une sauvegarde complète cochait ses 200 mods, et « Restaurer » les remettait tous. « Tout cocher », « Tout décocher » et « Restaurer (n) » passent en haut.
- **« Repartir des réglages par défaut » sauvegarde d'abord `config.json`.** Le fichier était supprimé sans copie ; sans sauvegarde possible, il n'est plus supprimé.
- **Le saut vers un réglage précis défile jusqu'à la clé.** L'éditeur s'ouvrait en haut, sans surligner la clé, depuis l'onglet Raccourcis comme depuis les Alertes.
- **Sauvegardes des mods : supprimer passe par la Corbeille.** Installations et configurations étaient effacées pour de bon ; elles partent dans la Corbeille du Mac. Pour une sauvegarde d'installation, la confirmation nomme les fichiers dont elle est la seule copie.
- **La page des sauvegardes ne dit plus « 0 » en chargeant.** Elle restait parfois sur « 0 mods · 0 sauvegardes » jusqu'à « Actualiser ».
- **Réglages : « Désinstaller » SMAPI demande confirmation.** Un clic suffisait à retirer SMAPI.
- **Réglages : le lien vers le wiki s'affiche comme un lien**, et non plus en Markdown brut.

## [1.67.1] - 2026-10-16

### Changed

- **Code : trois règles sortent du ViewModel, testées.** La destination d'un mod qu'on active ou met en pause, la réparation proposée pour un manifeste illisible, le bilan d'un geste groupé : chacune existait en deux ou trois copies, une seule reste. Aucun changement visible.

### Fixed

- **Traduction : un `$` suivi d'une majuscule ne bloque plus.** Le jeu le lit comme du texte (faute de frappe de l'auteur : `$I`, `#$b#$There`) ; il se traduit comme le reste. 33 lignes françaises du parc débloquées.
- **Traduction : les refus disent les deux sens.** Un lot rejeté nomme les marques manquantes et celles en trop, et explique `$y` en clair. Le rapport de lot ne dit plus « marques manquantes » pour une marque ajoutée. L'aide sous un blocage ne cite plus le sélecteur de genre, qui ne bloque plus.

## [1.67.0] - 2026-10-15

### Added

- **Aide intégrée** : le guide utilisateur se lit dans l'app, dans la langue de l'interface, avec sommaire et recherche (menu Aide › Aide StarHubFR, ⌘?, ou palette ⌘K). Le bouton « ? » de la barre d'outils ouvre directement la section qui explique la page affichée.

### Changed

- **Traduction : seules les marques qui cassent le jeu bloquent l'enregistrement.** Portrait, `@`, saut de ligne ou de page : avertissement sous le champ. Commande perdue ou `#` seul en trop : blocage, chaque marque dite manquante ou en trop. Le `%` de narration n'est plus une variable.
- **Sauvegarde des mods et des parties** : choix du dossier, poids et nombre de mods (en pause compris), place libre vérifiée, durée estimée, avancement en direct et annulation. Plus de fichier temporaire sur le Bureau.
- **App signée par un certificat stable**. Le Trousseau redemande encore l'accès aux clés Nexus et DeepL à chaque mise à jour (« Toujours autoriser ») : sans compte Apple Developer, il retient l'empreinte de chaque version. Chaque version publiée fournit `SHA256SUMS` pour vérifier l'archive.

## [1.66.0] - 2026-10-15

### Added

- **Plan de raccourcis** depuis Alertes système › Raccourcis : « Proposer un plan » déplace les raccourcis en conflit vers des touches libres de leur famille (lettres pour l'action, chiffres pour l'information, touches F pour le reste), ou range tout par famille. Lignes décochables, famille corrigeable, bilan, « Annuler le plan ».
- **Après un changement de profil qui crée des conflits de raccourcis**, une alerte sur Profils mène directement au plan.

### Changed

- **Performances** : repliés, « Historique des mods » et « Mémoire retenue — textures » disent combien ils contiennent (mods mesurés, mods à textures) ; les graphiques de mesure ne gardent que deux hauteurs.
- **Diagnostics SLO et Stardropium** : en attente du jeu ou en session, la carte dit depuis combien de minutes le jeu a été lancé.

## [1.65.0] - 2026-10-14

### Added

- **Retour rapide en haut de page** sur toutes les pages qui défilent : un bouton flottant, en bas à droite, apparaît une fois la page descendue et ramène en haut d'un clic.
- **Des chemins mènent à Performances** : le badge d'impact d'un mod dans la liste, « Voir dans Performances » dans sa fiche, la palette ⌘K et une ligne de Santé ouvrent l'onglet à la bonne section, le mod en tête de l'historique.
- **De retour après une partie, l'onglet signale la nouvelle session lue.** En mode « Dernière session » avec deux sessions ou plus, une carte propose de comparer.

### Changed

- **Performances : une seule ligne d'état en tête.** Série pilotée, mesure guidée, benchmark, diagnostic SLO ou Stardropium et chargement se lisaient sur quatre lignes concurrentes ; une seule les dit désormais, par priorité, avec « En direct / En pause » et « Ramener le jeu » au même endroit.
- **La carte Sonde ne s'affiche en tête que si une action est due** (installer, réactiver, mettre à jour) ; sinon une ligne « Sonde active » et un lien « Réglages ». La bannière « charger la sonde en premier » remonte en tête tant qu'elle attend une réponse.
- **Les tuiles du Résumé expliquent ce qu'elles mesurent** au survol (temps entre deux images, images les plus lentes, 16,7 ms = 60 images par seconde).
- **Couleurs des états alignées sur la charte** (en direct, en pause, avertissements, changements de version et de réglage).
- **Les outils tiers n'occupent une carte que s'ils sont installés.** « Diagnostic détaillé des chargements » (SLO) et « Mémoire — Stardropium » passent après les mesures de la sonde ; absents, ils tiennent une ligne chacun dans « Autres outils de mesure », repliée, avec le lien d'installation.
- **Les quatre volets de fin de page** (historique des mods, textures, environnement, sonde et réglages) tiennent sous une seule carte « Détails et réglages ».
- **Un seul jeu d'icônes pour les verdicts** (flèches, égal, point d'interrogation) dans le Résumé, l'Analyse, la Chronologie et les Chargements ; « aucune différence » et « on ne peut pas conclure » en gris.
- **Le Résumé vide dit la bonne chose** : « installe la sonde » quand elle manque, « lance le jeu » quand elle est là.
- **Un bloc « Mesurer » en tête.** La mesure pilotée est le bouton principal quand elle peut partir, la mesure guidée à côté ; « Autres mesures… » mène au benchmark et aux outils SLO et Stardropium. Un bouton grisé dit pourquoi, avant le clic.
- **Une seule conclusion.** Les tuiles du Résumé gardent flèche et écart ; la phrase du verdict vit dans « Analyse et conclusion », juste dessous. Le badge dit « Preuve : forte / moyenne / faible », distinct de la qualité d'une métrique.
- **Les gestes de l'Analyse disent « Fermez le jeu d'abord »** sous le bouton grisé quand le jeu tourne, au lieu de refuser après la confirmation.
- **La feuille du benchmark va à l'essentiel** : le changement à tester, la sauvegarde, la durée ; état de départ, nombre de passes et sauvegarde B sous « Options ».
- **Après l'installation ou la mise à jour de la sonde**, une ligne rappelle qu'elle mesurera au prochain lancement du jeu.
- **Textes raccourcis et précisés** : ce que SLO et Stardropium mesurent en plus de la sonde ; confirmations d'installation de la sonde, de « charger la sonde en premier » et de la mesure pilotée.

### Fixed

- **Le benchmark des chargements reste accessible sans session jouée.** La carte Chargements et son bouton « Benchmark… » disparaissaient tant qu'aucune session de la sonde n'était lue ; la carte s'affiche dès la lecture, avec la phrase qui convient (sonde absente, jamais lancée, trop ancienne).
- **Le panneau flottant du benchmark se rouvre.** Fermé pendant une série, il n'avait aucun bouton de rappel ; « Panneau » le rouvre depuis la ligne d'état et la carte Chargements.
- **La note « évite de mesurer avec Profiler » n'apparaît plus** quand Profiler n'est pas installé.

### Removed

- 37 textes d'interface de l'onglet Performances que plus rien n'affichait depuis la refonte du 6 octobre.

## [1.64.1] - 2026-10-14

### Fixed

- **Sonde 0.9.28 : le chrono de la mesure guidée ne se désynchronise plus.** Il comptait le temps passé sur place, alors qu'une minute où le jeu passe en arrière-plan est écartée en entier ; il suit désormais les minutes gardées, plus la minute en cours tant qu'elle reste valable.
- **Mini-stats lisibles.** Elles s'affichent sur deux lignes, dans un cadre du jeu, en haut à gauche sous le bandeau de mesure : elles ne chevauchent plus l'horloge, et la RAM n'est plus coupée au bord de l'écran.
- **Performances dit quand la mesure est en pause.** Quand le jeu passe en arrière-plan, « En direct » laisse place à « En pause — le jeu est en arrière-plan » : aucune nouvelle minute n'arrive avant son retour. Les chiffres de la synthèse restent affichés au lieu de passer à « — » ; après une relance du jeu, la nouvelle session affiche des tirets jusqu'à sa première minute gardée.

## [1.64.0] - 2026-10-14

### Added

- **Les chiffres s'actualisent à vue d'œil pendant une mesure.** Dans l'onglet Performances, quand le jeu est ouvert et qu'une mesure tourne, un point pulse près de « En direct · actualisé il y a N s », et la Synthèse s'éclaire à chaque relecture. Rien ne bouge si « Réduire les animations » est actif.
- **Mini-stats en jeu activables depuis l'app.** Un interrupteur, dans l'onglet Performances et sur la fiche de la sonde, affiche FPS, temps de trame P50/P99 et mémoire en haut à droite du jeu. L'option, désactivée par défaut, ne se réglait que dans le menu en jeu ; elle prend effet au lancement suivant.

### Fixed

- **L'onglet Performances ne se relit plus toutes les 3 s pendant une mesure guidée.** La minuterie de 15 s repartait à chaque affichage, et chaque relecture provoquait un nouvel affichage. La ligne « Actualisation en cours » garde sa place : le texte dessous ne saute plus.

## [1.63.0] - 2026-10-14

### Added

- **Ranger les mods dans ses propres groupes.** « Regrouper par » propose aucun, mes groupes ou catégorie. Les bandeaux se replient, « Ranger dans » s'applique à une ligne ou à une sélection, et tout un groupe s'active ou se met en pause d'un geste, parmi les mods affichés (I-T21).
- **Mettre une sélection à la corbeille.** Les mods partent en un seul lot, restaurable en bloc ; la confirmation nomme les mods actifs qui en dépendent et ceux qui ne peuvent pas être supprimés (sonde, mods de SMAPI). Quand le jeu est ouvert, le geste est refusé et la sélection reste en place (I-T21).
- **Corbeille d'une sélection, finitions.** En cas d'échec, chaque mod resté en place est nommé avec son erreur ; le bouton se grise quand aucun mod ne peut partir ; un mod dont une autre copie reste active ne signale plus ses dépendants (I-T21).
- **Les groupes ne se perdent pas.** Un fichier de groupes illisible est mis de côté, celui d'une version plus récente de l'app reste intact ; aller à un mod depuis Journaux déplie son groupe (I-T21).
- **La paire de mesures guidées se lance d'un clic.** La sonde 0.9.25 conduit la session (jeu au premier plan, téléportation sur le lieu de mesure, nuit sautée, sortie propre) ; l'app enchaîne avant, changement, après et rapport. Elle se lance depuis la barre (le profil choisi devient l'« après ») ou depuis « Isoler » (P1).
- **Une série pilotée se rattrape.** Un échec est nommé ; le côté interrompu se relance, et le changement s'annule, que le rapport ait été lu ou que l'app ait planté en cours : l'état d'avant est noté sur disque. Bissection et bascules attendent la fin de la série.
- **« Benchmarker ce mod »** depuis la carte Chargements et la recommandation d'analyse : la feuille du benchmark s'ouvre avec ce mod en pause côté B (P2).
- **Bandeau en jeu enrichi** : le décompte montre la cible et les minutes exclues, la fin donne le bruit de la mesure ; mini-stats en option (FPS de la dernière seconde, P50/P99 des trames de la minute, mémoire), rafraîchies chaque seconde.

### Changed

- **Les alertes système ne se recalculent plus à chaque affichage.** La liste des problèmes de santé du parc est calculée une fois à chaque événement qui la modifie (scan, journal, verdicts, liste noire, langue), et non plus à chaque rendu ; badge, accueil et écran d'alertes lisent la même liste entre deux événements (F3).
- **Chaque relecture de l'onglet Performances laisse une ligne au journal**, avec sa cause et sa durée, pour retrouver ce qui le rafraîchit.
- **L'export d'un lot de traduction ne bloque plus l'interface.** La construction du lot et l'encodage JSON passent hors du fil principal, y compris pour la navette ZIP qui enchaîne un lot par mod sélectionné (F3).

### Fixed

- **Une mesure guidée ne démarre plus le jeu sur un profil à moitié appliqué.** Si la bascule vers le profil choisi échoue, le lancement est refusé et la raison s'affiche, au lieu de mesurer un « avant » avec le mauvais parc (X132).
- **Installer la sonde depuis un diagnostic ne peut plus échouer en silence.** Les cartes SLO et Stardropium refusent le geste quand le jeu est ouvert et affichent l'échec, comme la carte Sonde et les Réglages le faisaient déjà (X133).
- **La fin d'une mesure pilotée montre le comparatif A/B.** Elle affiche le verdict, le temps de trame et la mémoire de A à B, le profil sur lequel le parc est resté, puis « Garder le profil » ou « Revenir au parc d'avant ». La feuille annonce les deux lancements du jeu.
- **Une mesure pilotée refuse un profil identique au parc.** A et B seraient le même parc : la série ne démarre pas et l'écran dit pourquoi.
- **Supprimer un mod refuse désormais le jeu ouvert**, comme la corbeille d'une sélection : déplacer le dossier d'un mod chargé laissait SMAPI pointer dans le vide.
- **Une mise à jour remplace un `config.json` jamais modifié.** Identique à celui que livrait l'auteur, il ne contient aucun réglage personnel : garder celui de StardewOptimizer 1.0.0 faisait tourner la 3.0.3 avec des valeurs par défaut abandonnées. Le bilan le signale, l'ancien fichier reste dans la sauvegarde ; tout fichier modifié à la main est conservé (X136).
- **Une réponse rapide `$y` cassée par la traduction est refusée à l'écriture.** Un « _ » perdu, ou une apostrophe droite dans une réponse sans guillemets, faisait perdre ses réponses au dialogue — cas réel : Sterling, Always Raining in the Valley. L'écran propose ’ à la place.
- **Un mod installé depuis Nexus a son image et sa catégorie tout de suite.** L'app retenait l'id Nexus mais attendait la vérification suivante pour remplir la fiche ; elle les demande désormais à l'installation.
- **Revenir au réglage d'avant d'un composant de pack réécrit son vrai `config.json`.** L'app écrivait à la racine du pack et annonçait le retour effectué ; le composant gardait son réglage (X134).
- **Le retour arrière d'une série pilotée survit à un redémarrage de l'app.** L'état était effacé dès le rapport : le parc restait sur B sans rien pour y revenir (X135).
- **Une série pilotée dit sur quoi le parc est resté.** Après un échec, une interruption ou un départ depuis « Isoler », les boutons nomment le profil, le mod en pause ou le réglage d'avant, et les étapes ne parlent plus de profil quand il s'agit d'une pause.
- **La mise à jour de la sonde se voit en tête de Performances.** Elle n'était proposée que dans le volet replié « Réglages » quand l'app embarquait une sonde plus récente.
- **Sonde 0.9.27 : plus de faux « Aucune trame mesurée » au retour au titre** après une mesure close.
- **Le catalogue des recouvrements suit StardewOptimizer 3.0.3, UltraSmooth 2.4.17 et Radiance 2.3.2.** StardewOptimizer partage huit méthodes avec UltraSmooth et forme désormais une paire avec Stardropium (`Furniture.draw`, `NPC.update`).
- **Stardropium et UltraSmooth partagent bien `passTimeForObjects` par défaut.** Le catalogue la disait conditionnelle depuis UltraSmooth 2.4.9 ; il est remesuré sur Stardropium 0.2.9-alpha et UltraSmooth 2.4.16, versions du parc.

## [1.62.0] - 2026-10-10

### Fixed

- **Un pack livré dans un dossier « Mods » s'installe à plat.** Le dossier englobant « Mods » de certaines archives (mod 47995) devenait un pack nommé « Mods » dans Mods/ ; il est désormais ignoré et les composants s'installent à la racine, comme l'auteur l'indique.
- **Une archive sans dossier racine ne donne plus son nom de téléchargement au mod.** Le dossier prend le nom du manifeste (repli sur l'identifiant unique) : plus de date ni de jeton Nexus dans « StardewOptimizer 53663 1 2026-10-09T19-37Z arMRSFD62 ».
- **Finitions du guide de premier lancement.** Un échec de création du dossier Mods s'affiche sous le bouton, qui reste cliquable ; propriété morte et clé de traduction inutilisée retirées ; l'URL de la page de clé Nexus n'existe plus qu'une fois.
- **Le catalogue des recouvrements de performance suit les versions du parc.** Remesuré sur UltraSmooth 2.4.15, Radiance 2.3.1 et Stardropium 0.2.2-beta (4 méthodes communes de plus), et StardewOptimizer y entre : 4 méthodes partagées avec UltraSmooth, dont `Monster.update` posée par balayage dynamique des deux côtés.

## [1.61.1] - 2026-10-09

### Added

- **La raison d'une mise en quarantaine survit à un redémarrage.** Chaque réparation note ce qu'elle a écarté et pourquoi dans son dossier `_Trash_` ; la page Quarantaine l'affiche, même des semaines plus tard.

### Fixed

- **La page Quarantaine montre ce que son badge compte.** Après un redémarrage, elle restait vide sous un badge à 1 : elle liste désormais chaque élément écarté sur le disque, avec sa date, ce qui en a été écarté et pourquoi, et précise quand le mod lui-même est toujours dans `Mods/`.

## [1.61.0] - 2026-10-09

### Added

- **Un guide de premier lancement.** Huit étapes conduisent le nouvel arrivant — dossier du jeu, dossier des mods créé si absent et scanné s'il est déjà garni, SMAPI avec sa progression, clé API Nexus, IA locale, mods principaux et outils — puis un bilan. Une fois fermé, il ne réapparaît plus, mais se relance depuis les Réglages.
- **Revenir à l'état d'avant un geste de masse.** Avant chaque « Tout activer », bascule de sélection ou profil appliqué, l'app note quels mods étaient actifs. La page Profils liste ces états (30 jours, épinglables) et y ramène en un clic, avec le profil alors actif et ses configurations, sans toucher aux mods installés depuis.

- **Un manifeste illisible se répare depuis les Alertes.** Un mod que SMAPI ne charge pas à cause de son `manifest.json` apparaît comme critique dans les alertes système, avec le geste qui le ramène : reprise du manifeste depuis la sauvegarde d'installation la plus récente, sinon réinstallation depuis Nexus.
- **Mémoire retenue en textures, par mod et par pack.** Nouvelle carte dans Performances et ligne dans la fiche : les Mo de textures que chaque mod garde en mémoire, en dehors de la note d'impact. La sonde 0.9.24 attribue enfin chaque pack Content Patcher à lui-même.
- **Ouvrir la fiche d'un mod sans verdict.** Chaque ligne de la liste « sans verdict » ouvre la fiche du mod sur l'onglet Gestion, où se saisit l'identifiant Nexus qui manque.

### Changed

- **Les mêmes icônes d'état partout.** Erreur, avertissement, info, correct et inconnu reprennent celles de l'onglet Santé dans toute l'app (journal, dépendances, aperçu d'installation, rapports…), et tout ce qui ouvre la fiche d'un mod porte la flèche → de la page Santé du diagnostic, à la place de ⓘ ou d'un chevron.
- **« Je l'ai déjà » en icônes.** « Voir la fiche » devient la flèche → et « Réafficher » un œil, avec leurs explications au survol.

### Fixed

- **« Je l'ai déjà » résiste à un changement de casse.** Un mod dont l'auteur réécrit l'identifiant (`Author.Mod` → `author.mod`) garde sa version affirmée, et sa ligne se retire bien de la liste « Je l'ai déjà ».

- **22 fichiers lus comme le jeu les lit** : nombres écrits `.03`, textes entre apostrophes, virgules en double. 13 fichiers Content Patcher, dont trois de SVE, comptent enfin dans le poids des packs et les conflits ; 9 traductions (Button's Extra Books…) apparaissent.
- **La liste « sans verdict » reste dépliée** quand on quitte la page des mises à jour, par exemple pour ouvrir la fiche d'un de ses mods, puis qu'on y revient.
- **Un index de sauvegardes abîmé ne fait plus perdre l'historique.** La sauvegarde suivante le met de côté au lieu de le réécrire, et l'écran d'entretien ne propose plus de jeter les sessions d'avant comme orphelines. Même règle pour les sauvegardes de configs.
- **Les archives Nexus conservées se retrouvent** même si leur index est abîmé ou effacé : il se reconstruit depuis les fichiers.
- **Installer la sonde, finir un diagnostic ou réparer un manifeste ne fige plus l'app** le temps du rescan, qui tourne désormais en arrière-plan.
- **L'impact par mod suit les bascules faites dans l'app** : un mod mis en pause sort du classement et sa fiche le dit, sans attendre la fermeture du jeu.
- **Appliquer un profil reconnaît un mod dont l'identifiant a changé de casse**, au lieu de le mettre en pause.
- **Fermer la feuille d'un téléchargement de dépendance** ne laisse plus d'alerte « dépendance absente » sur l'archive installée ensuite.
- **« Vérifier sur Nexus » ne reste plus bloqué « en cours »** si la clé d'API est retirée pendant le tri.
- **Basculer un mod est refusé pendant l'application d'un profil ou une bissection**, dont les déplacements se seraient croisés.
- **Le rapport de la liste de mods échappe** les `<`, `&` et `|` des noms : le tableau HTML ou Markdown ne se casse plus.
- **La recherche Nexus d'une dépendance** garde les noms contenant `&`, `+` ou `=`.

## [1.60.0] - 2026-10-08

### Added

- **Approuver un mod sur Nexus depuis sa fiche.** Une icône 👍 approuve ou retire l'approbation, avec la clé d'API ; les refus de Nexus (votre propre mod, téléchargement de moins de 15 min, mod jamais téléchargé) s'affichent en clair.
- **Le nombre d'approbations Nexus sur chaque fiche**, en tête à côté de la version.
- **Approbations dans la liste et la grille.** Le pouce montre le nombre d'approbations et la vôtre ; un clic (clic droit sur une carte) approuve. Nombres et dates se rafraîchissent une fois par jour, sans clé.
- **Deux tris : « Approbations » et « Mise à jour Nexus la plus ancienne ».** Le second affiche la date et l'âge pour repérer les mods obsolètes.
- **Les conflits de chargement se voient avant de jouer.** Deux mods qui chargent le même asset en exclusivité (Content Patcher n'en applique alors aucun) apparaissent dans « Conflits entre mods », et l'activation du second avertit en nommant l'asset.
- **Les activations groupées préviennent aussi.** « Tout activer », la sélection (Espace, bandeau) et l'application d'un profil nomment les paires en conflit qu'ils rendraient actives, y compris deux mods réactivés ensemble, en une seule confirmation.
- **Arrêter une vérification de mises à jour.** Un bouton « Arrêter » à côté de la progression : l'arrêt est immédiat pendant smapi.io, et attend la page suivante pendant la vérification Nexus, qui garde ce qu'elle a déjà trouvé.
- **Dépendances cachées sur le code d'autres mods.** L'onglet Dépendances liste les mods dont celui-ci lit les types internes sans les déclarer ; l'aperçu d'une mise à jour nomme les mods actifs qui lisent ceux du mod remplacé.
- **Troisième filet de compatibilité, sans réseau.** Après smapi.io et la liste Pathoschild, le fichier local de SMAPI (`smapi-internal/metadata.json`) complète les verdicts inconnus — ses clauses de version sont lues, un mod à jour n'est jamais signalé.

### Changed

- « Endossements » devient « Approbations » dans Découvrir.
- **Sélection multiple dans la liste des mods.** Clic, ⌘clic, ⇧clic, ⇧↑↓ et ⌘A sélectionnent ; Espace active ou met en pause la sélection (si un mod est en pause, tout s'active) ; un bandeau affiche le nombre de mods sélectionnés et les deux gestes. Les mods de SMAPI restent protégés.

### Fixed

- **Liste « sans verdict » plus juste et plus claire.** Elle ne garde que les mods que ni smapi.io ni Nexus n'ont jugés (160 → 91 sur le parc de référence), donne pour chacun la raison finale (aucun identifiant, page masquée ou supprimée…) et le bilan des deux passes. Un identifiant saisi à la main remplace désormais une clé `Nexus:???` ou `-1` du manifeste.
- **Une vérification de mises à jour en échec le dit.** Quand smapi.io tombe (erreur serveur, le 8 octobre), l'écran l'annonce, précise que la liste affichée date de la dernière vérification réussie, et propose de vérifier directement sur Nexus : un tri sans clé ne garde que les pages modifiées depuis (28 sur 903 mesurées), soit quelques dizaines de requêtes au lieu de 1 800. Le quota Nexus indique les requêtes « restantes sur » le total.

## [1.59.0] - 2026-10-07

### Added

- **Réglages : les mods dont StarHubFR a besoin.** « Extensions principales » liste les mods de SMAPI, la sonde, SLO, Stardropium et GMCM, puis CP, SpaceCore et SVE : rôle, état, fiche du mod et lien d'installation (Nexus, SMAPI ou sonde intégrée).
- **Lancement guidé d’une mesure Stardropium.** Depuis sa carte mémoire, StarHubFR propose son installation, active temporairement le mod et la sonde, puis configure les relevés matinaux. Les réglages et les états initiaux sont restaurés après la partie, avec reprise après interruption et protection des modifications manuelles. Le rapport est conservé à part de celui de SLO, et les deux mesures ne peuvent pas tourner en même temps.

- **Mesures mémoire Stardropium dans Performances.** Le dernier journal SMAPI fournit des relevés avant/après nettoyage, deux graphiques de points et les valeurs détaillées. La mémoire résidente et la mémoire gérée restent séparées ; les hausses, les données absentes et les limites d’interprétation sont expliquées, en français et en anglais.

- **Session de diagnostic SLO guidée et réversible.** L’onglet Performances propose l’installation de Stardew Loading Optimizer quand il manque, active temporairement ses deux mesures détaillées et la sonde StarHubFR, puis restaure à l’identique la configuration et l’état des mods. À la fermeture du jeu, un rapport explique les attentes observées, les caches, les transitions, la fluidité, la mémoire et les limites des données ; la reprise fonctionne même après un redémarrage de l’app.
- **Performances : résumé de la dernière session, puis comparaison détaillée.** Fluidité, saccades et mémoire apparaissent en premier ; en mode comparaison, « Analyse et conclusion » suit immédiatement le résumé. Graphiques, valeurs par lieu, historique des mods et environnement restent accessibles. Les mesures manquantes, leur provenance et les limites de comparaison sont expliquées en français et en anglais.
- **Évolution de la mémoire pendant une période comparable.** La tendance s'interrompt lors d'un changement de lieu, d'une exclusion ou d'une mesure manquante ; elle ne conclut pas automatiquement à une fuite mémoire.
- **Onglet Performances : carte « Environnement ».** Les réglages Stardew Loading Optimizer de la session (profil, optimisations configurées et effectives), les mods avec menu de config détectés dans le journal, le poids des packs Content Patcher et leurs conflits — l'état statique qui explique les mesures.
- **La scène du lieu dans chaque minute mesurée.** La sonde compte PNJ, meubles, objets posés, lumières… du lieu courant en écrivant sa ligne, sans patch de dessin qui fausserait le temps de trame (sonde 0.9.21). La comparaison avant/après liste ce qui sépare les deux côtés : un mod coûteux ne se confond plus avec une scène plus chargée.
- **Les options de la sonde se règlent depuis l'app et depuis le jeu.** La fiche sonde gagne une section « Options de mesure » (interrupteurs expliqués, fichier toujours écrit valide, geste « réparer »), et le jeu gagne un menu de configuration si GMCM est installé : plus besoin d'éditer config.json à la main (sonde 0.9.20).
- **Les textures résidentes par mod, en option.** Dans chaque minute, la sonde suit la mémoire retenue par les textures chargées, attribuée au mod qui les charge ou les modifie, sinon au jeu de base (`MeasureTextures`, sonde 0.9.13) ; l'attribution reste partielle : atlas et textures créées par code sont écartés.
- **La mémoire du processus dans chaque minute mesurée.** La sonde relève la RAM physique, son pic depuis le lancement et la mémoire réservée par .NET à côté du tas : textures, MonoGame et bibliothèques natives entrent enfin dans la courbe de « Fluidité » et le tableau avant/après (sonde 0.9.12).
- **Les mods installés par SMAPI restent actifs.** « Tout désactiver », les profils et la recherche de mod fautif ne mettent plus en pause `SaveBackup` (sauvegarde des parties) ni `ConsoleCommands` ; la confirmation les nomme. L'app refuse de les supprimer ; une pause manuelle reste possible.

### Fixed

- **Boutons de reprise des diagnostics SLO et Stardropium.** Une confirmation unique rend la restauration accessible sur macOS. Un mod mis en pause après la mesure reste restaurable, sans écraser une configuration modifiée avant confirmation. « Actualiser » reprend une restauration en attente et indique quand l'autre diagnostic bloque une nouvelle mesure.
- **Réglages accessibles pendant une partie.** Ouvrir la configuration d’un mod ne fige plus StarHubFR avec la roue d’attente macOS. Correction vérifiée en ouvrant la configuration SLO pendant une session de diagnostic, jeu en cours.
- Le rapport du diagnostic SLO reste affiché après le retour dans l’app ; la sonde attend désormais `GameLaunched` avant d’accéder à GMCM, et une même erreur SMAPI n’est plus recomptée à chaque actualisation du journal.
- **Comparaisons de performances plus prudentes.** Chaque lieu comparable pèse autant ; une différence de temps passé en ville ou à la ferme ne crée plus de faux gain. Les fenêtres qui se chevauchent, les options différentes, les scènes inconnues et les essais contradictoires sont signalés. Un coût non mesuré ne devient plus zéro ni une preuve contre un mod.
- **Graphiques cohérents avec la mesure choisie.** Unités, courbes, valeurs détaillées et exclusions suivent le même périmètre ; les trous de mesure restent visibles et les détails sont accessibles au clavier. Les résultats d'une ancienne sélection ne remplacent plus ceux de la sélection courante.
- **La légende au survol d'un graphique ne décale plus le contenu.** Sa ligne reste réservée, avec les textes longs limités à une ligne.
- **La carte « Environnement » lit les vrais fichiers Content Patcher.** Les commentaires avec fins de ligne Windows, les clés sans guillemets et les retours à la ligne bruts, acceptés par SMAPI, ne font plus déclarer illisibles des dizaines de packs ; les rares refus restants figurent dans une liste repliable.
- **La carte « Environnement » compte les fichiers inclus par Content Patcher.** Les inclusions `Include` sont suivies comme dans le jeu : le total passe d’environ 2 400 à 21 000 modifications déclarées sur le parc. Les fichiers inclus non lus sont comptés à part.

## [1.58.0] - 2026-10-05

### Added

- **Le balayage « Traductions FR » ne relance la recherche que pour ce qui a changé.** Un parc stable se relit depuis le cache en quelques secondes au lieu d'environ 90 minutes ; « tout re-balayer » reste au menu, et deux recherches en parallèle doublent la vitesse d'un passage complet.
- **Les traductions d'un mod au nom collé se retrouvent enfin.** L'index Nexus ignore le camelCase : `CarryableChests` ne rendait rien, « Carryable Chests » oui — 87 mods du parc étaient dans ce cas ; les suffixes d'archive (`Swim Mod-23169-…`) ne polluent plus la recherche.
- **Une traduction déclarée suit ses mises à jour.** Déclarée sur la fiche d'un mod, une traduction posée à la main entre dans le balayage « Traductions FR » et gagne la pastille de mise à jour ; la date Nexus est adoptée dès que la recherche retrouve sa version, et un dépôt depuis l'app remplace la déclaration.
- **Panneau flottant de suivi du benchmark.** Une fois le jeu lancé, un panneau flottant placé au-dessus de lui suit la série : chaque étape, son chrono, les jalons lus dans `loads.jsonl`, le verdict et l'arrêt.
- **Profil et sauvegarde choisis pour la mesure guidée.** La préparation indique sous quel profil jouer et quelle sauvegarde charger ; la sonde charge celle-ci d'elle-même à l'écran titre.
- **Menu « Rapport » dans l'en-tête de la page Diagnostic.**
- **La sonde en tête de la liste des mods.** Elle reste première quel que soit le tri, marquée « Sonde » sur sa rangée et sa carte, avec l'image de l'app ; sa fiche commence par un mode d'emploi, et elle ne peut pas être supprimée : une pause suffit.
- **La paire d'une mesure guidée terminée se sélectionne d'elle-même.** Une fois l'« après » terminé, sa paire avec l'« avant » s'affiche seule ; les côtés s'intitulent « Mesure « … » » ou « Session · … ».

### Fixed

- **Le décompte guidé suit le temps de présence réel.** Il ne répète plus « 5:00 · 5:00… », ne se fige plus, et les minutes passées hors du jeu ne l'épuisent plus (sonde 0.9.6 → 0.9.10).
- **L'auto-chargement de la sauvegarde d'une mesure guidée ne partait jamais.**
- **Le bouton « Re-balayer » re-balayait tout.** Un menu sans action propre ouvrait une liste dont l'unique élément était le passage complet ; le bouton principal retrouve son geste, et le passage complet se trouve derrière le symbole ⋯.

## [1.57.1] - 2026-10-03

### Changed

- **Carte « Chargements » : plus de fausses alertes.** Quand Content Patcher manque ou qu'aucun rappel d'asset n'a été vu, la carte n'affiche plus « ventilation indisponible » ni « rappels non mesurés avec cette version de SMAPI » ; ces messages sont réservés à une vraie panne (sonde 0.9.1).
- **Chargements plus rapides avec la sonde.** `gmcm-options.json` (4,4 Mo) ne se réécrit plus à chaque chargement de sauvegarde : une fois par session de jeu, sauf changement de mods ou de langue (sonde 0.9.1).

## [1.57.0] - 2026-10-03

### Added

- **Santé : les compteurs de « Problèmes détectés » mènent à leur bloc.** Un clic sur « non chargés », « dépendances » ou les autres déplie la carte et la fait défiler jusqu'au bloc, comme les tuiles des Alertes système.
- **Liste des mods : « Identifiant changé ».** Quand un auteur a renommé son mod et que l'ancienne et la nouvelle copie sont sur le disque, l'onglet Problèmes les réunit sous une puce ; chaque ligne dit si elle est l'ancienne ou la nouvelle, et où est l'autre.
- **Traduction de l'auteur contre la vôtre, à la mise à jour.** Quand une mise à jour apporte un `fr.json` différent de votre traduction, l'aperçu montre l'écart (clés différentes, clés que seul l'auteur traduit, les vôtres absentes) et propose : garder la vôtre, prendre celle de l'auteur, ou fusionner. Le fichier écarté reste récupérable.

### Fixed

- **Un mod renommé par son auteur se met à jour.** Quand un auteur change l'identifiant de son mod (Wallet Tools : `ThaleTheGreat` → `ThaleMagnus`), l'aperçu d'installation le dit et propose la mise à jour, réglages gardés — au lieu de poser la nouvelle version à côté, en pause.
- **Les mises à jour déjà installées sont signalées comme telles.** Une version annoncée par smapi.io mais déjà présente sous un nouvel identifiant, ou dans le mod qui a remplacé un ancien module (Kids for the School Tokens), est signalée sous sa ligne.

## [1.56.0] - 2026-10-03

### Added

- **La sonde StarHubFR livrée avec l'app.** La carte « Sonde » de l'onglet Performances l'installe ou la met à jour en un clic, après confirmation ; elle arrive comme un mod ordinaire de la liste, que l'on peut mettre en pause ou supprimer. Une mise à jour garde son `config.json`.

### Changed

- **Onglet Performances : la sonde d'abord.** La carte « Sonde » ouvre la page et réunit ses réglages : installation, mise à jour, place en tête du chargement.
- **Onglet Performances : la carte « Sonde » remplace la carte Profiler.** Elle dit si la sonde StarHubFR est installée, en pause ou active, et sa version. Elle déconseille d'installer le mod Profiler, qui fait le même travail avec un seuil et fausse les mesures de la sonde ; s'il est encore là, elle le signale.

### Fixed

- **« Ne plus charger la sonde en premier » est réversible.** Après ce choix, le bouton « Charger la sonde en premier » disparaissait pour de bon ; il reste désormais proposé dans la carte « Sonde », tant que la sonde est active.

## [1.55.0] - 2026-10-03

### Added

- **Raccourcis sur le clavier, la souris et la manette.** Le rapport dessine votre clavier de Mac (ISO ou ANSI), la souris et la manette ; chaque touche porte les réglages des mods actifs. Un clic liste les réglages et ouvre l'éditeur sur la bonne clé.
- **Profiler : détecté et guidé.** L'onglet Performances dit où en est le mod Profiler — absent (lien pour l'installer), en pause (bouton pour l'activer) ou actif (comment jouer la session qui remplira l'analyse).
- **Guide utilisateur.** Coexistence avec les autres gestionnaires, la convention `X` / `.X` des mods en pause, et la désinstallation propre de l'app : `GUIDE.md`, relié au README.

### Changed

- **L'application cachée dans une archive est nommée.** Une archive comme Stardew Save Launcher (113 Mo) n'installe plus son mod compagnon seul, en silence : StarHubFR refuse et dit que le vrai produit est l'application `.app`, le mod étant inerte sans elle.
- **Moins de faux conflits de raccourcis.** Une touche de modification que l'on maintient (Ctrl, Maj, Alt) ne compte plus, ni un raccourci qui n'agit qu'avec une touche d'activation non assignée, ni deux raccourcis qui n'agissent jamais au même moment (menu ou mode propre à un mod). Les mods écartés sont nommés.
- **Conflits avec le jeu jugés contre vos vrais contrôles.** Le rapport lit les options de votre dernière partie (`default_options`, remaps compris) au lieu des touches par défaut d'un clavier américain. Mailbox Menu et Let's Move It ne sont plus en conflit quand leur touche ne peut pas agir.
- **Manette désactivée dans le jeu : ses conflits ne comptent plus.** Ils restent listés, sans peser sur le verdict ; le rapport se met à jour après une partie. Les touches de débogage de Content Patcher ne comptent qu'avec `EnableDebugFeatures`.
- **Rapport de raccourcis repensé.** Rangé par gravité : verdict, ce qui est cassé, à faire, informatif. Les tuiles ouvrent leur groupe ; rouge pour un conflit entre mods, orange avec le jeu ; l'inventaire montre les raccourcis liés par défaut.
- **Rapport de raccourcis : accès direct au réglage, et export hors de l'app.** L'engrenage d'une ligne ouvre l'éditeur de configuration directement sur la clé visée, surlignée. Un bouton « Exporter » écrit le rapport complet en Markdown daté.
- **Exemples et gabarits ne comptent plus comme des mods.** Un `examples/` ou un `ContentPackTemplate/` sous un vrai mod n'est plus listé comme composant : la règle est copiée du code SMAPI, qui ne les charge pas non plus.

### Fixed

- **Éditeur de configuration : un raccourci ne se signale plus en conflit avec lui-même**, et Global Config Settings Rewrite n'est plus compté en conflit avec les contrôles du jeu qu'il remappe.
- **Raccourcis d'une seule lettre sous un nom d'action.** `Controls.Toggle = C` (Chests Anywhere) ou les déplacements ZQSD de Global Config Settings Rewrite manquaient au clavier et aux conflits : une lettre seule sous un nom comme Toggle, Move, Access ou Button compte désormais.
- **Raccourcis capturés sur un clavier AZERTY.** Appuyer sur A enregistrait `Q` : l'app suivait la position d'un clavier américain, alors que le jeu lit la lettre gravée. Les raccourcis capturés avant peuvent être sur la lettre voisine (A↔Q, Z↔W) : recapturez-les.

## [1.54.0] - 2026-10-02

### Changed

- **Dépendances manquantes : nommées et installables.** Un bouton de Gestion des mods ouvre le récapitulatif des dépendances requises absentes du disque, avec la page Nexus exacte de chacune (lue dans le dump en cache, sans réseau) et le téléchargement dans l'app sur un compte premium. Une archive téléchargée qui ne porte pas l'identifiant attendu est signalée au lieu d'être installée en silence. L'arbre de dépendances d'une fiche propose la page exacte sur une dépendance absente.
- **Mises à jour : un compteur à zéro dit d'où il vient.** L'en-tête affiche l'âge de la dernière vérification complète (« vérifié il y a 3 heures »). Il dit « Tout est à jour », en vert, seulement si aucun mod n'est resté sans verdict, et « jamais vérifié » quand aucune passe n'a abouti.
- **Journal des modifications, éditeur de config et chronologie repensés.** Une carte par version avec ses ajouts, modifications et corrections en pastilles ; l'éditeur de config porte l'en-tête commun et le choix Visuel/Code près du contenu, ses sections en cartes ; la chronologie d'une sauvegarde suit le même modèle.

### Fixed

- **Les dépendances facultatives écrites en texte sont reconnues.** Un `"IsRequired": "false"` entre guillemets était lu comme requis : *Vanilla Tweaks - Interface* affichait 9 dépendances manquantes qu'aucun mod n'exige. Il est lu comme SMAPI le lit.

## [1.53.0] - 2026-10-02

### Added

- **Impact de chaque mod.** Sur la fiche, une étoile à cinq axes (calcul par trame, plus long blocage, lancement, chargement de sauvegarde, allocations), une note /100 et ce que la pause rendrait ; l'historique garde la note de chaque version. Dans l'onglet Performances, le classement « Impact par mod ».
- **Relevé de santé de chaque mod.** L'onglet Santé de la fiche s'ouvre sur un verdict et huit vérifications (liste noire, chargement, smapi.io, journal, incompatibilités, raccourcis, travail en double, page Nexus) ; « Non vérifié » s'affiche quand la donnée manque, et un clic mène au détail.
- **Compatibilité en tête de la fiche.** L'onglet Aperçu réunit le verdict de smapi.io et ce que l'auteur dit de la compatibilité dans sa description.
- **Filtrer les problèmes par type.** En cadrage « Problèmes », des puces chiffrées (erreurs, avertissements, dépendances, sans identifiant, doublons, compatibilité, page Nexus) filtrent la liste.
- **Espace de traduction maximisé.** Dans l'onglet Traduction, le mode focus masque bandeaux et barre latérale (Échap pour sortir), et un bouton passe en plein écran.

### Changed

- **Statistiques à jour dès que le jeu est quitté.** L'impact par mod et l'onglet Performances intègrent la session terminée sans attendre un retour dans l'app.
- **Liens et boutons de l'onglet Performances reconnaissables.** Curseur en forme de main au survol, liens soulignés au survol et atténués au clic, aucun effet sur un bouton désactivé.
- **L'état de la sonde chargée en premier, bien visible.** La carte « Chargements » l'affiche dans un encadré coloré : active, effective au prochain lancement, en pause, ou non appliquée, avec le geste qui va avec (réessayer, retirer).
- **Fiche de mod en six onglets.** Aperçu, Santé, Dépendances, Traduction (toujours présent), Historique, Gestion ; les alertes ouvrent désormais la fiche sur Santé.
- **Alertes système en trois onglets.** Alertes, Raccourcis clavier et Conflits entre mods, chacun avec son compte : le rapport des raccourcis et le panorama des conflits ne sont plus des popups. Tuiles de gravité qui filtrent, barre de répartition, état vide expliqué.
- **Profils repensés.** Profil actif en en-tête, profils en cartes, couverture FR sur un anneau.
- **Sauvegardes du jeu et Quarantaine repensées.** Parties et dernière jouée en en-tête, liste et grille en cartes ; Quarantaine avec ses gestes en en-tête et des tuiles qui mènent à chaque section du rapport.
- **Sauvegardes des mods et Entretien repensés.** Un seul en-tête au-dessus des onglets, sauvegardes en cartes ; Entretien avec le total en en-tête et une carte « Stockage » (répartition, purge en un clic).
- **Accueil, Gestion des mods, Découvrir, Mise à jour des mods et Diagnostic repensés.** En-tête commun sur chaque page (poids du cadrage et profil actif, mises à jour en attente, version de SMAPI et date du journal), cartes sur une surface unique, commandes de Découvrir fixes.
- **Traductions FR, Réglages et Raccourcis repensés.** Anneau de répartition par statut qui mène à chaque section ; réglages en cartes à icône, ⌘, pour les ouvrir ; aide des raccourcis en touches en relief, rapport des mods chiffré.

### Fixed

- **Le `config.user.json` de SMAPI n'est plus écrasé.** Un fichier illisible était réécrit sans copie quand la sonde passait en tête ; il reste désormais intact, et l'échec s'affiche au lieu de passer sous silence.
- **Désactivations enchaînées respectées.** Désactiver plusieurs mods à la suite ne réactive plus un mod déjà mis en pause par ses dépendances, ni ces dépendances avec lui.
- **Barre latérale à largeur fixe.** Elle se replie toujours, mais ne se redimensionne plus à la souris.
- **Plus d'astérisques dans les descriptions Nexus.** Un gras traversé par un mot coloré ou souligné, ou un balisage d'auteur mal refermé, affichait ses `**` ; le texte est lu d'un seul tenant, et la mise en forme de l'auteur reste.
- **Infobulle du menu « … » des profils.** Elle disait « Renommer » pour six actions ; elle dit « Plus d'actions ».

## [1.52.0] - 2026-10-01

### Added

- **Chargement de chaque mod mesuré.** La carte « Chargements » sépare le chargement (DLL) et le démarrage de chaque mod ; avec votre accord, la sonde se charge en premier pour tout voir (sonde 0.9.0).
- **Démarrage de chaque mod mesuré.** La carte « Chargements » montre ce que chaque mod coûte au démarrage du jeu (`Entry`), sans série A/B, et la durée totale de ce démarrage (sonde 0.8.0).
- **Onglet « Performances » : avant / après.** Choisissez deux moments mesurés par la sonde : ce qui a changé, la fluidité minute par minute, le coût de chaque mod, et une analyse qui propose un geste réversible — mettre en pause, revenir à une version ou à un réglage d'avant.
- **Performances lisibles d'un coup d'œil.** Vert quand c'est mieux, orange quand c'est moins bien, toujours avec une flèche ; un écart dans le bruit reste gris. Les graphiques portent leurs unités (ms, FPS, min, ms/s), les sections sont encadrées, les changements en pastilles.
- **Temps de chargement.** En tête de l'onglet, la carte « Chargements » donne la durée du lancement et du chargement de sauvegarde, un verdict avant/après en couleur, les étapes en chronologie et les mods les plus lourds (sonde 0.6.2). Deux sessions de chaque côté pour trancher.
- **Benchmark des chargements.** Dans la carte « Chargements », un bouton enchaîne seul des lancements du jeu (chauffes puis A/B alternés), charge une copie de la sauvegarde, restaure l'état d'origine et rend un verdict. Un profil « BENCHMARK » (sonde, mods SMAPI de base, SkipIntro), créé à l'ouverture s'il manque, peut servir d'état de départ : la série l'active puis rétablit le parc ; pendant la série, SMAPI se lance sans fenêtre Terminal et le jeu passe au premier plan (sonde 0.7.0).
- **Mesure guidée.** Un clic prépare la mesure ; en jeu, la sonde (0.5.0) vous dit où rester et s'arrête seule quand la mesure est stable, après 5 à 15 minutes. L'onglet compare « avant » et « après » au même lieu, sans que vous ayez à compter.
- **Nettoyer les anciens fichiers d'un mod.** Dans sa fiche, l'historique propose de retirer ce que d'anciennes versions ont laissé : coché quand c'est identique à un fichier de l'auteur, décoché quand ce n'est que probable. Le dossier est sauvegardé d'abord.
- **La sonde StarHubFR et Profiler sont signalés comme incompatibles.** Actifs ensemble, chacun gonfle les temps que l'autre mesure : une alerte le dit, avec la raison, et l'activation de l'un avertit si l'autre tourne. Écartable comme toute incompatibilité.

### Changed

- **La vérification anti-malware ne relit que les mods changés.** Au lancement, seuls les mods modifiés depuis leur dernière vérification sont relus : 9 s sur un parc de 1 100 mods la première fois, moins d'1 s ensuite. Tout est relu quand la liste change ou chaque jour.
- **« Diagnostic & Performances » en onglets.** La santé SMAPI et la recherche guidée ont leur onglet, ouvert par défaut ; le journal a le sien, en pleine hauteur, avec l'état SMAPI en bandeau. Les liens « voir dans le journal » y mènent avec le filtre appliqué, et changer d'onglet ne perd ni filtre ni recherche.

### Fixed

- **Le retour depuis une fiche ramène d'où vous venez.** Ouverte depuis Performances, Mises à jour ou les alertes, une fiche se fermait sur la liste des mods ; le retour ramène maintenant à l'onglet d'origine, en un clic.
- **La liste des mods malveillants de SMAPI est vérifiée en entier.** Les fichiers piégés n'étaient jamais cherchés, et les entrées reconnues par l'empreinte du DLL étaient ignorées. Un mod légitime qui partage l'identifiant d'un reupload piégé n'est plus signalé.
- **Une mise à jour garde vos traductions rangées en dossier.** Un `i18n/fr/gui.json` (forme de SMAPI 4) était remplacé par la version de l'auteur quand l'historique ne permettait pas de trancher ; il est désormais gardé, comme un `i18n/fr.json`.
- **Le plafond de 30 images/s est reconnu.** Une paire bloquée à 33,3 ms se juge désormais sur le travail de chaque trame : un mod qui allège le jeu n'est plus annoncé « sans effet ».

## [1.51.0] - 2026-09-28

### Added

- **Les mises à jour trient les fichiers par provenance.** Ce que l'auteur a retiré d'un mod disparaît à la mise à jour ; vos ajouts, vos retouches et vos suppressions sont gardés. Chaque installation entre dans un historique visible dans la fiche du mod.
- **Curseurs, menus et libellés venus de GMCM.** Quand la sonde StarHubFR a tourné, l'éditeur de config reprend ce que chaque mod montre en jeu : un curseur borné pour les nombres, une liste pour les choix, le libellé et l'aide de l'option.
- **Recouvrements mesurés en jeu.** Quand la sonde StarHubFR a tourné, la feuille Conflits et la fiche d'un mod montrent ce que les mods de performance ont réellement modifié, et lequel modifie le code de l'autre, au lieu du relevé décompilé.
- **Mods de performance qui font le même travail.** La fiche d'un mod et la feuille « Conflits entre mods » signalent les paires actives qui patchent les mêmes méthodes (UltraSmooth, Radiance, Stardropium…), sans compter comme alerte.
- **Avertissements récurrents dans la carte de santé SMAPI.** Les mods dont le même avertissement revient souvent sont listés avec leur nombre de lignes, de messages différents et un exemple. Content Patcher y désigne le pack en cause. Ce n'est pas une alerte : la carte reste verte.

### Fixed

- **Une mise à jour ne remet plus les fichiers retirés par l'auteur.** Elle remettait ce qu'une version précédente livrait (23 assets de Wildroot Chronicles, le code source de FOTP) et figeait les traductions de l'auteur sur une vieille version.
- **La carte de santé SMAPI liste tous les mods de chaque section.** « Patched game code » ou « Broken mods » s'arrêtaient au premier mod. Un mod au nom entre crochets ([C#], [CP]…) s'ouvre depuis la carte et reçoit son historique d'erreurs. Fish Helper UI n'est plus désigné comme mod en erreur.
- **La recherche des mods garde le focus pendant la frappe.** Quand la fenêtre était juste assez étroite pour que l'en-tête passe sur deux lignes, taper pouvait faire sauter le focus hors du champ. Même correctif dans Découvrir et la vue d'ensemble des raccourcis.

## [1.50.0] - 2026-09-25

### Added

- **La fiche d'un mod montre sa description et son historique Nexus même sans clé API.** Quand la clé manque ou que le quota est atteint, l'app les demande à l'API publique de Nexus au lieu de s'en tenir à la description du manifeste.
- **« Sauvegardes de ce mod ».** Clic droit sur un mod, ou « … » sur sa fiche : ses sauvegardes d'installation s'ouvrent, filtrées et dépliées, pour revenir à une version d'avant.
- **⌘K active un profil.** Entrée sur un profil de la palette l'active, avec les mêmes vérifications que le bouton « Activer ».
- **Entrée valide l'installation** d'une archive, puis referme le bilan.
- **Diagnostic : les mods jugés cassés par smapi.io ont leurs actions** — ouvrir la fiche, suivre le lien proposé (version non officielle, remplaçant), voir leurs lignes du journal.
- **Taille du texte réglable** (Réglages › Affichage : Normale, Grande, Très grande). L'app suit aussi « Réduire les animations » et « Augmenter le contraste » de macOS.
- **Écran des raccourcis clavier.** Icône clavier au pied de la barre latérale, ou ⌘/ (menu Aide) : tous les raccourcis de l'app, groupés, touches en pastilles.
- **La liste des mods se parcourt au clavier.** Tab passe de la barre latérale à la page ; dans la liste, ↑ ↓ déplacent la sélection (la page suit), Début et Fin vont aux bouts, Entrée ouvre la fiche.
- **VoiceOver nomme les boutons à icône et les interrupteurs.** 31 boutons à icône seule et 11 interrupteurs n'avaient pas de nom lisible ; ils annoncent désormais leur action ou le réglage qu'ils changent.

### Changed

- **Archives Nexus regroupées par mod** (Entretien) : les versions conservées d'un même mod se rangent sous son nom, la plus récente en tête, avec leur date.
- **La taille du texte s'applique partout.** Les libellés qui gardaient une taille fixe (fiche mod, installation, recherche guidée, sauvegardes d'installation, santé SMAPI…) suivent désormais le cran choisi dans Réglages › Affichage.
- **Réglages réorganisés.** Trois onglets (Jeu, Mods & contenu, À propos) au lieu d'une longue page ; chaque réglage affiche son explication sous son titre ; la clé Nexus passe en tête, et « ajouter une clé API » depuis Découvrir y mène directement.
- **Les actions ponctuelles quittent les Réglages** : dossier et zip des parties dans Sauvegardes du jeu ; « Vider les mods désactivés » (avec confirmation) et zip du dossier Mods dans Entretien.
- **Le journal des modifications passe au pied de la barre latérale**, en icône à côté de celle des raccourcis clavier ; il reste dans le menu « Aller » et la palette ⌘K.
- **Couleurs d'état harmonisées.** Sur la liste et les cartes, une anomalie grave s'affiche en rouge et un avertissement en orange, comme sur la fiche ; les mises à jour passent en bleu sur la page Mises à jour.

### Fixed

- **L'onglet Dépendances d'une fiche ne répète plus les dépendances partagées.** Chacune n'apparaît qu'une fois, au niveau le plus proche du mod ; sur un parc réel, une fiche affichait 1 873 lignes pour 125 dépendances.
- **La confirmation de suppression d'un mod ne parle plus de suppression définitive** : le mod part dans la corbeille des mods (Entretien), d'où il se restaure. Les boutons « Remettre » de la corbeille deviennent « Restaurer ».
- **Supprimer un mod ne fait plus apparaître d'erreur dans SMAPI.** La corbeille quitte le dossier Mods pour `_StarHubFR_Corbeille`, à côté ; les anciennes y sont déplacées. Le badge de la Quarantaine compte à nouveau ses fichiers (il affichait toujours 0).
- **Les mods déjà remplacés ne sont plus signalés cassés.** smapi.io juge un mod par son identifiant : quand la version installée est la version non officielle recommandée (ou plus récente), ou le mod de remplacement proposé, l'alerte se tait — 7 faux signalements sur 9 sur un parc réel.
- **Les tuiles de l'accueil ne tronquent plus leur libellé.** « Mise à jour des mods » se lisait « Mise à jour d… » en fenêtre étroite ; le libellé se resserre légèrement au lieu d'être coupé.
- **L'en-tête de la gestion des mods tient en fenêtre étroite.** Les filtres débordaient, « Installer » était coupé et le poids s'écrivait à la verticale ; les rangées passent sur deux lignes quand il le faut.
- **Les lignes de mods ne sont plus coupées en fenêtre étroite.** Leurs informations passent à la ligne, colonnes alignées, au lieu de déborder des deux côtés ; une catégorie longue ne fait plus déborder les filtres.
- **Les boutons de la Quarantaine et les liens Nexus de la fiche restent lisibles en fenêtre étroite** : ils passent en icônes avec infobulle au lieu d'être coupés.
- **La page Diagnostic & Performances tient en fenêtre étroite.** Les filtres des journaux ne s'écrivent plus lettre par lettre, et les textes de la carte de santé et de la recherche du mod responsable ne sont plus coupés.
- **Toutes les rangées de boutons tiennent en fenêtre étroite** : recherche du mod responsable, éditeur de configuration, Découvrir, traduction installée sur la fiche passent sur deux lignes au besoin. L'onglet « Journal des modifications » de la fiche devient « Historique ».

## [1.49.0] - 2026-09-25

### Added

- **Un mod signale sa mise à jour.** Pastille « ↑ version » sur sa ligne et sa carte, filtre « Mises à jour » dans la liste, et bandeau en tête de fiche avec les mêmes gestes que la page Mises à jour (MàJ Premium, page Nexus, « Je l'ai déjà », veille).
- **La fiche d'un mod dit tout de suite ce qui ne va pas.** Un bandeau sous l'en-tête résume erreurs, dépendance manquante, doublon ou incompatibilité ; l'onglet État reprend ce résumé, et chaque dossier d'un doublon s'ouvre dans le Finder ou sur sa fiche.
- **La fusion entre traducteurs.** Un lot reçu se relit contre l'état complet du mod : les nouvelles traductions sont écrites d'un coup, les divergences arbitrées côte à côte (« garder le mien » / « prendre le sien »), les traductions identiques ignorées sans bruit. L'anglais est revérifié au moment d'écrire : une ligne modifiée entre-temps est abandonnée et nommée, jamais écrasée.
- **Un lot ZIP pour un traducteur extérieur.** L'encart de « Traductions FR » exporte plusieurs mods dans un seul ZIP (un JSON par mod, le format déjà lu par un assistant IA) et fusionne en retour un ZIP ou un JSON isolé, chaque lot étant dirigé vers son mod ; un mod absent du parc est nommé, sans bloquer le reste.
- **Nouvelle page « Traductions FR »** : les traductions françaises disponibles sur Nexus pour tous vos mods, y compris ceux en pause, et les mises à jour de celles déjà installées. La recherche part d'un bouton, suit le lien « requis par » de Nexus puis le nom, et signale ce qui ne vient que du nom.
- **Le rapport de raccourcis liste tous les raccourcis de vos mods actifs**, pas seulement les conflits : filtre tous / liés / en conflit / non assignés, recherche par mod, réglage ou touche, et accès direct à la config de chaque mod.
- **Audit de Keybind Radar et SaveSaver**, deux mods récents qui touchent aux raccourcis et aux sauvegardes, mesurés sur le parc et vos sauvegardes. Il en sort cinq nouveaux points dans la ROADMAP : avertir à la bascule d'un mod dont les données dorment dans une partie, audit de sauvegarde en lecture, nettoyage guidé, signal de conflit pendant la capture d'un raccourci, filtres du rapport.
- **Le bilan de mise à jour nomme les données de mods remises en place.** Chaque fichier replacé dans le mod (`‹sauvegarde›_SaveData.save` et semblables) est listé sous son nom. Un réglage nouveau — « Remettre les données des mods après une mise à jour », actif par défaut — permet de ne pas les remettre : elles restent alors dans la sauvegarde d'installation, et le bilan le dit.
- **Mettre un mod en pause chiffre ce qu'il a laissé dans vos sauvegardes.** Si des empreintes du mod (pack compris) y dorment, la bascule est suspendue derrière un avertissement chiffré par partie — objets, bâtiments, clés de données. Confirmer poursuit ; annuler ne touche à rien. Activer un profil ou « Tout désactiver » affiche le même avertissement.
- **La fiche d'une sauvegarde nomme les mods en pause qui y ont laissé du contenu** — objets, bâtiments, données — et chaque ligne ouvre la fiche du mod.
- **Un raccourci capturé dit tout de suite s'il est déjà pris.** Dans l'éditeur de config, la touche pressée est comparée à toutes les liaisons des autres mods actifs : « lié à {mod} ({réglage}) » s'affiche sous le champ dès la capture, même quand un seul autre mod la porte.
- **Nettoyer une sauvegarde des données de mods disparus.** Un bouton « Nettoyer… » sur la fiche montre clé par clé ce que des mods désinstallés y ont laissé, crée une sauvegarde de sécurité, puis retire ces clés. Rien ne s'écrit si une étape échoue.
- **Les listes déroulantes de l'éditeur de config affichent les libellés du mod**, traduits quand le mod l'est : « Coffres dans l'emplacement actuel » plutôt que `CurrentLocation` (Chests Anywhere). Couvre 617 listes de packs Content Patcher et les mods C# qui publient ces libellés.

### Changed

- **Les boutons restent lisibles en fenêtre étroite** : barre d'actions et bandeau de mise à jour de la fiche, gestes de la page Mises à jour et filtres de la liste passent en icônes (titre en infobulle) plutôt que de se tronquer.
- **La fiche d'un mod montre sa couverture française** en tête, avec la même pastille « FR x % » que la liste.
- **La barre d'actions de la fiche va à l'essentiel** : l'interrupteur et les réglages du mod en tête, favori et « à écarter » en icônes, signaler et Finder rangés dans « … ».
- **Le plus grave d'abord.** L'onglet État d'un mod montre erreurs et incompatibilités avant les conflits de raccourcis et la traduction ; la page Mises à jour ouvre sur la liste qui permet d'agir, le relevé du journal SMAPI vient ensuite.
- **VoiceOver annonce les boutons destructifs** : suppression, purge et retrait (Entretien, corbeille, fiche d'un mod, éditeur de sauvegarde) portent désormais le rôle destructif, pas seulement la couleur rouge. Supprimer une archive Nexus demande désormais confirmation.
- **Écran de lancement plus compact** : environ deux tiers de sa taille d'avant, la fenêtre épouse la carte.
- **« Stardew Valley Thai » disparaît des extensions principales** dans les Réglages.
- **L'accueil va à l'essentiel** : lancer le jeu, ce qui l'empêche et les compteurs d'attention. « Infos sur l'appli » et « Extensions principales » ne restent qu'aux Réglages. Le bandeau Nexus revient en tête, avec votre avatar Steam, votre nom et la version.
- **Une seule page « Sauvegardes des mods »** : segments Installations, Configuration et Fichiers récupérables, au lieu de deux entrées et d'une feuille. Les fichiers récupérables incluent tous les fichiers dont il n'existe qu'une copie, mods désinstallés compris ; l'Entretien y renvoie.
- **Le changelog de l'app ne montre plus que les deux dernières versions**, sans le préambule.

### Fixed

- **Le badge « Quarantaine » lit la quarantaine réelle.** Une analyse qui ne met rien en quarantaine effaçait le badge pendant que la quarantaine précédente dormait toujours dans le dossier du jeu ; le compte se lit maintenant sur le disque.
- **Le badge « Mises à jour » ne compte plus une mise à jour déjà faite.** Le relevé SMAPI date du dernier lancement du jeu ; chaque entrée est confrontée à la version installée, et celle que le disque couvre déjà sort du compte comme de la page Mises à jour.
- **« Vider les mods désactivés » passe par la corbeille des mods.** Le lot ne s'efface plus sans retour : « Tout remettre » le rend d'un geste depuis Entretien, avec ses réglages et ses traductions.
- **Le journal garde les erreurs de démarrage de SMAPI après « Effacer ».** Les nouvelles lignes de l'app faisaient disparaître les premières lignes SMAPI, « Skipped mods » compris, jusqu'à la relecture suivante.
- **La corbeille purge aussi les mods livrés en lecture seule.** Purger un tel mod ou vider la corbeille échouait sur une erreur de permission, et le vidage s'arrêtait au premier.
- **Le profil actif ne se vide plus quand le disque du jeu disparaît.** Une fois le disque externe éjecté, « Tout activer / désactiver » échouait puis recopiait une liste vide dans le profil actif. Une lecture impossible de `Mods/` n'est plus jamais adoptée.
- **« Jusqu'à la prochaine version de Stardew » tient sa promesse.** Mise en veille avant toute lecture du journal SMAPI, la mise à jour se réveillait dès la première lecture, sans que le jeu ait changé. Elle attend désormais une vraie nouvelle version.
- **Un favori ne reste plus orphelin.** Un mod disparu hors de l'app gardait son favori ou sa marque « à écarter » : le badge Favoris comptait une ligne de trop, et rien ne pouvait la retirer. L'écran Entretien les nettoie désormais, et supprimer un mod déjà absent les efface.
- **Les requêtes GraphQL de la recherche « Traductions FR » abandonnent après 20 s** au lieu de 60 : la progression ne se fige plus une minute sur un mod lent.
- **« Arrêter » clôt la recherche « Traductions FR » tout de suite**, même au milieu d'une requête Nexus ; la trace suit chaque mod.
- **La page « Traductions FR » juge chaque résultat.** Le lien « requis par » de Nexus ramène aussi les traductions d'autres mods, et le tag French seul fait passer des mods écrits en français pour des traductions : « confirmée » si le titre nomme le mod, sinon « à vérifier ».
- **Une traduction qui couvre plusieurs composants d'un pack** (Cape Stardew FR) est enregistrée comme traduction, et non plus comme supplément : la page « Traductions FR » la voit installée et en suit les mises à jour.
- **Une traduction téléchargée depuis Nexus va dans le bon mod et le bon dossier.** Le mod pour lequel la page « Traductions FR » a trouvé la fiche est proposé en premier ; un `fr.json` livré seul va dans `i18n/`, ou dans le sous-dossier français quand le mod range ses traductions par dossier (sans quoi SMAPI ignorait toutes ses langues).

### Removed

- **Le hub de traductions thaïes** : il n'était plus accessible depuis la création du fork ; sa place dans la barre latérale revient à « Traductions FR ».

## [1.48.0] - 2026-09-18

### Added

- **Choisir le dossier du jeu lance la vérification des mises à jour.** Un dossier différent, c'est un autre parc : le contrôle part sans attendre, une fois les mods relus. Le même dossier garde la règle des 12 h, et l'option des Réglages continue de primer.

### Fixed

- **On choisit enfin l'application du jeu dans le sélecteur de dossier.** `Stardew Valley.app` apparaissait grisé : l'app descend maintenant seule jusqu'à `Contents/MacOS`, que vous désigniez le bundle, le dossier Steam ou `Mods/` lui-même. Le dossier `Mods` est créé s'il manque.
- **Un dossier qui n'est pas le jeu est signalé, et n'est plus accepté en silence.** Désigner le dossier qui *contient* vos jeux laissait l'app chercher des mods dans le vide ; elle le dit maintenant, et n'y crée rien.
- **Le vérificateur de raccourcis ne soupçonne plus les mods de remap.** Global Config Settings Rewrite pose Tab sur l'échange de barre : c'est sa fonction, pas un conflit avec le jeu. Les vrais chevauchements restent signalés, et le rapport nomme le mod écarté.

## [1.47.0] - 2026-09-15

### Added

- **Les raccourcis se règlent à la touche dans l'éditeur de config :** on clique, on presse la combinaison, Échap annule — fini le champ texte libre pour les 466 réglages que le scanner reconnaissait. Sur AZERTY, l'app montre votre touche (« a · Q ») ; la valeur inchangée garde l'orthographe exacte du fichier.
- **Les conflits de raccourcis se voient dans l'éditeur :** sous un réglage de touche, « Conflit avec X (réglage) » quand un autre mod partage la combinaison, « un contrôle du jeu » sinon — l'écran de conflits de Modern Config Menu, repris à notre façon.
- **Les choix connus deviennent des listes déroulantes, même sans schéma.** L'app lit les enums dans la DLL de chaque mod (« Placement rule » : Strict, Loose ou Anarchy) ; les nouveaux mods et les mises à jour sont couverts dès l'ouverture, sans mise à jour de l'app. La valeur inchangée garde l'orthographe du fichier.

## [1.46.0] - 2026-09-15

### Added

- **Un mod signalé comme malveillant par SMAPI se voit maintenant avant de lancer le jeu.** L'app lit la liste noire officielle, la croise avec vos mods, et l'annonce en tête des alertes système avec un bandeau rouge sur la fiche. Elle ne supprime rien : elle dit quoi faire.

### Fixed

- **Mettre à jour un mod ne lui fait plus perdre ses données de partie.** Seuls `config.json` et les fichiers de langue revenaient ; les `*_SaveData.save` de FarmTypeManager et les autres restaient dans la sauvegarde. Ce que la nouvelle version ne livre pas revient désormais, et le bilan le dit.

## [1.45.0] - 2026-09-14

### Added

- **Les mods dont la page Nexus a été masquée ou supprimée se voient désormais.** Badge à côté du nom dans la liste et la grille, bandeau sur la fiche, détail au clic : l'auteur a masqué la page (elle peut revenir) ou celle-ci n'existe plus. Ces mods apparaissent aussi au filtre « Problèmes », et la vérification note dans son journal les pages qui ne répondent plus.

### Changed

- **Les grandes vues restent dans leur cadre.** `MainView` et `SavesView` sont découpées à leur tour (la page, ses composants, l'éditeur de partie dans des fichiers dédiés), et le vérificateur de conventions refuse désormais qu'une vue dépasse 1 500 lignes — `ModListView` et `ModDetailView` l'ont déjà prouvé.

## [1.44.0] - 2026-09-14

### Added

- **Un mod dont le nom est déjà pris se signale dès l'aperçu d'installation.** Installer un second mod sous un nom déjà occupé écrasait l'autre en silence. L'aperçu propose désormais : ignorer, écraser l'occupant avec sauvegarde, ou installer sous un autre nom.
- **La sortie complète de l'installateur SMAPI est conservée** dans `smapi-installer-last.log`, et son chemin est annoncé dans les Journaux quand une passe échoue : l'app n'en montrait qu'une ligne.

### Fixed

- **L'installation de SMAPI depuis l'app ne s'arrête plus à moitié.** Le processus de l'installateur était lancé sans `PATH` : il ne trouvait plus `chmod`, s'arrêtait après avoir remplacé le lanceur du jeu, et laissait le jeu non démarrable. Cassé depuis le 2026-09-07.
- **Une désinstallation n'annonce plus une installation.** L'écran disait « Téléchargement de SMAPI… », « Préparation de l'installation… », et un échec y était présenté comme « Erreur d'installation ». Ses quatre étapes parlent maintenant de désinstallation, le mot « téléchargement » compris.
- **L'application d'un profil ne gèle plus l'interface.** Le rescan complet du parc qui suit l'application repartait sur le fil principal — plusieurs secondes de blocage sur un grand parc ; il tourne désormais en tâche de fond.
- **Deux traductions lancées en même temps ne se partagent plus la réponse.** La dernière réponse de DeepL était une variable partagée : deux traductions simultanées pouvaient déposer le texte de l'une dans l'autre.

### Changed

- **L'app tourne en mode Swift 6.** Le mode le plus strict du langage : toute donnée échangée entre fils déclare sa sûreté, vérifiée à la compilation et à l'exécution. Les deux gros travaux de fond — bascule en masse, application de profil — sont réécrits autour d'un canal d'événements testé.

## [1.43.2] - 2026-09-12

### Added

- **Les dossiers de `Mods/` sans aucun manifeste sont signalés.** Dossiers d'outils, installations cassées : l'onglet Quarantaine les liste désormais sous « Dossiers sans manifeste — laissés en place », avec un bouton pour les révéler dans le Finder. Rien n'est déplacé automatiquement.

### Changed

- **La recherche de la liste ne ralentit plus la frappe sur les grands parcs.** Chaque lettre relançait l'inférence des tags de tous les mods — environ 150 recherches de mot entier par mod, sur le nom, l'identifiant et la description. Le tag se calcule désormais une seule fois, à l'analyse.

- **Le compteur de l'écran de lancement compte les mods trouvés, et non plus les entrées de `Mods/`.** Pendant l'analyse, il monte désormais vers le chiffre que la liste affichera — les dossiers d'outils et les packs sans manifeste ne gonflent plus un total que rien ne rattrapait (961 sur l'écran de lancement pour 956 dans la liste).

- **La suppression des mods désactivés annonce combien de dossiers partent.** La confirmation disait « tous les mods désactivés » sans le nombre, alors que le geste est définitif et qu'il peut emporter des centaines de dossiers. Et le bouton ne pose plus la question quand il n'y a rien à supprimer.

### Fixed

- **L'installation ne refuse plus un manifeste que le jeu charge.** Quatre formes tolérées par SMAPI — clé sans guillemets, guillemets simples, hexadécimal, `Infinity` — écartaient encore un mod à l'installation, la réparation ou le renommage. Aucun mod du parc n'est écrit ainsi : la correction vaut pour les prochains.

- **Les trois derniers verts d'état « installé » rejoignent le vert de l'application.** Les greffes et suppléments installés, et la mention « traduction en place » de la fiche d'un mod, portaient encore le vert système — le même écart de teinte que celui corrigé sur la fiche d'un pack.

- **Le report de clés renommées atteint les mods traduits en sous-dossiers.** Un mod dont les traductions vivent dans `i18n/fr/` plutôt que dans un `fr.json` était ignoré sans un mot, et l'écran concluait « rien à reporter ». Cinq mods du parc étaient dans ce cas.

- **Deux mods homonymes ne changent plus de place d'une vérification à l'autre.** La liste des mises à jour les départage désormais par identifiant, là où leur ordre dépendait de ce que le tri rendait ce jour-là.

## [1.43.1] - 2026-09-10

### Fixed

- **« Installé » s'affiche désormais dans un seul vert.** La pastille d'un composant de pack, le badge d'état de la liste des mises à jour et le badge « Installé » de Découvrir employaient un vert différent de celui du reste de l'application ; l'écart se voyait côte à côte sur la fiche d'un pack.

- **La date d'installation d'un mod ne se perd plus au redémarrage.** Deux analyses simultanées du dossier Mods pouvaient laisser sur le disque un registre en retard sur ce que la session avait constaté ; les mods concernés passaient ensuite pour « installés aujourd'hui ».

## [1.43.0] - 2026-09-10

### Added

- **StarHubFR ne partage plus ses données avec l'application dont il est le fork.** Installées côte à côte, les deux écrivaient au même endroit : le même domaine de préférences — 45 clés, dont le registre d'installation, les profils et le dossier du jeu —, la même entrée du Trousseau pour la clé Nexus, le même enregistrement `nxm://`, et le même dossier Application Support. Les données vivent désormais sous `StarHubFR/`, les préférences et le Trousseau sous une identité propre (`com.mrbabilo.StarHubFR`), et ce que l'ancienne version avait écrit est repris au premier lancement plutôt que laissé derrière. L'application d'origine garde les siennes. Les sauvegardes de mods ont suivi elles aussi : plus rien ne reste dans l'ancien dossier.

### Changed

- **Le démarrage est plus rapide.** L'analyse du journal SMAPI — l'étape la plus longue du lancement — passe de 9,4 à 5,4 secondes sur un journal de 10 Mo.

### Fixed

- **L'écran de démarrage ne se fige plus.** La barre s'arrêtait plusieurs secondes sur un compte incomplet (« 949/957 »), puis disparaissait avant d'être pleine. Elle avance désormais sans interruption, va jusqu'au bout, et nomme ce qu'elle fait : lecture du journal SMAPI, registre des mods, recherche de doublons.

## [1.42.0] - 2026-09-10

### Added

- **Navigation au clavier.** ⌘1 à ⌘9 mènent aux neuf premières pages, un menu « Aller » les affiche, et ⌘K ouvre une palette pour rejoindre un mod, un profil, une sauvegarde ou une page en tapant son nom — accents et abréviations tolérés (« cp » trouve Content Patcher).

- **⌘F place le curseur dans le champ de recherche.** Les sept écrans qui en portent un — mods, découvertes, journaux, sauvegardes, entretien, hub de traduction — y répondent du même geste ; plus besoin d'attraper la souris pour chercher parmi 966 mods.

## [1.41.1] - 2026-09-09

### Fixed

- **« Vérifier les mises à jour » fonctionne de nouveau.** Le premier contrôle au lancement laissait l'écran À propos bloqué sur « Vérification… », bouton grisé, pour toute la session.

- **La fenêtre de bilan se ferme quand on la ferme.** « Terminé » laissait une fenêtre vide à refermer à la main, et « Archive suivante » la laissait flotter derrière la feuille rouverte.

- **Un dépôt de plusieurs archives ne saute plus la deuxième.** Après l'installation de la première, l'archive suivante était retirée de la file sans jamais être analysée — et le compte annoncé était faux d'une unité.

## [1.41.0] - 2026-09-09

### Added

- **L'app sait quand une nouvelle version sort.** Au lancement, StarHubFR consulte la dernière version publiée sur GitHub et vous prévient : un bouton ouvre la page, « Plus tard » la passe sous silence jusqu'à la suivante. L'état et la vérification manuelle se trouvent dans Réglages → À propos.

- **Le bilan d'installation devient une fenêtre à part, redimensionnable.** Résumé chiffré en tête (mods, clés à traduire, options), liste des mods installés et écarts par mod ; « Voir la fiche » n'oblige plus à tout refermer, et un dépôt multiple s'enchaîne depuis le bilan.

### Changed

- **La feuille d'installation gagne de la place.** Plus large, plus haute, zone de dépôt plus accueillante : l'analyse d'un pack — liste des mods, dépendances, avertissements — respire enfin.

## [1.40.0] - 2026-09-09

### Added

- **Les archives Nexus peuvent être conservées, si vous le demandez.** Une fois activée dans les Réglages, la fonction garde le fichier servi par Nexus après chaque installation réussie : un mod supprimé se réinstalle depuis l'écran Entretien, sans réseau et dans sa version exacte. Désactivée par défaut, limitée par une durée de conservation, et son poids est affiché avec le reste.

- **Une ferme ajoutée par un mod a enfin sa vignette.** Les sauvegardes dont la ferme vient d'un mod affichaient un glyphe sur fond neutre, au milieu de sept illustrations — la case se lisait comme celle qui manque. Une neuvième image générique prend sa place, au même format que les autres.

### Changed

- **Les journaux parlent la langue de l'app.** Filtres, barre d'outils et lignes de journal reprennent les tailles, espacements et couleurs du système de design — le monospace y entre pour la première fois. Un état vide dit désormais s'il est vide *parce qu'un filtre exclut tout*, et propose de le lever.

- **Les Réglages se lisent par nature.** Onze sections à la suite deviennent quatre groupes titrés — Jeu, Mods & contenu, Données & stockage, À propos — et le groupe Jeu suit l'ordre des gestes : on choisit un dossier de jeu, puis on installe SMAPI dedans, puis on lance. Tailles, espacements et couleurs passent au système de design.

- **Le hub de traduction rejoint le système de design.** L'écran de diff, l'éditeur, les lots, l'index des sections et la comparaison de récupération reprennent les tailles et les espacements de l'app — les clés i18n gardent leur monospace, les compteurs leurs chiffres alignés.

- **La liste des mods affiche 12 mods par page**, au lieu de 15.

### Fixed

- **Les infobulles de la barre d'outils des journaux s'affichent enfin.** Défilement automatique, copier, grouper par mod et recharger sont quatre boutons sans libellé dont l'aide au survol était la seule explication — leur zone sensible était trop petite pour que macOS la déclenche.

### Removed

- **Trois images mortes quittent l'application.** `green_button`, `wood_button` et `wood_panel` étaient embarquées depuis le premier commit sans qu'aucune ligne de code ne les charge.

## [1.39.0] - 2026-09-09

### Added

- **L'éditeur de config des mods C# parle leur langue.** Les options d'un `config.json` sans schéma s'étiquettent avec les libellés que le mod publie dans son `i18n/` — en français quand il est traduit, champ par champ — au lieu d'afficher la clé brute. L'aide du mod (`description`, `tooltip`) suit ; quand aucun libellé ne correspond, la clé brute reste affichée.

- **Le rapport de raccourcis voit ce qu'il ne voyait pas.** Les co-déclenchements au geste long (`F8` se déclenche aussi quand `Ctrl + F8` est maintenu) ont leur section ; les collisions **manette** (`LeftStick` partagé par deux frameworks) ont leur catégorie, à part du clavier ; et les raccourcis d'un mod **en pause** ne sont plus invisibles — les collisions qui naîtraient à sa réactivation sont annoncées d'avance, hors du compte des problèmes avérés.

- **Une suppression de mod s'annule.** « Supprimer » met le mod en corbeille — `Mods/_Trash_<horodatage>/`, invisible de la liste comme de SMAPI — au lieu de l'effacer. L'écran Entretien la liste : « Remettre » ramène le mod désactivé (il se réactive depuis la liste), « Supprimer » et « Vider la corbeille » effacent pour de bon, après confirmation. Rien n'est jamais purgé automatiquement, et la quarantaine du réparateur — même préfixe, autre usage — n'est pas touchée par la corbeille.

## [1.38.2] - 2026-09-09

### Changed

- **L'audit optimisation & sécurité (F2) est complet.** Ses tranches sont toutes passées : écritures (grille Vortex passée sur les 151 sites, zéro défaut), extraction d'archives (la prémisse du zip-slip de l'audit d'août est réfutée — l'`unzip` macOS actuel neutralise lui-même les composantes `..`, écrites avec `/` comme avec `\`, et ampute les chemins absolus ; la garde pré-extraction reste posée pour les outils tiers), perf & concurrence (cache de manifestes verrouillé des deux côtés ; index de dépendances sûrs par confinement au fil principal, invariant documenté ; la progression du scan est déjà limitée en fréquence — la note qui disait le contraire est corrigée). Zéro nouveau défaut ; les correctifs de latence restent portés en F3.

### Fixed

- **Le dossier d'une traduction déposée part avec elle.** L'archive Nexus vivait dans un dossier temporaire dont seul le fichier était effacé : chaque traduction déposée depuis Nexus laissait un dossier vide derrière elle. Il part désormais entier, comme à la fermeture d'une feuille d'installation de mod.

- **Changer de conjoint dans une sauvegarde ne corrompt plus le nouveau.** Le tag indiquait « marié » mais l'amitié restait « Friendly »/« Dating » ; le nouveau conjoint est désormais promu lui aussi, avec sa date de mariage, et l'ancien est démis comme avant.

- **Deux opérations de sauvegarde ne peuvent plus s'entrelacer.** L'édition et l'inventaire rejoignent le verrou des autres opérations ; et la feuille de duplication ou de branchement ne se ferme plus sur un échec — on peut réessayer.

- **Une URL en tête d'erreur SMAPI n'est plus prise pour un nom de mod.** « https://… » passait l'heuristique d'imputation : la ligne tombait sur un faux mod au lieu du bon.

## [1.38.1] - 2026-09-08

### Fixed

- **Le delta d'une mise à jour lit les i18n comme le jeu.** Commentaires et virgules finales — un fichier EN/FR sur deux sur le parc — faisaient disparaître le composant du relevé : compteurs gonflés dans les deux sens, alors que l'onglet diff était juste. `config.json` reste lu strictement, comme le jeu.

- **« Voir la fiche » depuis l'écran d'installation ouvre vraiment la fiche.** Demandée depuis l'onglet Mods, elle n'était jamais traitée et surgissait plus tard, au prochain changement d'onglet. Elle s'ouvre sur place ; le canal ne sert qu'aux vrais changements d'onglet.

- **Le report de renommages dit la vérité.** Les paires de config, issues de la seule heuristique de nom, portent le point creux « à vérifier » plutôt que le vert ; et un report annulé par sécurité — fichier changé ou illisible — ne se cache plus derrière « Rien à reporter ».

- **La fiche d'un gros delta ne gèle plus.** La lecture disque et l'appariement des renommages se rejouaient à chaque rafraîchissement, Levenshtein compris ; ils sont désormais mémoïsés et pré-filtrés par longueur.

- **Supprimer un pack efface le delta de ses composants.** Les fiches d'une réinstallation ressuscitaient l'analyse d'une mise à jour passée, boutons « Reporter » compris.

- **Les composants des packs entrent dans la réconciliation.** Les sous-mods imbriqués, jusqu'à la profondeur du scan, portent leurs clés dans le delta ; un renommage qui change de composant n'est plus appliqué au mauvais fichier — il est annoncé, à faire dans le diff.

## [1.38.0] - 2026-09-08

### Added

- **Ce que change une mise à jour de mod est enfin annoncé.** Options de config ajoutées ou retirées, textes à traduire, traductions de l'auteur écartées, clés orphelines — signalés à l'installation et sur la fiche du mod, avec les outils à portée de bouton. Les clés renommées se réconcilient : traduction ou réglage reportés, jamais écrasés.

### Fixed

- **La barre latérale garde son pied en fenêtre réduite.** La pile de hauteur fixe coupait d'abord le pied — poids de `Mods/`, thème, langue — dès que la hauteur manquait. Les groupes de navigation défilent désormais dans une zone dédiée ; le compte et les réglages restent épinglés.

- **La liste « à écarter » survit au redémarrage.** La marque était bien écrite mais jamais relue au lancement : à chaque ouverture, la liste repartait à vide. Elle est chargée au démarrage comme les favoris, dont elle reprend tout le reste.

- **L'anglais d'un mod ne se fige plus à la mise à jour.** La préservation restaurait `i18n/default.json` et `i18n/en.json` de l'ancienne version par-dessus la neuve : le texte anglais d'un mod mis à jour ne bougeait jamais. Seul le français de l'utilisateur reste protégé — la sauvegarde manuelle garde tout.

### Changed

- **Le téléchargement Nexus s'affiche en volet coulissant.** La barre de progression devient une fenêtre temporaire au bas de la barre latérale : elle glisse à l'écran au démarrage, sur un fond translucide, et repart en glissant à la fin.

- **L'écosystème de mesure du jeu est cartographié.** Les analyseurs de performance embarqués dans les mods — `us_analyze` (UltraSmooth), FrameCost (SDV-Radiance), `[BigLoop]` (Profiler) — sont documentés : ce qu'ils mesurent, ce qu'ils n'attribuent pas, et la forme de leurs rapports.

- **Le cadrage de la liste des mods se teste.** Les types des filtres — cadrage général, traduction française, catégorie, tri — quittent la vue qui les affichait pour le module testable, avec `NexusCategory` dont ils dépendaient. Leurs contrats sont désormais épinglés par des tests, au premier rang desquels la règle de pagination : changer un filtre ramène à la première page, changer le tri n'y touche pas.

## [1.37.5] - 2026-09-07

### Changed

- **Trois modules de données entrent dans le périmètre des tests.** `ModCompatibilityStore`, `ModDetailCache` et `NexusFileDownload` vivaient dans `Models/` sans jamais figurer dans la liste du module testable : l'application les compilait, les tests ne les voyaient pas — leurs régressions ne pouvaient se voir qu'à l'audit. Invisible à l'écran ; visible à la prochaine suite de tests.

- **L'index des sources ne peut plus rester sur une commande de compilation périmée.** Le fichier qui guide l'éditeur de code se régénère désormais aussi quand les drapeaux du compilateur changent, pas seulement quand la liste des fichiers bouge.

## [1.37.4] - 2026-09-07

### Fixed

- **Le renommage d'un mod n'avale plus l'échec d'écriture du suivi des traductions.** Le registre en mémoire était renommé, mais si sa persistance échouait (disque plein, droits refusés), l'échec restait silencieux : au redémarrage, le registre relu gardait l'ancien nom d'hôte, et la traduction posée ne se rattachait plus au mod renommé — sa désinstallation ne retrouvait plus les fichiers à retirer. L'échec est désormais signalé au journal, comme les huit autres chemins qui écrivent ce registre.

- **Un échec d'écriture de l'index des sauvegardes de config ne se tait plus.** Une sauvegarde copie ses fichiers puis enregistre son entrée d'index ; si cette écriture échouait (disque devenu plein pendant la copie), la sauvegarde complète existait sur disque mais n'apparaissait dans aucune liste — et l'écran Entretien la proposait à la purge comme orpheline. L'échec est consigné, au même niveau que le manager des sauvegardes d'installation, qui le fait depuis l'audit du 2026-08-05.

## [1.37.3] - 2026-09-07

### Fixed

- **Le téléchargement de SMAPI distingue les erreurs définitives des erreurs passagères.** Un 4xx (asset retiré, dépôt privé) et un 5xx (limitation de débit GitHub, coupure réseau passagère) reçoivent désormais des messages distincts : « fichier indisponible » contre « réessayez dans quelques minutes ». La session qui télécharge le zip de SMAPI depuis GitHub est aussi dédiée et éphémère, avec un délai d'attente de 30 s par ressource et de 60 s au total — fini l'hôte lent qui laissait la requête sans réponse pendant 5 minutes.

- **Le client smapi.io respecte une pause de limitation de débit entre les lots.** Un 429 ou 503 sur un lot déclenche une pause de 30 s : les lots suivants attendent au lieu de partir tout de suite, ce qui aggravait la situation. La pause est aussi levée dès qu'un lot réussit, et l'attente est `try?` (une annulation de l'app ne reste pas bloquée). Un appel `fetch` concurrent est sérialisé — un déclenchement automatique qui tomberait pendant une vérification manuelle attend la fin de la passe, et ne double pas la charge sur l'API publique.

- **L'installateur SMAPI ne partage plus de fichiers de travail entre passes concurrentes.** Si l'utilisateur double-clique sur le bouton d'installation, deux passes peuvent maintenant partir sans que la seconde efface le téléchargement de la première. Le dossier temporaire est nommé par UUID, créé à la demande, et nettoyé par `defer` même en cas d'exception.

- **La clé `nxm://` est mieux protégée contre les séparateurs d'URL.** L'échappement d'URL (percent-encoding) couvre désormais `&`, `=`, `+`, `;` et `%` — la clé est alphanumérique aujourd'hui, mais la liste noire ferme un trou latent si Nexus changeait le format.

- **Une traduction espagnole ne passe plus pour française.** Le mot « traduction » est neutre, et un titre « Traduction espagnole de X » correspondait à l'ancien filtre de traduction française. La nouvelle règle pose un second jeu de marqueurs (variantes longues des autres langues) qui annule la correspondance française si l'une d'elles est aussi présente. Les codes ISO à deux lettres (`de`, `en`, `it`...) sont exclus : ils sont aussi des mots français courants, et déclencheraient de faux positifs.

## [1.37.2] - 2026-09-07

### Fixed

- **L'installateur SMAPI ne dépend plus de la locale système.** Les trois `Process` qu'il lance — `unzip` sur le zip téléchargé, `xattr` pour retirer la quarantaine, et l'installateur .NET de SMAPI lui-même — héritent maintenant de `LC_ALL=en_US_POSIX` et `LANG=en_US_POSIX`. Sans ce réglage, une installation sur un système francophone faisait passer les messages d'erreur en français et le contrôle `output.contains("SMAPI is installed!")` pouvait échouer. Le pilote de l'installateur officiel (X32) est aussi concerné : son verdict de succès repose sur des chaînes anglaises.

- **Le client DeepL respecte le `Retry-After` du serveur sur 429.** Une offre gratuite saturée renvoyait un 429 qui n'était pas écouté : l'app attendait deux secondes, réessayait, retombait en 429, et jetait la traduction. L'en-tête est désormais lu et appliqué, borné à 60 secondes pour ne pas attendre un délai aberrant qu'un incident côté DeepL aurait pu poser. Le délai par défaut de 2 secondes reste le repli quand l'en-tête est absent.

- **La file de téléchargement Nexus ne dégrade plus un clic Premium en clic gratuit.** Une entrée déjà en file avec une clé nulle (utilisateur Premium) n'est plus écrasée par une `nxm://` partagée qui arrive ensuite avec une clé bornée ; l'utilisateur Premium ne voit plus son propre téléchargement lui être refusé pour un partage de session. L'inverse (gratuit → Premium) reste une promotion sans risque.

- **Le client smapi.io refuse désormais toute autre valeur que « Mac » pour `platform`.** Mesuré contre smapi.io : `"macOS"` et `"MacOS"` rendent un HTTP 200 et une liste vide de suggestions, sans message d'erreur. Une `precondition(platform == "Mac")` au plus près de la sérialisation fait échouer le test là où l'erreur est commise, plutôt que dans une couche de codage qui mélangerait les `Body` valides et invalides.

- **Le LLM local ne tronque plus les traductions de dialogues longs.** L'ancien plafond de 1024 tokens de sortie jetait toute source de plus de 700 caractères comme `finish_reason=length` — y compris des dialogues du jeu de 800 caractères. Le plafond passe à 4096, dérivé de la taille de la source par la règle 2 × `source.count`, plancher 64.

## [1.37.1] - 2026-09-07

### Fixed

- **La marque « à écarter » ne se duplique plus sur une collision de dossier.** Si un mod marqué « à écarter » est renommé en un nom déjà pris par un autre mod, la marque restait collée aux deux : le mod renommé apparaissait à son tour comme écarté, sans que l'utilisateur ne l'ait jamais demandé. Même règle que pour l'identifiant Nexus saisi à la main : on laisse la marque à celui qui portait déjà le nom, le mod renommé la réapprend s'il le faut. La marque n'est jamais dupliquée sur deux mods.

- **Les glyphes d'état d'un mod écarté restent lisibles, malgré le grisé.** L'icône « × » à côté du nom du mod sert précisément à signaler qu'il est écarté — le grisé de la ligne rend l'information discrète, mais l'icône doit rester visible. Elle quitte la zone grisée et rejoint l'étoile de favori dans la rangée de gauche, à pleine opacité, à côté du glyphe « pause » quand le mod est aussi désactivé.

- **Le filtre « à écarter » ne montre plus une liste vide sans explication.** Si vous retirez la marque du dernier mod pendant que le filtre est actif, la liste se vide sans qu'on sache pourquoi. Le filtre se lève maintenant automatiquement, par symétrie avec ce qui se passe quand il n'y a rien à écarter au départ.

- **Une écriture ratée du journal de reprise d'application de profil ne se perd plus en silence.** Disque plein, droits refusés, l'écriture échouait sans que l'app ne le dise : la session courante se déroulait correctement, mais le filet de récupération au prochain démarrage n'existerait pas. L'échec est maintenant journalisé avec le nom du profil et la cause.

## [1.37.0] - 2026-09-07

### Added

- **Les mods à écarter se marquent comme les favoris, et la marque survit à tout.** Un `×.circle` sur la ligne de premier niveau, dans la fiche, et une pastille « À écarter » dans la barre de filtres de la liste, à côté des favoris. Le mod reste installé et activable : il est juste **grisé** dans la liste (nom + métadonnées + état, sans toucher aux boutons d'action), avec un `×.circle.fill` à côté du nom pour qu'un grisé ne prête pas à confusion. La clé est le `folderName` **logique** — un mod en pause garde sa marque, un renommage la suit, un mod supprimé la perd avec ses autres traces. Une entrée « Importer les mods à écarter » dans le menu de chaque profil en active le lot en bloc, symétrique de l'import des favoris : même résolution `folderName` → `UniqueID`, même filet de sécurité sur profil actif, même journal qui distingue le geste de la ré-application disque.

- **Les mises à jour Nexus se mettent en veille — et la veille expire toute seule.** L'écran des mises à jour propose maintenant de mettre un mod en veille : une semaine, jusqu'à ce que Nexus publie une version différente, ou jusqu'à la prochaine version du jeu. La veille est rattachée à l'UniqueID — jamais l'identifiant Nexus (58 partages sur le parc réel) ni le nom de dossier (un renommage ne réveille pas une veille). Un bouton « réactiver » réveille sur clic ; les trois modes expirent à leur tour sans intervention, paresseusement, à l'usage. Le mod reste dans l'inventaire, seule la mise à jour quitte la liste.

### Fixed

- **Un crash pendant une activation de profil ne s'écrit plus dans le profil.** La première bascule après redémarrage adoptait l'état disque partiel comme une décision. Un journal trace chaque application, le lancement propose de reprendre ou d'assumer, et rien ne s'applique tant que le jeu tourne.

## [1.36.2] - 2026-09-06

### Fixed

- **Une installation propre de SMAPI est enfin détectée.** La présence se jugeait sur `StardewValley-original`, un fichier que l'installateur ne pose qu'en remplaçant une installation antérieure : sur un jeu vierge, l'installation réussissait puis SMAPI paraissait absent au scan suivant, et la désinstallation était refusée. Elle se juge désormais sur `smapi-internal/`, posé et retiré par chaque passage de l'installateur.

- **L'installateur SMAPI est piloté par ses drapeaux officiels.** L'app lui répondait à l'aveugle à quatre questions dont l'ordre était supposé stable ; un dossier sans jeu déclenchait le coupe-circuit de secours. L'action et le dossier de jeu se déclarent désormais sur sa ligne de commande ; il ne reste plus qu'une question, et un dossier refusé rend son diagnostic propre.

- **Un dossier `__MACOSX` niché dans un mod part enfin en entier.** Le balayage profond ne déplaçait que les fichiers de résidu, un par un : la coquille du dossier restait pour toujours. Un dossier de résidu OS niché — `__MACOSX`, `.Spotlight-V100`, `.Trashes` — part désormais en bloc, comme au premier niveau.

- **Un lot smapi.io en échec ne sacrifie plus les suivants.** Un 503 ponctuel au milieu d'une vérification renonçait à tous les lots restants — jusqu'à 795 mods repartant vers la reprise Nexus, elle, comptée dans votre quota. La vérification continue au lot suivant et offre au lot fautif une seconde chance après un délai ; une passe encore amputée dit désormais sa cause au journal.

## [1.36.1] - 2026-09-05

### Fixed

- **Un renommage impossible n'est plus proposé.** Sur une collision de dossier entre composants de pack, l'app proposait « Renommer » — une feuille qui s'ouvrait sur « le nom est vide », bouton à jamais désactivé : elle cherchait ses prétendants parmi les mods de tête, où un composant n'existe pas. La ligne de collision et la révélation dans le Finder restent ; seul le geste impossible a été retiré.

- **Une sauvegarde d'installation ne passe plus pour orpheline parce que l'index est illisible.** Absent ou corrompu, l'index était lu comme « aucune sauvegarde » : l'écran Entretien déclarait alors orphelines toutes les sessions présentes sur le disque — 203 chez vous — et un clic sur « nettoyer » les mettait à la corbeille. Sans index lisible, plus aucune session n'est jugée orpheline, et le journal le dit.

- **Une traduction d'auteur ne passe plus pour une traduction posée par l'app.** L'écran Entretien comparait chaque fichier de vos sauvegardes aux chemins de traduction de *tous* les mods : dès qu'un mod avait son `i18n/fr.json` posé par l'app, celui de n'importe quel autre mod — écrit par son auteur — était compté « fichier utilisateur » : 59 fichiers chez vous, tous prêts à devenir des « seules copies » fantômes rendant leurs sauvegardes impurgeables. La comparaison se fait désormais sur les seuls chemins du mod de la sauvegarde.

- **L'écran Entretien ne déclare plus mortes les préférences d'un pack installé.** Il jugeait les clés sur les seuls composants, en écartant les en-têtes de packs — or c'est justement sur eux qu'on pose un identifiant Nexus (un composant n'a pas de page) ou une catégorie. Un clic sur « nettoyer » les effaçait, et emportait au passage celles de leurs composants.

- **La liste des mods se range enfin comme le reste du système.** « Nom (A→Z) » comparait les noms caractère par caractère : `*SorryLabCore*` et `6480's Giant Crops` sautaient avant tout le bloc `[…]`, et l'apostrophe séparait deux mods du même auteur. Ce n'était pas l'inverse de « Nom (Z→A) », qui suivait déjà la règle de macOS — 190 de vos 951 mods changeaient de place entre les deux sens.

- **Un dossier `Mods/` illisible n'efface plus la mémoire de vos installations.** Le balayage ne distinguait pas « rien vu » de « rien installé » : jeu déplacé, volume débranché ou droits refusés rendaient une liste vide, et l'app purgeait alors le registre d'installation et les ancres de version — 1 097 et 251 entrées chez vous, copie de secours comprise. Sans lecture du dossier, plus rien n'est purgé, et le journal le dit.

- **Le ménage de l'écran Entretien ne peut plus effacer vos réglages quand il ne voit aucun mod.** Il jugeait morte toute préférence ne désignant pas un mod installé — mais un dossier de jeu introuvable, un disque débranché ou un balayage encore en cours donnent une liste vide, et alors **tout** paraît mort. Sur votre parc, un clic aurait effacé 616 entrées, dont 169 identifiants Nexus saisis à la main. Sans parc lisible, plus rien n'est jugé, et le journal le dit.

- **Supprimer un mod efface enfin la trace de sa traduction.** Le registre des traductions et des greffes suivait bien un renommage de dossier, mais survivait à une suppression : il affirmait qu'une traduction était posée sur un mod absent du disque — un cas réel chez vous. Les fichiers d'origine mis à l'abri, que plus rien n'aurait désignés, partent avec.

- **Le texte coloré d'une description de mod ne risque plus d'être illisible en thème sombre.** L'app corrige le contraste des couleurs qu'un auteur pose dans sa description, en s'éloignant du fond. Mais elle lisait ce fond hors de tout contexte de dessin, où il revient **blanc** même en thème sombre : la correction assombrissait alors un texte déjà sombre, au lieu de l'éclaircir. Le fond est désormais lu sous l'apparence réelle de l'app.

- **Un refus de Nexus freine enfin toutes les requêtes, pas seulement celles qui l'ont vu.** Un `429` reçu par la recherche, la vitrine Découverte ou un téléchargement relevait bien le quota, mais n'armait pas le délai d'attente partagé : l'app continuait d'appeler Nexus dans une fenêtre déjà refusée, ce qui allonge le bannissement. Le délai réellement annoncé par le serveur est désormais respecté, au lieu d'une minute fixe.

- **Le rapport de raccourcis ne reste plus sur l'état d'avant après une restauration de configurations.** Il se lit dans les `config.json`, mais ne se relançait qu'à la fermeture de l'éditeur. Restaurer une sauvegarde de configurations, basculer de profil ou récupérer un fichier perdu réécrit ces fichiers sans que le parc bouge : le rapport et sa pastille gardaient les conflits d'avant. Les quatre chemins passent désormais par la même règle.

- **Un lien « Mod Manager Download » n'est plus perdu quand le démarrage traîne.** Un clic sur Nexus qui lance l'app met le lien en attente jusqu'à ce que la fenêtre apparaisse. Si le chargement dépassait 30 s, le filet de sécurité révélait bien la fenêtre — mais sans délivrer le lien : rien ne se téléchargeait, sans un mot. La livraison suit désormais la révélation, quel que soit le chemin.

- **Une vérification de mises à jour amputée ne se déclare plus complète.** Quand smapi.io refuse une entrée, l'app redécoupe le lot pour l'isoler, avec un budget de requêtes borné. Ce budget épuisé, les mods restants repartaient sans verdict — 287 sur 300 en simulation — pendant que la passe s'annonçait réussie et coupait la vérification automatique pour 12 h. Elle se dit désormais amputée et repart au prochain tour.

- **Installer un mod dont le nom de dossier est déjà pris n'efface plus l'occupant.** Un mod neuf portant le nom de dossier d'un mod en pause (vos deux `[CP] Seaside Sounds`) l'écrasait sans sauvegarde ni message. Il se pose maintenant sous un nom horodaté, et le journal le dit.

## [1.36.0] - 2026-09-05

### Added

- **L'écran d'alertes dit maintenant ce qu'un mod passe sous silence.** La liste de compatibilité SMAPI signale, sur certains mods, des choses qu'elle ne considère pas comme des pannes : une télémétrie envoyée par défaut à un serveur distant sans que la page du mod le dise, des plantages au chargement d'une sauvegarde, une archive à la structure fausse qu'il faut dézipper deux fois, une incompatibilité multijoueur. L'app jetait ce champ en bloc. Elle en écarte désormais ce qui ne concerne pas macOS — 17 des 24 avertissements ne parlent que d'Android — et affiche le reste en ligne « à savoir », qui ne compte pas dans la pastille : ces mods ne sont pas cassés, et le dire ainsi contredirait la liste elle-même. *(Aucun des mods de votre parc n'est concerné aujourd'hui.)*

- **Un écran « Entretien » dit ce que l'app occupe, et permet de le rendre sans rien perdre.** Il mesure les sauvegardes d'installation et de configuration (1,80 Go sur le parc de référence, dont 723 Mo libérables en gardant une sauvegarde par mod), sous confirmation qui nomme ce qui part — par la corbeille, jamais en suppression directe. Une sauvegarde qui est la seule copie d'un fichier écrit par vous ne part jamais : le fichier peut être remis en place, ou montré dans le Finder si le mod n'est plus installé. Un bouton nettoie enfin les 340 dossiers orphelins et 35 entrées de préférences mortes laissés par d'anciens bugs — sur clic, jamais automatiquement.

### Fixed

- **« Je l'ai déjà » tient enfin, même quand l'auteur numérote sa page à sa façon.** Le bouton pose bien votre affirmation, mais elle était perdue en route dès que la version affichée n'était pas une version au sens de SMAPI — un simple « 3 », « 5 » ou « 1.01 », comme les auteurs en posent souvent sur leur page Nexus. L'app comparait alors la version du manifeste à l'étiquette de la page, y voyait un retard, et reproposait la mise à jour à chaque vérification. Sur votre parc, **15 des 38 mods marqués « Je l'ai déjà » revenaient ainsi indéfiniment**. Ils ne reviennent plus, sauf si la page publie au-delà de ce que vous avez affirmé.

- **Deux mods qui se disputent un nom de dossier peuvent enfin être séparés.** Un mod actif et un mod en pause peuvent porter le même nom de dossier — c'est le cas chez vous des deux `[CP] Seaside Sounds`. L'app les confond alors en un seul : ils se partagent identifiant Nexus, catégorie, favori, configuration par profil et date d'installation, la liste n'en montre qu'un, et un profil qui veut échanger leurs états n'y arrive jamais. L'écran d'alertes propose maintenant de **renommer le dossier** de celui des deux que vous désignez. Tout ce que l'app indexait sur l'ancien nom suit, sauf ce qui décrit un mod en particulier : l'identifiant Nexus que vous auriez saisi à la main, la date d'installation, les sauvegardes de configuration et d'installation. Rien ne dit auquel des deux ils appartenaient : ils restent à celui qui garde le nom, et le mod renommé retrouve seul le reste au prochain balayage.

- **Changer de profil sait enfin dire quel mod lui barre la route.** Trois gestes renomment des dossiers de mods — basculer un mod, tout basculer, appliquer un profil — et chacun peut tomber sur un dossier déjà occupé. Les deux premiers savaient distinguer un résidu de leur propre bascule du dossier d'un **autre** mod portant le même nom ; le troisième ne le savait pas, et affichait « le fichier existe déjà » sans dire lequel ni pourquoi. Il le sait maintenant, et nomme le mod à renommer — et il sait aussi, comme les deux autres, récupérer un résidu de sa propre bascule interrompue : le dossier resté en travers est mis de côté puis **supprimé**, mais uniquement quand il déclare l'identifiant du mod qu'on déplace. Le dossier d'un autre mod n'est jamais touché. Au passage : le résidu écarté par « Tout activer » n'était pas mis en pause, si bien que le jeu pouvait continuer à le charger en double le temps que le ménage se fasse.

- **La vitrine Découverte n'affiche plus la réponse d'une question que vous ne posez plus.** Deux recherches lancées coup sur coup pouvaient revenir dans le désordre, et la plus lente écrasait la plus récente. Pire : fermer les résultats ou vider le champ n'annulait pas la requête en cours — la liste revenait toute seule une seconde plus tard. La fiche d'un mod avait le même défaut : fermer une fiche et en ouvrir une autre rapidement pouvait afficher la description de la première sous le titre de la seconde.

- **La version de SMAPI affichée peut enfin changer sans passer par l'app.** L'app notait dans un fichier à elle la version qu'elle venait d'installer, et ne lisait que ce fichier. Une mise à jour de SMAPI faite par son propre installateur ne le réécrit pas : les trois endroits qui affichent la version (accueil, réglages, bandeau d'état) restaient bloqués sur l'ancienne, indéfiniment. Le journal de SMAPI, qui nomme la version réellement chargée au dernier lancement, est maintenant lu lui aussi — et c'est la plus récente des deux sources qui l'emporte.

- **Le journal ne dit plus « profil créé » quand rien n'a été créé.** Ajouter un mod à un profil — le geste qui répare une dépendance laissée de côté — et importer vos favoris écrivaient tous deux « Profil « X » créé ». Une journée de réglages donnait à lire une série de créations qui n'avaient jamais eu lieu. L'ajout nomme maintenant le mod entré, et l'import dit combien de favoris sont entrés.

- **Supprimer un mod l'oublie vraiment.** Quatre listes gardaient son nom de dossier après coup : l'horodatage d'activation, l'identifiant Nexus que vous aviez saisi, la catégorie que vous lui aviez donnée, et le drapeau « sa configuration suit le profil ». Vos préférences en portaient **35 pour des dossiers disparus**. La vitrine Découverte continuait d'afficher « Je l'ai » pour un mod supprimé dans la session, et surtout : un dossier réoccupé par un autre mod héritait du drapeau de configuration, si bien que le changement de profil suivant lui restaurait les réglages du disparu. Supprimer un pack oublie aussi ses composants, sans toucher au mod voisin dont le nom commence de la même façon. Les 35 entrées déjà là ne sont pas balayées — un dossier absent n'est pas forcément un dossier supprimé.

- **L'éditeur de configuration n'écrase plus une écriture faite par le mod lui-même.** Un mod réécrit son `config.json` quand il veut tant que le jeu tourne — au changement de profil, à une migration de version, à la fermeture d'un menu de réglages en jeu. L'éditeur lisait le fichier à l'ouverture et le remplaçait en bloc à l'enregistrement : ce que le mod avait écrit entre-temps disparaissait, et la sauvegarde du jour étant celle d'avant votre première édition, il n'en restait aucune copie. Le fichier est maintenant relu juste avant d'écrire, et une alerte vous laisse trancher. Un bandeau signale aussi la partie en cours, sur les mods actifs.

- **Le filet de compatibilité ne se tait plus sur les mods à mise à jour non officielle.** Quand smapi.io ne répond pas, l'app se rabat sur la liste publiée par Pathoschild — qui, pour 63 mods, ne donne que la mise à jour non officielle sans dire que le mod est cassé. Ces mods n'étaient alors signalés nulle part. Quatre sont sur votre parc : Bus Locations, Mod Update Menu et les deux moitiés de SAAT. Ils portent maintenant le même avertissement que d'habitude, avec le bouton vers la version à installer.

- **« Tout activer » n'agit plus que sur les mods que la liste montre.** La bascule en masse parcourait le parc entier (949 dossiers sur le parc de référence), filtré ou non : filtrer sur une catégorie, une recherche ou l'état « Problèmes », puis cliquer « Tout désactiver », basculait tout le monde. La règle qui cadre la liste (recherche, catégorie, traduction, cadrage) vit désormais dans le ViewModel et sert aussi à la bascule — une seule source, évaluée au moment du clic. Le dialogue de confirmation annonce le compte exact des mods concernés, et la garde de collision de v1.35.5 reste en place sur ce chemin.

## [1.35.5] - 2026-09-04

### Fixed

- **« Tout activer » ne supprime plus le mod qui portait le même nom de dossier** : activer ou désactiver tout le parc renomme chaque dossier entre `Mods/X` et `Mods/.X`. Quand un dossier existait déjà à destination, il était écarté puis **effacé**, sans vérifier à qui il appartenait — au prétexte qu'une collision ne pouvait être qu'un résidu de bascule interrompue. C'est faux sur votre parc : `[CP] Seaside Sounds` (de witchtopia, actif) et `.[CP] Seaside Sounds` (de Liana, 3,2 Mo, en pause) sont deux mods différents de deux auteurs différents. Un seul clic effaçait l'un des deux, sans corbeille ni journal. La bascule unitaire refusait déjà ce cas ; la bascule en masse le refuse à son tour, et le mod écarté est nommé dans le bilan de fin au lieu de disparaître en silence.

- **La vérification des mises à jour ne se déclare plus terminée alors qu'elle interroge encore Nexus** : quand smapi.io laisse des mods sans verdict, l'app reprend page par page sur Nexus — plusieurs dizaines d'appels, sur un quota limité là où smapi.io est gratuit. Cette reprise démarre au milieu du traitement de la première passe, et le relâchement de fin écrasait aussitôt son « en cours » : le bouton « Vérifier » réapparaissait, la barre de progression disparaissait, et un second passage complet pouvait démarrer par-dessus le premier. Le témoin reste maintenant allumé jusqu'à la dernière page.

- **Le hub de traductions thaïes voyait la quasi-totalité de vos traductions comme absentes** : il cherchait `Mods/<nom>/i18n/th.json` alors qu'un mod en pause vit dans `Mods/.<nom>`. Sur votre parc, **22 des 30 traductions thaïes installées** sont sous un mod en pause : elles s'affichaient « à installer », et le tri de la liste les reléguait en bas.

- **Restaurer des configurations dit ce qui a vraiment été restauré** : l'écran annonçait « Sauvegarde restaurée avec succès » sans distinguer douze fichiers réécrits de **zéro**. La restauration peut sauter un fichier — un mod désinstallé depuis, un dossier absent du magasin de sauvegardes, un fichier impossible à écrire — et c'est voulu : un incident sur un mod n'emporte pas les autres. Mais rien ne vous le disait. Elle rend maintenant son compte : combien de fichiers sur combien de mods, et le nom de ce qui a été sauté. Le « avec succès » ne s'affiche plus que quand il n'y a rien eu à sauter.

## [1.35.4] - 2026-09-04

### Fixed

- **Une recherche guidée relancée ne juge plus sur les relevés de la précédente** : à côté des réponses que vous donnez, la recherche tient un second signal — ce que le journal de SMAPI reproche à chaque essai, pour dire « l'erreur n'apparaît qu'avec tel mod ». Ces relevés n'étaient jamais remis à zéro : abandonner une recherche puis en lancer une autre faisait croiser les essais de deux recherches sans rapport, et le compte d'essais en échec incluait ceux de la première. Le second signal, censé être indépendant, pouvait ainsi confirmer un verdict avec les restes d'une recherche abandonnée.

- **Le croisement du journal voit enfin tout ce qui tournait** : il ne connaissait que les mods de l'essai en cours — les mods à code, seuls candidats à la mise en pause. Tout le reste, packs de contenu compris, restait actif sur le disque sans jamais figurer au relevé. Un pack incriminé par le journal était donc réputé absent à chaque étape, et sa colonne « n'apparaît qu'avec » restait vide sans que rien ne l'explique. Sur votre parc, **496 des 948 dossiers de mods n'ont pas de code** : plus de la moitié. Second angle mort levé au passage : le journal nomme individuellement les mods logés **dans** un pack — **221 mods chez vous** — et leur dossier était cherché sous la forme « Pack/Composant », alors que la recherche ne bascule que le pack entier. Le relevé porte désormais l'état réellement appliqué au disque, et un composant est cherché sous le nom de son pack.

- **Abandonner une recherche arrête sa surveillance du journal** : pendant une étape, l'app relit le journal de SMAPI dès qu'il change pour que vous n'ayez pas à ouvrir le vrai fichier. Répondre à l'étape coupait cette surveillance ; abandonner la recherche, non. Le journal continuait donc d'être relu — et réanalysé en entier — toutes les deux secondes pour le reste de la session, au profit d'une recherche qui n'existait plus.

- **Une recherche démarrée pendant un rafraîchissement part d'un parc cohérent** : la liste des mods était lue deux fois, à quelques instants d'intervalle. Un mod mis en pause entre les deux lectures entrait dans la recherche sans figurer dans l'instantané de départ — et n'était donc jamais réactivé à la fin, en silence.

- **Une vérification des mises à jour interrompue en cours de route ne compte plus pour un tour complet** : vos mods partent chez smapi.io par lots de 150 — huit lots pour votre parc. Si l'un d'eux échoue (serveur momentanément indisponible, coupure réseau), les lots suivants ne partent pas ; l'app enregistrait pourtant un passage réussi, ce qui met la vérification automatique en pause pour **12 heures**. Jusqu'à 795 mods pouvaient ainsi rester une journée entière sans avoir été interrogés une seule fois, sans que rien ne le dise. Les lignes déjà connues étaient bien conservées — rien n'était perdu — mais la prochaine tentative n'arrivait pas. L'app sait maintenant qu'un tour est incomplet : elle le journalise et repart au lieu d'attendre.

- **Quand un mod est installé deux fois, l'app vise celui que vous voyez dans la liste** : deux dossiers peuvent déclarer le même identifiant — chez vous, *Sexy Combat Idols* l'est en mod à part (v1.1.1) et en composant d'un pack (v1.2.0). Lequel des deux l'app retenait dépendait de l'ordre dans lequel macOS lui rendait le dossier `Mods/`, qui n'en garantit aucun. C'est pourtant ce mod-là qu'elle écrase et sauvegarde à la réinstallation, et dont les écrans de dépendances affichent la version. La ligne de premier niveau l'emporte désormais, toujours.

- **Un numéro de version se lit partout de la même façon** : SMAPI accepte plusieurs écritures du champ `Version` d'un manifeste, et trois endroits de l'app le lisaient chacun à sa manière — le scan de la bibliothèque divergeait même d'avec lui-même selon que le manifeste venait de son cache ou du disque. Un mod écrivant sa version en objet à parties textuelles s'affichait « 1.0.0 », une version entourée d'espaces ne s'appariait pas avec elle-même, une version vide laissait un « v » suivi de rien. Aucun de vos 1 095 mods n'écrit ainsi aujourd'hui : c'est corrigé avant que l'un d'eux le fasse.

## [1.35.3] - 2026-09-04

### Changed

- **Le lancement ne paie plus une seconde de vérifications inutiles** : avant d'afficher vos mods, l'app parcourt tout le dossier `Mods/` à la recherche des résidus que macOS y sème (`.DS_Store`, fourches de ressources `._*`). Pour chaque entrée rencontrée elle interrogeait le disque — est-ce un lien ? un dossier ? — **avant** de regarder si le nom en était seulement un candidat. Sur votre parc, cet arbre compte **93 784 entrées** et aucune ne porte un de ces noms : c'était **1,1 seconde** de questions au disque à chaque lancement, pour un tri qui ne retenait rien. Le nom est désormais examiné en premier ; le reste est inchangé, y compris le cas du fichier `Icon` que macOS nomme avec un retour chariot.

### Fixed

- **Récupérer une traduction perdue ne bute plus sur un mod en pause** : l'écran de récupération de fichiers sauvegarde d'abord ce qui est en place — on n'écrase jamais sans filet ce que vous avez réglé depuis. Ce filet ne savait sauvegarder que les mods **actifs** : pour un mod en pause il refusait, et son refus emportait la récupération elle-même. Le bouton répondait « aucun mod actif à sauvegarder » et ne réécrivait rien. Sur votre parc, **527 des 593 mods à `config.json` sont en pause** — c'est-à-dire presque tous. Le filet prend désormais le mod tel qu'il est.

- **Restaurer la configuration d'un mod en pause la rend enfin au mod** : la sauvegarde lit le dossier réel (un mod en pause porte un point), mais la restauration écrivait au nom sans point — dans un `Mods/MonMod` qu'elle créait au besoin, à côté du `Mods/.MonMod` bien réel. Ce dossier sans manifeste est invisible du jeu comme de l'app : la configuration n'était jamais restaurée, et l'app annonçait pourtant « sauvegarde restaurée ». La restauration suit maintenant le dossier tel qu'il est sur le disque, et un mod qui n'est plus installé est ignoré au lieu de voir son dossier fabriqué.

- **Un fichier impossible à écrire n'annule plus toute la restauration** : la restauration de configurations annonce ignorer un fichier manquant plutôt que de tout interrompre — mais un fichier qu'elle n'arrivait pas à *écrire* (verrouillé, appartenant à un autre compte) abandonnait bel et bien tous les mods restants, y compris ceux qui n'avaient aucun problème. Chaque fichier est désormais tenté pour lui-même.

- **Le filet pris avant une restauration de configurations couvre ce qu'il écrase** : il ne prenait que les mods actifs — donc pas ceux qu'on restaurait le plus souvent — et l'écran ne lui présentait même pas les autres. Il porte maintenant sur les mods réellement concernés par la restauration, en pause compris ; s'y limiter lui évite au passage de parcourir tout le dossier `Mods/` pour sauvegarder des mods auxquels on ne touche pas.

- **Installer SMAPI ne peut plus figer l'app en dévorant la mémoire** : l'app pilote l'installateur officiel de SMAPI en lui envoyant ses quatre réponses d'un coup, puis ferme le canal. Si une réponse ne lui convient pas — un dossier de jeu qu'il refuse, une question de plus dans une version à venir — il repose sa question à un canal fermé, et recommence **sans fin**. Mesuré sur l'installateur 4.5.2 : **119 827 838 octets en 20 secondes**, près de 6 Mo par seconde, tous conservés en mémoire par l'app — barre figée à 80 %, aucune issue sinon forcer la fermeture. La lecture est désormais bornée : passé 1 Mo (mille fois ce qu'écrit une installation normale) ou dix minutes, l'installateur est coupé et l'app dit ce qui s'est passé, en pointant le chemin du jeu — la cause de très loin la plus probable.

- **Restaurer un composant de pack le rend à son pack, pas à un pack fantôme** : un composant n'a pas d'état à lui — le point qui met un mod en pause ne se pose que sur le dossier de tête, et chaque composant hérite de l'état de son pack. La restauration l'ignorait : quand le composant n'était plus là (le cas normal — on restaure ce qu'on a perdu), elle le rendait toujours dans un `.MonPack` qu'elle créait au besoin, à côté du `MonPack` bien vivant. Le pack se retrouvait en deux dossiers de même nom, et le mod restauré invisible du jeu comme de l'app. Il revient désormais dans le pack tel qu'il est sur le disque ; si plus rien du pack n'y est, il revient en pause comme toute nouvelle installation.

- **Supprimer une sauvegarde d'installation ne laisse plus de coquille sur le disque** : chaque sauvegarde vit dans son propre dossier horodaté, et la suppression visait « le dossier parent » du mod sauvegardé. Pour un composant de pack, ce parent n'est que la coquille du pack : les fichiers partaient bien, mais le dossier horodaté restait, vide et retiré de l'index — donc invisible dans l'app et hors d'atteinte du ménage automatique. Votre magasin en compte **321**, pour 1 262 dossiers et 922 sauvegardes réellement listées ; **373 des sauvegardes restantes** en auraient produit une de plus à leur suppression. La règle est désormais la position dans `Backups/`, pas la profondeur du nom.

- **Le ménage automatique des sauvegardes ne bute plus sur un dossier en lecture seule** : une sauvegarde hérite des permissions du mod copié, et beaucoup de mods sont en lecture seule. La suppression manuelle rouvrait les droits avant d'effacer ; le ménage automatique, lui, avait perdu ce geste en route et abandonnait sans rien reprendre — à raison, il gardait alors la ligne d'index, si bien que ces sauvegardes étaient repoussées à chaque passage. Deux des vôtres sont dans ce cas. Deux autres suppressions — celles qui font marche arrière quand une sauvegarde échoue en cours de copie — avaient le même manque : elles laissaient derrière elles **19 dossiers** de votre magasin, quatre pour le seul *BushBloomMod* le même jour.

- **Éditer une sauvegarde ne la réécrit plus dans un autre encodage** : Stardew commence chacun de ses fichiers par une marque d'ordre des octets — les 38 fichiers écrits par le jeu sur votre disque en portent une. L'app, elle, la perdait : la fonction qui lit le fichier consomme cette marque, et celle qui l'écrit ne la remet pas. Trois copies de votre partie *Zofia* le montrent encore, longues de 37 492 144 octets contre 37 492 147 pour la version du jeu — exactement les trois octets manquants. Le jeu relit sans peine une sauvegarde sans marque, donc rien n'était cassé ; mais une partie vaut des centaines d'heures, et l'app la rend désormais comme elle l'a prise — sur les trois chemins qui la réécrivent : la fiche du joueur, l'inventaire, et la duplication d'une partie (qui touche aussi son fichier d'aperçu).

- **Mettre à jour un composant de pack ne laisse plus la mise à jour affichée** : après une installation venue de Nexus, l'app ancre la version qu'elle vient de poser, retient l'identifiant de la page et réconcilie le numéro du manifeste — trois gestes qui relisent le mod à l'endroit où il a été écrit. Or la feuille d'installation recalculait cet endroit de son côté, en cherchant le mod déjà installé parmi les seules lignes de premier niveau : jamais un composant de pack, soit **239 des 1 095 mods de votre parc**. Elle reprenait en plus le nom de dossier de l'archive, ce qui détache un composant de son pack. Le chemin étant faux, les trois gestes ne trouvaient rien et s'abstenaient en silence : la mise à jour restait annoncée après avoir été installée, et l'identifiant Nexus se perdait. L'installateur dit désormais lui-même où il a écrit. Une installation que vous choisissez de *renommer* fait exception à l'ancrage, et volontairement : elle laisse l'ancienne copie en place, deux dossiers portent alors le même identifiant, et affirmer la version de la copie mise en pause décrirait mal celle que le jeu charge.

## [1.35.2] - 2026-09-03

### Fixed

- **Le framework qu'exige un mod ne manque plus à ses dépendances** : la plupart des mods de contenu ne déclarent leur seule exigence — Content Patcher, Farm Type Manager, Fashion Sense… — que par le champ `ContentPackFor` du manifeste, et l'aperçu d'installation ne lisait pas ce champ. Sur votre parc, **625 des 1 085 manifestes** le déclarent : 254 s'annonçaient « aucune dépendance » alors qu'ils ne font rien sans leur framework, et 340 affichaient une liste amputée de celui-ci — dont 483 mods, au total, qui attendent Content Patcher. L'écran lisait les dépendances par une boucle à lui, quand la liste des mods installés passait déjà, elle, par un lecteur qui sait le faire. Les deux partagent désormais ce lecteur, qui écarte aussi les doublons : **8 mods du parc déclarent deux fois la même dépendance** (six fois pour *Distant Lands*), ce qui affichait 13 lignes en double.

- **Une dépendance installée dans un pack n'est plus annoncée manquante** : la feuille d'installation cherchait chaque dépendance parmi les seules lignes de premier niveau de votre liste de mods. Or un pack n'y occupe qu'une ligne, ses composants vivant à l'intérieur — et ce sont eux que les autres mods réclament. Sur votre parc, **296 déclarations de dépendances** (109 identifiants distincts) désignent un composant de pack : `FlashShifter.SVE-FTM`, `Rafseazz.RSVCC`, `ichortower.HatMouseLacey.Core`… Toutes s'affichaient en rouge « manquante », avec une recherche Nexus proposée pour un mod déjà installé. L'installateur, lui, savait déjà regarder dans les packs : sa règle est désormais la seule du dépôt, partagée par les deux écrans.

- **Deux sauvegardes différentes ne sont plus prises pour la même** : l'empreinte qui décide si une sauvegarde est redondante — et donc supprimable — comparait les fichiers par leur seul nom, sans le sous-dossier qui les porte. macOS y est pour quelque chose : le dossier des sauvegardes passe par `/var`, un lien vers `/private/var`, et le calcul du chemin relatif échouait sur ce décalage puis se rabattait sur le nom de fichier nu. Deux arbres ne différant que par **quel** sous-dossier contient chaque fichier rendaient la même empreinte : la seconde sauvegarde était jugée en double et effacée. Le chemin est désormais résolu par `realpath(3)` — la fonction Foundation habituelle, mesurée, ne résout justement pas `/var`.

- **Écrire dans une sauvegarde ne détruit plus la structure d'un champ** : le lecteur de fiche joueur ne refermait pas correctement une balise auto-fermée. Un champ composé uniquement de telles balises était rendu comme une **valeur** portant son propre balisage — et l'écriture acceptait de l'écraser par un nombre, emportant la structure dans le fichier enregistré. Sur votre sauvegarde *Zofia*, **cinq champs** sont dans ce cas : `shieldSlot` (`<Item xsi:nil="true" />`), `adventureBar` (16 sous-balises), `lastGotPrizeFromGil`, `lastDesertFestivalFishingQuest` et `SpaceCore_PersonalCurrencies`. Les champs réellement lus par l'app (genre, santé, cheveux…) sont tous scalaires : leur lecture est inchangée.

- **Un lien de téléchargement expiré n'accuse plus votre clé API** : un `403` de Nexus était toujours rendu « échec de l'authentification — vérifiez votre clé API dans les Réglages ». Or un lien `nxm://` ne sert qu'une fois et se périme vite : c'est le lien qui est mort, pas la clé. Le message invitait à réparer ce qui n'était pas cassé. Le même statut couvre en fait trois pannes distinctes selon l'appel — abonnement requis, lien expiré, clé en cause — et l'app les distingue désormais : pour un lien expiré, elle dit de relancer le téléchargement depuis la page du mod.

- **Déposer un fichier dans un mod hôte protégé n'échoue plus sans recours** : le dépôt d'un contenu reconnu (un sac d'objets dans son mod hôte, par exemple) écrivait sans ouvrir les droits du dossier visé — le seul chemin d'installation du dépôt à ne pas le faire. Les archives restituent leurs modes à l'extraction : un hôte revenu d'une mise à jour avec ses dossiers en lecture seule refusait le dépôt, panneau d'erreur à l'appui. Le mécanisme est vivant sur votre parc — `.[CP] Toothless Pet` porte encore six dossiers dans ce cas ; l'hôte de la seule règle actuelle est inscriptible aujourd'hui, d'où un défaut latent plutôt qu'ouvert. Les droits sont maintenant ouverts puis rendus tels quels, sans jamais remonter au-delà du mod hôte.

- **Le drapeau « à relire » de l'éditeur de traduction dit enfin ce qu'il est** : quand la traduction par lot écrit une valeur sans qu'elle ait été relue, la ligne porte un petit glyphe orange. Son sens ne s'apprend qu'au survol — mais le glyphe faisait 8 points, moitié moins que ce qu'un curseur peut tenir immobile les deux secondes qu'exige macOS : l'info-bulle ne s'affichait donc jamais, et le drapeau restait une décoration inexplicable. Sa zone de survol passe à 18×18, sans bouger d'un pixel à l'écran.


## [1.35.1] - 2026-09-03

### Fixed

- **Activer un mod ne peut plus déplacer le dossier d'un autre** : mettre un mod en pause le renomme en le préfixant d'un point, et l'app considère les deux formes comme un seul nom. Deux mods différents peuvent pourtant les occuper — sur votre parc, `[CP] Seaside Sounds` (actif, de witchtopia) et son homonyme en pause (de Liana) sont deux mods de deux auteurs. Réactiver celui en pause aurait écarté l'autre sous un nom de sauvegarde, lui faisant perdre favori, note, configuration de profil et identifiant Nexus — sans un mot. L'app vérifie désormais à qui appartient le dossier avant d'y toucher, et refuse en le disant. Le dossier écarté, lui, est enfin masqué au jeu.

- **Un dossier disputé par deux mods est enfin signalé** : c'est le versant visible du correctif ci-dessus. Tant que rien ne le nommait, l'un des deux mods **disparaissait de la liste** sans explication — ils partagent leur identité d'affichage — et partageaient aussi identifiant Nexus, catégorie, favori, note et configuration de profil. L'écran Alertes système porte désormais une ligne qui nomme le dossier et les deux mods, avec un bouton **Montrer dans le Finder** qui sélectionne les deux dossiers côte à côte : de quoi voir lequel porte le point de tête, et renommer celui qu'on veut.

- **Une mise à jour ne disparaît plus dans la ligne d'un pack voisin** : le regroupement par pack de l'écran des mises à jour s'indexait sur l'identifiant Nexus, qui n'identifie pourtant pas un mod. Sur votre parc, **4 identifiants** sont déclarés à la fois par un composant de pack et par un mod extérieur — `Automate` revendique par exemple la page de *Powered Automation*, une clé copiée à tort par son auteur — et le mod extérieur se faisait absorber : une seule ligne pour deux mods, la seconde mise à jour invisible. Deux identifiants sont même revendiqués par plusieurs packs (l'un par trois), auquel cas la mise à jour d'un pack s'affichait sous le nom d'un autre. Le regroupement passe par l'identifiant unique du mod.


## [1.35.0] - 2026-09-03

### Added

- **« Je l'ai déjà » n'est plus un aller sans retour** : la page Mises à jour porte désormais un bloc repliable « *N* mods marqués “Je l'ai déjà” », visible **même quand tout est annoncé à jour** — c'est justement là qu'il manquait. Chaque ligne montre le numéro que vous avez affirmé **et** celui que le dossier déclare, l'écart en couleur, avec deux boutons : **Voir la fiche** — qui ouvre le mod sur son onglet État, de quoi juger avant de décider — et **Réafficher**. Une explication dit ce que le geste a fait et ce que le bouton défait. Sur une installation de référence, 34 mods étaient éteints sans que rien ne le dise, dont plusieurs par mégarde — l'un affirmé en 1.3.0 pour un dossier en 0.1.0.

### Fixed

- **La vérification des mises à jour couvre de nouveau tout le parc** : quand vous cliquez « Je l'ai déjà », l'app retient le numéro **affiché** — souvent l'étiquette libre d'une page Nexus (« 5 », « 1.01 »). Or smapi.io, interrogé avec un numéro qu'il ne sait pas lire, répond « tout va bien » et **une liste vide pour les 150 mods du même envoi**, sans erreur ni message. Sur votre installation, 15 mods étaient dans ce cas. L'app sait redécouper un lot vide pour isoler l'entrée fautive, mais ce filet a un budget de 32 requêtes pour toute la vérification : quinze entrées toxiques l'épuisent d'emblée. Résultat mesuré : **471 mods rendus sur 1 073**, **4 mises à jour visibles sur 7** — trois disparaissaient avec leur lot — et 40 requêtes au lieu de 8, dont deux seulement nommaient le mod fautif. Le numéro envoyé est désormais traduit en une forme que le serveur sait lire : le filet n'a plus rien à rattraper, l'affirmation « je l'ai déjà » continue de valoir, et le journal dit quand une substitution a lieu.

- **Préparer un lot de traduction ne fige plus l'app pendant deux minutes** : chaque phrase du lot était confrontée aux 1 126 termes du glossaire, un par un — 9 ms par phrase, sur le fil principal, sans rien afficher. Sur le plus gros mod à traduire du parc (16 482 clés sans français), « Exporter un lot » demandait **149 secondes** ; l'import, qui reconstruit le même lot, autant. Les termes sont désormais rangés par premier mot : **3 secondes**, et exactement les mêmes termes trouvés (vérifié sur 20 762 phrases du parc).

- **L'accord en genre ne bloque plus la traduction** : `${fermier^fermière}$` — la forme que le jeu emploie pour accorder selon le genre du personnage joué — était traitée comme une marque à recopier telle quelle. Son contenu, pourtant du texte affiché, était voilé au traducteur et rendu en anglais par la traduction par lot ; et le français en ajoute là où l'anglais reste neutre, si bien que **1 092 des 4 331 lignes** signalées « marque perdue » sur le parc étaient des traductions justes, refusées à l'enregistrement. Les bornes restent protégées, l'intérieur se traduit — et les marques qu'il porte restent vérifiées. La localisation française du jeu fait de même dans 10 cas sur 10.

## [1.34.1] - 2026-09-03

### Fixed

- **Une réponse HTTP 200 illisible ne détruit plus le cache de compatibilité** : la liste Pathoschild était écrite sur le disque dès la réponse reçue, avant toute vérification. Une page d'erreur de GitHub, un portail captif ou un transfert coupé rendent tous un 200 dont le contenu n'est pas lisible — l'app écrasait alors ses 919 Ko de données valides et annonçait « 0 mod » comme un succès. Ce cache sert aussi à retrouver la page Nexus des mods que smapi.io ignore, hors ligne : un seul mauvais téléchargement emportait les deux. Le journal dit désormais lequel des trois cas s'est produit.
- **Les Journaux n'inventent plus de mods** : quand SMAPI journalise une erreur sous son propre nom, l'app cherche le mod responsable en tête du message — utile pour de vraies erreurs, mais ses propres alertes y passaient aussi. « You can update 1 mod » et « Galaxy auth failure » s'affichaient donc en pastille cliquable qui ne menait nulle part, et comme groupes dans l'affichage « par mod ». Un nom deviné n'est retenu que s'il désigne un mod installé ; les noms que SMAPI écrit lui-même, eux, ne sont jamais remis en cause (1 439 sur le journal de référence, inchangés).
- **Le lien d'une mise à jour annoncée par SMAPI mène enfin à la bonne page** : SMAPI accole la version installée derrière l'adresse (`…/releases (you have 1.6.1…)`), et cette parenthèse faisait partie du lien. Le bouton « Ouvrir la page » arrivait donc sur un 404, et le lien cliquable affichait l'adresse encodée en clair. La seule mise à jour annoncée dans le journal de référence était dans ce cas.
- **Le filet de compatibilité hors ligne ne peut plus s'éteindre en silence** : la liste Pathoschild (4 720 mods, le filet quand smapi.io ne répond pas) était lue par un découpage aveugle aux fins de ligne Windows. Le dump publié est en LF aujourd'hui, mais s'il passait en CRLF, le premier commentaire du fichier emportait tout le reste : zéro verdict et zéro identifiant Nexus, sans un mot. Vérifié en convertissant le dump réel — refusé avant, 4 720 entrées après.

- **Six mods retrouvent la description de leurs options** : leur `content.json` était déclaré illisible et l'éditeur de configuration n'affichait plus que des clés brutes. Sur les 606 `content.json` du parc, **14 étaient refusés pour des formes que le jeu, lui, accepte** — une clé écrite sans guillemets, une chaîne entre apostrophes, une valeur qui court sur plusieurs lignes, une marque d'ordre des octets en tête. Douze se lisent désormais, dont sept qui décrivent des options : 126 options reviennent (95 pour `[CP] Friendable Mr Qi`, 12 pour `.HB`). Les 1 187 autres fichiers se lisent exactement comme avant.
- **Un caractère hors du plan de base ne rend plus un fichier illisible** : un emoji écrit en paire de substitution (`\uD83D\uDE00`), la forme que produit .NET, faisait échouer la lecture du `config.json` ou du `content.json` entier. Aucun cas sur le parc actuel — trois fichiers de traduction en portent, eux, et passaient déjà par un autre lecteur.
- **Le compte de raccourcis n'annonce plus des touches qui n'en sont pas** : un réglage laissé sur « None » ne lie rien, mais était compté. L'écran d'analyse affichait ainsi 76 raccourcis pour 58 liaisons réelles — 18 réglages désactivés (5 dans CJB Cheats Menu, 7 dans UI Info Suite 2) gonflaient le chiffre.

## [1.34.0] - 2026-09-03

### Changed

- **Les liens `nxm://` et téléchargements lancés pendant qu'un autre tourne — ou pendant que la feuille d'installation est ouverte — ne sont plus refusés** : ils attendent dans une file (un clic répété sur le même fichier ne duplique pas l'entrée) et démarrent tour à tour quand le créneau se libère. Les dépôts de traduction gardent l'ancien comportement.

### Fixed

- **Une archive sans manifeste nommée en clair retrouve son mod** : quand le dossier de l'archive écrit le nom en toutes lettres (`UI Info Suite 2 Alternative FR`) et que le mod, lui, le colle (`UIInfoSuite2Alt`), aucun mot n'était partagé — la feuille « à quel mod ? » proposait quatre mods, tous faux, sans le bon. Une suite de majuscules se coupe désormais avant le mot qu'elle précède.
- **Les dépôts déjà enregistrés sans identifiant se réparent au chargement** : leur nom d'archive porte l'identifiant de la page et la version, que l'app n'apprenait à relire que depuis le 29 août. Sur les 13 dépôts enregistrés, **4 retrouvent ainsi leur page et leur suivi de mise à jour** — un identifiant déjà connu, lui, n'est jamais retouché.
- **Une archive téléchargée par l'app garde le nom que Nexus lui donne** : elle était posée sous un nom en UUID, ce qui jetait l'identifiant de la page et la version que ce nom porte. Un lot de sacs ou une traduction déposés depuis un lien `nxm://` s'affichaient donc dans la fiche du mod sous un nom comme `78388FD4-DBBA-4FCD-B747-29425800BBDB`, sans suivi de mise à jour — 4 des 13 dépôts enregistrés étaient dans ce cas. Et l'identifiant de la page est retenu même si Nexus n'avait pas nommé le fichier.
- **Le nom d'une archive sans extension reconnue n'est plus tronqué** au dernier point : `FishingLogbook - FR 50233 1.1.0 …` perdait tout ce qui suivait `1.1`.
- **Une description Nexus au balisage pathologique ne peut plus tuer l'app** : `[center]` est la seule balise qui déclenche une récursion du lecteur de blocs, et 10 000 niveaux imbriqués débordaient la pile. La récursion s'arrête au huitième niveau — le centrage se perd au-delà, le texte et les images restent — et une description à 2 000 niveaux se lit désormais en 50 ms au lieu de 2,9 s.
- **Un exemple de config replié dans un spoiler ne s'ouvre plus sur du vide** : le bloc `[code]` était extrait avant conversion et remplacé par un marqueur, que la relecture du spoiler résolvait contre rien. C'est la forme la plus courante d'un spoiler de page de mod.
- **Les descriptions Nexus ne mangent plus les `<…>` qu'un auteur voulait montrer** : les entités HTML étaient décodées *avant* le retrait des balises, si bien que `&lt;ContentPackMainFolder&gt;` devenait une balise puis disparaissait. Mesuré sur 39 descriptions réelles : 3 en portaient, dont une consigne d'installation et une signature d'API C#.
- **Une balise BBCode suivie d'une parenthèse ne s'affiche plus en clair** : `[font=Tahoma](assets > …)` survivait au nettoyage final, qui épargnait toute balise suivie d'une parenthèse pour protéger les liens déjà produits. La garde ne protège plus que les liens et les couleurs que l'app émet elle-même.
- **Une destination de lien sans hôte n'est plus rendue comme un lien** : `[url=http:]` ou `[url=http://]` autour d'une URL lisible — vu chez « Happy Birthday » — produisait un lien mort dont le crochet fermant s'affichait. Le libellé reste, la destination est abandonnée ; une image sans hôte n'est plus proposée non plus.
- **Une ligne vide referme désormais un groupe d'avertissements SMAPI** : `"".allSatisfy` rendant `true` par vacuité, la ligne vide était prise pour un séparateur de tirets et le groupe restait ouvert — la puce d'un message de mod qui suivait se faisait compter parmi les mods cassés, patchés ou à accès console direct.
- **Un registre des traductions corrompu ne se perd plus en silence** : chaque écriture pose désormais une copie de secours à côté du fichier, et un fichier illisible se restaure tout seul au chargement — sans lui, la désinstallation des traductions déjà posées devenait impossible, sans qu'aucun message le dise.
- **Un échec d'écriture de l'historique d'erreurs se signale désormais** : cet historique ne se reconstruit pas (chaque journal SMAPI écrase le précédent) ; une panne disque passait jusque-là pour une sauvegarde réussie.
- **Les traductions de secours étaient cherchées par un chemin reconstruit à la main** — trois copies du même chemin à travers la VM et les managers ; un changement d'organisation des managers aurait fait chercher le module de recherche dans le vide, en silence. Les managers exposent désormais `backupsDirectory`, source unique.
- **La passe d'ancrage des versions lisait `nexusUpdates` depuis le fil du scan** — propriété publiée sur le fil principal, donc exposée à une concurrence d'accès, et consolidée par pack : un enfant de pack perdant la consolidation n'y figure pas et perd sa suggestion de version. Elle lit désormais le cache plat sous son verrou, qui a une ligne par mod.
- **« Tout activer / tout désactiver » pouvait croiser la file des bascules unitaires** — un renommage unitaire en cours rencontrait les renommages en masse sur les mêmes dossiers ; les gardes disque contenaient la collision, une garde sur la file l'empêche désormais d'exister.

## [1.33.0] - 2026-09-02

### Changed

- **Alertes système en liste unifiée triée par gravité** (critique, avertissement, information) : diagnostics SMAPI, raccourcis en collision et conflits entre mods sont désormais fusionnés et triés dans un seul écran, avec un pied « N problèmes · M critiques ». Un badge partagé (glyphe + couleur + libellé) affiche la gravité partout, jamais la couleur seule.
- **Quarantaine (doublons, dossiers isolés) plus lisible** : identités de ligne stables, couleurs reprises des tokens de l'app, troncature d'un chemin long désormais annoncée.
- **Le rapport de restauration d'une sauvegarde d'installation** quitte l'alerte texte pour un panneau à sept champs étiquetés.
- **`SystemAlertsView` et `QuarantineView` sortent de `MainView.swift`** (1519 → 1163 lignes), sans changement de comportement.
- **`activeConflictCount` dérive maintenant de `healthIssues`**, comme `systemAlertCount` — l'ancien recalcul séparé (reconstruction de `activeFolders`/`candidates` puis rappel de `liveConflictCount`) est retiré.
- **Les deux panoramas de l'écran d'alertes portent leur compte** : le rapport de raccourcis et la vue des conflits affichent le nombre de lignes détectées sur leur bouton, capsule masquée à zéro. Leur fenêtre passe de 640×580 à 980×720 — les deux alignent des noms de mods tronqués à une ligne, et un conflit en montre deux côte à côte.
- **Une ligne d'information mène désormais aux deux endroits** : la fiche du mod concerné *et* la ligne du journal. La fiche dit ce qu'est le mod, le journal ce qui s'est passé. Les lignes critiques gardent un chemin unique.

### Fixed

- **Le bouton « Restaurer » d'une sauvegarde de config de mod ne restaurait rien.** Il relisait la sauvegarde ciblée depuis un état déjà remis à `nil` par la fermeture de l'alerte de confirmation — le bouton s'affichait, la confirmation s'ouvrait, mais rien n'était restauré. Le bouton « Supprimer » portait la même faille. Les deux sont corrigés.
- **La pastille d'alertes s'allumait sur un parc sain.** Les notices SMAPI bénignes (`.info`) étaient comptées comme des problèmes dans la pastille de la barre latérale, la tuile d'accueil et le pied de l'écran d'alertes — mesuré : 7 notices bénignes, 0 échec, 0 conflit affichaient « 7 problèmes ». Elles restent visibles dans la liste, mais seules les lignes critique/avertissement comptent désormais.
- **Un mod à la fois « failed » et « skipped » aurait produit deux lignes critiques** sous deux titres différents (l'un avec la version, l'autre sans), indétectables à l'œil. Garde ajoutée par symétrie avec celle qui protège déjà les dépendances manquantes.
- **Les conflits de mods affichaient des noms de dossiers** (`ModConflictPair.folderName`) au lieu de noms de mods, seule ligne de l'écran d'alertes à le faire.
- **Le bouton d'une alerte n'emmenait nulle part de précis** : il ouvrait la liste des mods entière, jamais le mod fautif, et « Voir les journaux » ouvrait la vue générale, jamais l'erreur en cause. Chaque ligne désigne maintenant sa cible — la fiche du mod concerné, ou les journaux filtrés sur le message —, et son libellé dit laquelle.
- **Le rapport de raccourcis et le panorama des conflits étaient devenus inatteignables** en sortant `SystemAlertsView` de `MainView.swift`. Les deux reviennent en feuilles, depuis la barre d'outils de l'écran d'alertes ; le bouton « Écarter » d'un conflit redevient accessible.
- **Une ligne d'alerte s'intitulait « apiIntegration »** — un nom de symbole, en anglais. SMAPI décrivant ses propres sections (« … you can ignore this warning. ») était pris pour un mod relativisant son erreur. Les notices sans mod portent désormais un titre traduit ; la carte de santé en comptait une de trop.
- **Le bouton d'un conflit ne trouvait pas un mod installé sous un pack.** Seuls les dossiers de premier niveau étaient comparés, alors qu'un conflit peut nommer un composant.
- **Ouvrir un mod depuis une alerte tombait sur sa description**, alors que l'alerte parle de son état. La fiche s'ouvre maintenant directement sur l'onglet « État » — compatibilité, erreurs, raccourcis, conflits.

## [1.32.0] - 2026-09-02

### Changed

- **Bandeau de la fiche de sauvegarde remis à plat** : le contenu passe de deux rangées empilées à une seule rangée centrée, ce qui libère la hauteur existante — titre de 20 à 26 pt, sous-titre de 12 à 15 pt, avatar de 44 à 76 pt, vignette de ferme de 80×78 à 96×92. La hauteur du bandeau (`heroHeight`) est inchangée. Le sous-titre sépare désormais la date et le nom de la ferme par un point, et seule la ferme se tronque quand la place manque.
- **Lisibilité du texte du bandeau** : un second voile, horizontal, part du bord gauche, là où se trouve le texte, et s'efface avant la vignette. Le voile de pied seul ne couvrait pas la hauteur où le titre se pose — celui-ci se lisait donc selon la zone d'illustration qu'il recouvrait.
- **Cadrage de l'avatar** : zoom ×1,34 et remontée du visage, valeurs mesurées sur les deux illustrations. Le cadrage d'origine laissait la moitié du disque au décor de la ferme et la tête trop basse.
- **Vignettes de ferme allégées** : 248×260 → 190×200 pour un affichage à 80×78, soit 985 Ko → 588 Ko dans le bundle.
- **Lecture d'une sauvegarde 4× plus rapide** (`H-T5d`). Les scalaires de niveau `<SaveGame>` — `whichFarm`, `goldenWalnuts`, `whichModFarm` — sont écrits par le jeu **après** ses grandes collections : mesurés sur les 6 fichiers du parc, ils vivent dans le dernier 1,2 % du fichier. Les chercher sur le fichier entier coûtait environ 313 ms chacun. Ils sont désormais cherchés dans la queue, avec une **ancre** (`whichFarm`) qui vérifie qu'on a bien attrapé cette zone et fait repartir du fichier entier sinon — le résultat ne peut donc pas être pire qu'avant. Et la date (`yearForSaveGame`, `seasonForSaveGame`, `dayOfMonthForSaveGame`), qui est un champ du fermier, sort de la passe unique sur `<player>` au lieu de trois balayages de plus. Mesure : **1028 ms → 228 ms** sur la sauvegarde de 37 Mo, 1191 → 287 ms sur l'ensemble des parties listées.
- **Une sauvegarde inchangée n'est plus relue du tout.** `fetchSaves()` relisait chaque dossier à chaque rafraîchissement de la page Parties, dossiers de secours compris. La lecture est mémorisée par chemin, avec une empreinte qui croise **date de modification et taille** : la date seule ne suffit pas (restaurer une sauvegarde de secours recopie un fichier en la préservant), la taille seule non plus (éditer 500 en 600 ne la change pas). Tout chemin d'écriture — édition, suppression, duplication, restauration, inventaire — vide le cache explicitement, ce que l'empreinte seule ne pouvait pas couvrir : une restauration serait passée inaperçue et la fiche aurait continué d'afficher la sauvegarde d'avant.
- **Build incrémental de l'app** (`F2-T2`, outil de développement). `python3 build_app.py --incremental` compile en objets par fichier avec le suivi de dépendances de swiftc, au lieu de recompiler les 211 fichiers en un seul module à chaque fois. Mesuré : 141,7 s → 2,4 s pour une modification isolée, 30,1 s dans le pire cas (changement de signature dans le ViewModel). Le binaire produit porte le même nombre de symboles définis (70 791) et la même architecture. **C'est désormais le chemin par défaut**, après vérification au lancement ; `--whole-module` rend l'ancien.
- **Gains rapides sur la chaîne de build** (`F2-T1` dans la ROADMAP) : `build_app.py` ne réécrit plus `compile_commands.json` quand l'ensemble des fichiers Swift (chemin absolu + ordre) est inchangé depuis la dernière passe ; empreinte dans `.build/compile_commands.fingerprint`. `check_standards.py` met en cache son verdict par empreinte (mtime agrégé + tailles par fichier) dans `.standards-source-freshness{.counts,.info}` : un build chaud où rien n'a bougé passe de **860 ms à 49 ms (×17)**, les 10 regex sur 211 fichiers étant sautées. `--report` et `--update` court-circuitent le cache. Lecture de `L10n.swift` passée sous `with open(...)` (correction d'une fuite de FD), et retrait des commentaires `//` avant la regex `static let \w+ = "..."` (un commentaire évoquant une clé pouvait la faire déclarer « undeclared »). Net sur le build complet : ~1 s sur 2m22s — le goulot d'étranglement `swiftc` whole-module ne bouge pas et relève de `F2-T2` (refonte d'architecture : compiler en `-c` par fichier avec cache objet, ou basculer la cible UI en SPM à deux cibles).

### Fixed

- **Supprimer une partie ne demandait aucune confirmation.** Les trois points d'entrée — menu contextuel d'une carte, menu d'une ligne, bouton de la fiche — appelaient la suppression directement. Le dossier complet de la partie part à la corbeille : récupérable, mais sans avertissement, et l'inverse du réglage voisin puisque supprimer une simple *sauvegarde de secours*, elle, confirmait déjà. Les trois chemins passent désormais par une confirmation nommant la corbeille.
- **Les confirmations de la chronologie des sauvegardes ne s'ouvraient qu'à moitié.** `SaveTimelineView` portait **deux** modificateurs `.alert` : dans ce cas une seule des deux se présente. « Restaurer » ne demandait donc jamais confirmation, pendant que « Supprimer » le faisait. Changer d'API n'a fait que déplacer le perdant — mesuré dans les deux sens — et c'est le nombre de modificateurs qui est en cause, pas leur génération. Les deux confirmations passent désormais par **un seul** `.alert` piloté par un enum à deux cas. La sauvegarde ciblée transite par `presenting:` plutôt que d'être relue depuis l'état : les actions s'exécutent après la fermeture, quand le binding a déjà remis la valeur à `nil`.
- **La date de la sauvegarde pouvait être celle d'un monstre de quête.** Même faute que pour le sexe du fermier : `yearForSaveGame` et consorts étaient pris à la première occurrence du fichier, et un monstre imbriqué dans `<player>` porte les siens. Ils viennent maintenant du fermier, avec repli hors du bloc pour les sauvegardes qui ne les porteraient pas là.
- **Les deux vignettes du bandeau s'éteignaient sur une sauvegarde qui porte une icône préréglée et une ferme de mod.** Deux causes indépendantes : l'icône personnalisée prenait le pas sur le portrait illustré *quelle qu'elle soit*, or un préréglage (`preset:person`) est un pictogramme générique, strictement moins informatif que le visage qu'il remplaçait — seule une vraie image passe désormais devant (`SaveHeroPortrait`), les préréglages restant affichés dans les lignes de la liste comme toujours. Et une ferme de mod retombait sur `questionmark.square.fill`, le pictogramme du « je ne sais pas ce que c'est » : depuis qu'elle est reconnue, on sait exactement ce que c'est — une ferme dont l'illustration manque — et elle porte un glyphe de ferme.
- **La fiche de sauvegarde lisait les champs d'un monstre de quête au lieu de ceux du fermier.** Les balises du joueur étaient prises à la première occurrence du fichier ; or un monstre imbriqué **dans** `<player>` porte ses propres `<gender>`, `<hair>`, `<maxHealth>`… bien avant celles du fermier (mesuré : 294 `<gender>` dans une sauvegarde du parc, celle du fermier en quatrième position). Conséquences visibles corrigées : une fermière s'affichait avec le visage masculin, et la santé maximale lue était celle du monstre (24 au lieu de 150). Tous les champs du fermier passent désormais par ses **enfants directs** (`SavePlayerFields`), en une seule passe sur le bloc `<player>`. C'est une correction d'exactitude, pas de vitesse : mesurée sur la sauvegarde de 37 Mo du parc, cette passe coûte 37 ms pour les 12 champs, là où les regex qu'elle remplace trouvaient leur cible tôt dans le fichier et coûtaient quelques millisecondes chacune.
- **Éditer une sauvegarde écrivait dans le mauvais nœud.** Même cause côté écriture : `updateSave` visait la première occurrence du bloc `<player>`, donc celle du monstre. Sur une sauvegarde réelle, modifier la santé maximale l'écrivait dans le monstre de quête et laissait celle du fermier inchangée. L'écriture cible désormais l'enfant direct, avec repli sur l'ancien comportement pour les champs qui vivent hors de `<player>` (`goldenWalnuts`).
- **Une ferme de mod s'affichait comme « Ferme standard ».** `<whichFarm>` n'est pas toujours un entier : une ferme de mod y écrit son identifiant (`FrontierFarm`), et `Int(...) ?? 0` le faisait passer pour la ferme 0 — vignette illustrée, libellé et infobulle compris. L'identifiant est désormais reconnu et affiché comme nom de la ferme, ce qui rend aussi atteignable le repli pictogramme prévu pour ces fermes. À noter : `<whichModFarm>`, la balise sur laquelle ce repli s'appuyait, n'existe dans aucune sauvegarde du parc.
- **L'icône personnalisée d'une sauvegarde revient sur son bandeau.** Elle restait visible dans la liste mais avait disparu du bandeau de la fiche, remplacée par l'illustration générique ; elle y reprend la priorité.
- **La chevelure du repli vectoriel de l'avatar était dessinée sur le menton** (formes ancrées en bas du cadre au lieu du haut).
- **Caches d'images sous verrou.** Les deux caches statiques des vignettes de ferme et des visages étaient mutés sans protection ; ils prennent un `NSLock` dédié, comme le cache de regex voisin, et mémorisent aussi les échecs de chargement (une ressource absente relisait le disque à chaque rendu).
- **Audit Phase 1.2 §A — `currentLanguage` single owner + `detectDefaultGameDir` symlink resolution**: `StarHubTHApp.init()` no longer writes `AppleLanguages` (the `currentLanguage` `didSet` is now the sole owner — eliminates a triple write on first launch), the rejection branch is refactored to normalize-first to avoid the `didSet → didSet` cascade on an unsupported value, and the key now goes through `UDKey.appleLanguagesOverride` instead of the `"AppleLanguages"` literal (AGENTS §4.3). `detectDefaultGameDir()` resolves symlinks (`resolvingSymlinksInPath()`) before `fileExists`, per AGENTS §4.9 (`/tmp` → `/private/tmp`, `Application Support` can vary across OS versions).
- **Audit Phase 1.2 §J — `scanMods`/`manifestCache` hardening**: the `gameDir.isEmpty` path now resets `selectedMod = nil` alongside `mods = []` (prevents an orphan mod in the detail pane when the game directory is invalidated), the scan's `DispatchQueue.main.async` blocks carry `[weak self]` (AGENTS §4.6), a single `ModFolderRepairer` instance is reused across `repairIfNeeded` + `detectDuplicates`, and malformed JSON manifests are logged at `warning` level (`log("Invalid manifest for …")`) instead of silently producing a mod with empty metadata. The critical-section refactor of `manifestCache` (TOCTOU between two concurrent `stat()` calls) is deferred to §W to be tackled together with the installed-mod registry backup/restore.
- **Audit Phase 1.2 §L — `toggleMod`/`performToggle` isolated and hardened**: `toggleMod`, `processNextToggleIfNeeded`, and `performToggle` are now annotated `@MainActor`, closing the theoretical data race on the unprotected `pendingToggles` queue and `isToggling` flag (these fields are UI-driven and never touched from a background thread now) and silencing any future `@Published` mutations from background threads. The per-mod `moveItem` path now guards against an empty `folderName` (`guard !m.folderName.isEmpty`, otherwise `dstName` would collapse to `.` which `moveItem` rejects on macOS). The post-toggle `DispatchQueue.main.async` block uses `[weak self]` with a `guard let self else { completion?(); return }` fallback, so a deallocated VM still honours the completion instead of hanging the toggle queue (AGENTS §4.6).
- **Audit Phase 1.2 §W — installed mod registry hardening**: `installedModDate(for:)` now reads `installedModRegistryCache` directly under the existing lock (instead of going through `loadInstalledModRegistry()`, which lock+cache-checked twice on every per-mod lookup — 1 × `lock/unlock` per mod × ~1000 mods per scan). The V2-migration flag (`registryMigrationV2Done`) is now set **inside** the `mutateInstalledModRegistry` closure, **after** the wipe lands, so a crash mid-wipe leaves the flag at `false` and the wipe re-runs on the next scan (the previous code set the flag before the wipe, so a crash could leave the registry with stale archive-mtime entries forever). The `wasEmpty` rebuild-counter is now ferried out of the closure via a small `WasEmptyBox` reference type, which also fixes a pre-existing latent bug: the closure captured the outer `var wasEmpty = false` by value, so the post-closure log line at the end of `syncInstalledModRegistry` could never see `wasEmpty == true` — the registry rebuild message was effectively dead code. Three more `UserDefaults` keys (`modActivationTimestamps`, `installDateGrace`, `registryMigrationV2Done`) are now centralized in `UDKey.swift` per AGENTS §4.3.
- **Audit Phase 1.2 §O — `checkNexusUpdates` race + log levels fixed**: `isCheckingNexusUpdates` is now reset to `false` **after** `applySmapiResults` / `applyPathoschildFallback` finish in the `DispatchGroup.notify` callback. The previous code reset it before the heavy processing block, which let a fast user re-trigger a second `checkNexusUpdates` while the first was still applying results (on a large mod park `applySmapiResults` takes seconds). The "Pathoschild dump unavailable" log is now at `.warning` level instead of `.info` — it's a degradation of the safety net (mods without an smapi.io answer won't be picked up by the Nexus fallback), not an informational note. The `PathoschildCompatibilityList.fetch` closure in `checkNexusUpdates` was simplified by removing a dead `[weak self]` capture and `_ = self` line that did nothing (the closure never used `self`).

## [1.31.0] - 2026-09-01

### Added
- **`PathoschildNexusIndex` lit le dump Pathoschild pour récupérer le `nexusID`** : `PathoschildCompatibilityList.Entry` expose désormais le champ `nexus` du JSONC, et `PathoschildNexusIndex.loadFromCache()` construit un index `UniqueID → nexusID` hors ligne. Combiné au téléchargement systématique du dump (cf. `Changed`), cela permet à `applySmapiResults` de résoudre les mods que smapi.io omet silencieusement (cas vécu : UltraSmooth / 50971), et de les pousser vers la reprise Nexus directe (`recheckBlockedViaNexus`).

### Changed
- **Bandeau de sauvegarde** : vignette de ferme (8 fermes de base) et avatar du fermier colorés d'après la sauvegarde ; le bandeau ne dépend plus d'aucune image externe.
- **Profiles page joins the unified list pattern** (H-T5, part 1): page title and bordered container are gone, "Add" moves to a fixed toolbar, and each profile row leads with labelled columns for its key figures (mods · issues · configs) instead of stacked sentences. Issues stay clickable through to the diagnostics sheet; a zero reads neutral, a non-zero adds a warning glyph. The French-coverage and orphan-configs badges are unchanged.
- **Saves page follows the same pattern** (H-T5, part 2): the toolbar gains an inline search field (replacing the system `.searchable`, same filtering as you type) with the view-mode toggle and reload; sort and tag filter become chips. The list leaves its `Form` for the standard fixed-header/scrolling-list/fixed-footer layout — the count and auto-fetch note now live in that footer in both list and grid modes. Each row shows the farmer, farm and in-game date, with money and total earned as aligned columns instead of a long sentence; the grid cards drop their hover zoom.
- **The save editor opens on a hero band and key figures** (H-T5, part 3): the farmer's avatar, name, farm and in-game date sit on a neutral band above a three-column strip (in-game date · money · total earned), with the backup-history button moved to a thin band underneath — the editing form below is unchanged.
- **The Parties sheets move to design tokens** (H-T5, part 4): the profile diagnostics sheet, the backup timeline and the duplicate/branch sheets drop their last hardcoded fonts and colors. "Not installed" in the dependency gaps now carries a warning glyph (never colour alone), the timeline's "Branch" action uses the app's installed tint, and the timeline's pencil/trash buttons meet the 18×18 hover target so their tooltips can actually show.

### Fixed
- **`AppDelegate` isolé sur le fil principal** : annotation `@MainActor` ajoutée sur la classe pour verrouiller au niveau du type la garantie que `pendingURLs`/`isReady` ne sont jamais modifiés hors du fil principal (AppKit le faisait déjà, mais la convention était implicite).
- **Deux avertissements triviaux retirés** : `await` superflu sur `log(...)` (VM:1356, `log` est synchrone) et `??` sur une valeur non optionnelle autour de `L(L10n.VM.defaultFarmerName)` (VM:2499, `L(_:)` retourne `String` non-optionnel). Aucun changement de comportement ; les 6 avertissements Sendable restants sont hors périmètre.
- **Clé `AppleLanguages` centralisée dans `UDKey.swift`** : la chaîne littérale écrite au lancement (`forKey: "AppleLanguages"`) passe par la constante `UDKey.appleLanguagesOverride`, conformément à §4.3 d'AGENTS.md.
- **Les vignettes de ferme du bandeau de sauvegarde deviennent des illustrations** : les glyphes vectoriels dessinés à la main étaient illisibles à 80×56 — les 8 fermes vanilla s'affichent désormais en vignettes illustrées embarquées (ordre du wiki), et une ferme de mod retombe sur un pictogramme proportionnel. L'avatar du fermier est corrigé du même coup.
- **Le bandeau de la fiche de sauvegarde porte l'illustration de l'écran de lancement**, avec un voile dégradé en pied pour que le nom du fermier reste lisible par-dessus.
- **L'avatar du fermier devient une vignette circulaire sur le visage du personnage** — fermier ou fermière selon le sexe lu dans la sauvegarde (`<gender>`), avec liseré et ombre pour se détacher du bandeau ; la vignette de ferme, quasi carrée, garde son toit entier.
- **L'avatar du fermier du bandeau de sauvegarde lit les vraies balises du jeu** : la coiffure vit dans `<hair>` et la couleur dans `<hairstyleColor>` (une couleur R/G/B libre, pas un index) — les balises `<hairStyle>`/`<hairColor>` supposées n'existent pas, et l'avatar restait chauve, couleur 0, sur toutes les sauvegardes. *(Correction du 2026-09-02 : ces valeurs ne sont rendues que par le repli vectoriel — l'illustration du visage, elle, est fixe par sexe.)*
- **La fenêtre de succès défile quand un pack pose beaucoup de mods** : la liste des mods installés est bornée et défilante — le titre et le bouton restent visibles même à 15 noms ou plus, au lieu d'être coupés hors cadre.
- **Les packs de plus de 10 mods s'installent** : la limite refusait des packs Nexus réels (« Hidden Pelican Village », 13 composants ; « MultiverseArchive », 15) avec « trop de mods » — elle monte à 50, seules les archives absurdes restent refusées.
- **Les mises à jour Nexus que smapi.io omet silencieusement sont détectées** : smapi.io renvoie parfois une entrée avec `metadata: nil, errors: []` pour un `UniqueID` qu'elle ne connaît pas (cas vécu : UltraSmooth / 50971, et ~515 mods du parc mesuré). `applySmapiResults` ne peuplait `blocked` que sur `errors.first`, donc ces mods restaient sans reprise. Le dump Pathoschild est désormais téléchargé systématiquement (pas seulement sur échec smapi.io), son champ `nexus` est décodé, et tout mod envoyé mais sans réponse smapi.io est poussé vers `recheckBlockedViaNexus` avec un `metadataNexusId` issu soit de l'override manuel (champ « Nexus Mod ID » de la fiche détail), soit du dump Pathoschild. Sur le parc : **26 → 515 mods repris, 2 → 15 mises à jour détectées** par vérification.
- **Le filet Pathoschild couvre le pire cas et le cas vécu** : avant, `PathoschildCompatibilityList.fetch` n'était appelé que sur échec smapi.io, donc le cache `pathoschild_mods.jsonc` n'était jamais posé sur un parc où smapi.io répond (même partiellement). Le déclenchement est désormais systématique, synchronisé avec smapi.io par un `DispatchGroup`, et alimente `PathoschildNexusIndex` pour `applySmapiResults`. Le coût reste marginal : 1 requête HTTPS de ~4 Mo au premier lancement, cachée 6 h (comportement existant, juste déplacé hors de la branche échec).
- **Déposer plusieurs archives d'un coup les traite toutes** : seul le premier zip du dépôt était analysé, les autres ignorés en silence. Chaque archive a maintenant sa fiche l'une après l'autre (bouton « Terminé » enchaîne), un fichier étranger glissé dans le lot est écarté, et une archive refusée ou annulée n'arrête pas les suivantes.
- **Les noms des types de ferme sont désormais localisés en français et anglais** (auparavant codés en dur en thaï dans `SaveManager.farmTypeName`).
- **Phantom updates on mods whose author doesn't bump the manifest** (X9): the Nexus label an author sets on a file and the version inside the archive's manifest are two different vocabularies — when they diverge (real case: labels moved 1→5 in two days, manifest stuck at 1.2.0), the update row came back after every install. When the app itself downloaded the file, it now remembers which Nexus file it laid down, and the check judges by that: an update exists only when the page publishes a **newer** main file than the one held — labels no longer decide. This also catches re-uploads at the same version number (a new file id means a re-upload). Manual installs keep the label-based rule; `nxm://` links and pack installs are left out for now.

## [1.30.0] - 2026-08-31

### Added
- **Update checks no longer hit smapi.io on every launch**: a check that returned a response keeps the next automatic one away for 12 hours — the list still opens on the cached results. The manual "Check" button on the Updates page always refreshes.
- **Pathoschild list as a fallback when smapi.io is silent** (A2-T3): if the live check fails or times out, the app fetches `Pathoschild/SmapiCompatibilityList`'s `data/mods.jsonc` dump, joins it on `UniqueID`, and fills in the verdicts that smapi.io didn't return. The compatibility health card now carries a small badge naming the source — smapi.io (live), the Pathoschild dump, or the cached dump with its date — so a fallback isn't mistaken for fresh data. The dump is cached on disk for 6 hours and re-used when the network is down.
- **A mod with a hand-installed French translation can now be declared** (A3-T6): when the registry has no entry for a mod but its folder ships an `i18n/fr.json` (or `i18n/fr/*.json`), the translation tab on the mod page now shows a "Translation present, origin unknown" banner with two actions — search Nexus, or declare manually (Nexus mod id + name + optional version). The declaration is stored alongside installed translations, back-compatibly, and undeclaring only touches the registry — files on disk are not modified, since the app never installed them.

### Fixed

- **The update check compared against an outdated main file** (X8): with several MAIN files listed on Nexus, the check took the first one returned instead of the most recent (`uploaded_timestamp`) — a mod could read up to date while a newer MAIN exists, or report an older version than the real one. The comparison now takes the newest MAIN.
- **"Download mod" no longer resolves to an outdated main file**: when no specific file is designated (direct install, translations), the downloader took the first MAIN returned; it now takes the most recent one — the same rule as the update check.

## [1.29.0] - 2026-08-30

### Added
- **Conflict rows now name the patches fighting over the asset** when Content Patcher logged them right after the error ("Affected patches: Pack > Patch"). The row stays silent if the log dropped those `TRACE` entries.
- **A grid mode joins the mod list**: cards in the Discover style, one per pack or mod, opening the detail page on click. Each card carries the cached Nexus screenshot, its category, and tells at a glance whether the mod is active or paused. A flat pack doesn't borrow its first component's picture. The dense-list / grid choice persists across sessions.
- **The mod detail page is rebuilt on the Discover pattern**: full-width image banner, a strip of key figures — version, freshness, size, languages — and the action that matters, enable or pause, as a single switch, alongside favorites, config, conflict reporting, delete, and a button that reveals the mod's folder in the Finder. The mod's state (compatibility, translation, errors, keybinds, conflicts) gets its own "State" tab; toolbar chevrons walk the current scope without returning to the list, and a pack component's page leads back to its pack's.

### Changed
- **The mod list speaks the app's language.** Search lives in the toolbar, journal-style, and row colors and sizes move to design-system tokens — a paused mod reads as a glyph, never color alone.
- **The "config" and "favorites" filter pills shrink to their glyph**, the label moving to the tooltip: the toolbar's second row breathes, the favorites count stays visible.
- **Filter menus report what the view contains**: categories, inferred types, and translation states are now counted on the displayed scope ("All", "Enabled", "Paused", "Issues") rather than the whole library.
- **A card with no Nexus screenshot shows the app illustration** instead of a gray rectangle — 148 of the 887 folders have no picture to serve.
- **The toolbar's active profile leads to the profiles page.**
- **Anomaly, note, and per-profile config align in the metadata band**, in fixed columns from one row to the next instead of trailing the name's length. Anomaly and note also open on click, as a popover; the grid card carries the same attributes as the row.

### Fixed
- **A mod's size vanished on activation**: the toggle renames its folder (the pause dot), and the size measurement stayed indexed under the old name until the next full scan — the detail page and the rows showed "—". The measurement now follows the rename, and the "paused size" subtotal with it.
- **Three icons were missing from filter menus**: two symbols don't exist on macOS 26 ("Name (Z-A)", "To translate"), and the active sort replaced its own icon with a redundant checkmark — the menu button already names the current sort.
- **The anomaly badge's tooltip never opened**: its hover target was too small for the stationary hover macOS requires.
- **A pack component started left of its pack's name**: its indent was a flat constant instead of being computed from the chevron and star preceding it.

## [1.28.0] - 2026-08-30

### Added
- **Les incompatibilités entre mods se voient.** « Alertes système » reprend les paires que Content Patcher journalise quand deux packs veulent le même asset exclusif (« Neither will be applied ») — sans rien déduire. Depuis la fiche, on signale une incompatibilité à la main ou on écarte un faux positif ; activer un mod dont le pair signalé ou observé est actif demande confirmation, une paire dormante n'interrompt rien ; la pastille « Alertes système » compte les paires dont les deux mods sont actifs.
- **La fiche d'un mod montre le paragraphe de compatibilité de son auteur** quand la description Nexus en écrit un (15 % des mods) : la phrase remonte telle quelle, c'est l'utilisateur qui juge.

## [1.27.0] - 2026-08-29

### Added
- **Les raccourcis clavier qui se marchent dessus se voient.** Un rapport lit les touches que déclarent les mods installés — 141 liaisons sur les 92 mods actifs — et signale les **18 collisions** entre mods et les **11 conflits avec les touches du jeu**. La pastille « Alertes système » les compte.
- **La fiche d'un mod montre ses propres conflits de touches**, et un bouton mène droit à la configuration à corriger — depuis la fiche comme depuis le rapport.
- **Une traduction déposée à la main retrouve sa page Nexus toute seule.** Le nom du fichier téléchargé porte l'identifiant et la version (`… FR 46333 2.9.0 2026-08-10T13-50Z …`, ou `…-34339-1-0-1748539543`) : l'app les lit au dépôt au lieu d'afficher « aucune vérification de mise à jour » et d'attendre un rattachement à la main. Un nom qui ne dit rien ne fait rien inventer.

### Changed
- **La navigation est refaite** : un seul style d'item pour les 13 destinations, rangées en quatre familles (Bibliothèque, Parties, Santé & secours, Application), et les badges passent en capsule sur l'item — la zone de statut séparée disparaît. Aucune destination retirée ni enterrée.
- **L'accueil devient un tableau de bord** : quatre compteurs cliquables — mises à jour, alertes SMAPI, quarantaine, parc — toujours affichés, zéros compris, et une carte de lancement qui dit d'un coup d'œil si on peut jouer, avec l'action qui lève l'empêchement quand il y en a un.
- **Les Réglages absorbent l'identité de l'installation** : dossier du jeu, gestion SMAPI, extensions principales et crédits quittent l'accueil. « Installer SMAPI » y reste tant que SMAPI manque.

### Fixed
- **Une traduction emballée deux fois trouve enfin son mod.** Certaines archives répètent leur nom avant le dossier visé (`… FR - v2.9.0/… FR - v2.9.0/UIInfoSuite2Alt/i18n/fr.json`) : l'app s'arrêtait au premier emballage et proposait quatre destinations dont aucune n'était la bonne. Elle descend maintenant jusqu'au mod installé et dépose le fichier sans rien demander.

## [1.26.0] - 2026-08-28

### Added
- **Les réglages d'un mod sont enfin décrits, quand le mod les décrit.** Les content packs publient un schéma à côté de leur contenu : l'éditeur en tire les **sections** à la place de la liste à plat, une **explication sous chaque nom** — 1926 réglages du parc en gagnent une —, et une **liste déroulante** là où il fallait deviner la valeur à taper (954 réglages). Les libellés sont pris dans les traductions du pack lui-même, en français quand il en a : 1889 réglages y gagnent un nom lisible à la place de leur clé. Un réglage qui s'écarte de ce que l'auteur avait prévu porte une pastille « modifié » et un bouton pour y revenir. Les mods qui ne décrivent rien s'affichent comme avant.
- **Un auteur peut annoncer ce que sa mise à jour casse : l'app le montre avant d'écraser.** `UpdateCautionMessage` (extension Stardrop, ignorée par SMAPI) s'affiche en avertissement dans l'aperçu d'installation, pour chaque mod déjà installé concerné. Le message apparaît tel que l'auteur l'a écrit — en anglais le plus souvent ; seul l'habillage de la bannière est traduit. Aucun mod du parc ne l'expose encore.
- **La version de l'app s'affiche dans les Réglages**, en pied de page sous la dernière section — elle n'était lisible que sur l'accueil.

### Changed
- **Les réglages d'un mod s'affichent dans l'ordre où son auteur les a écrits**, et non plus par ordre alphabétique — qui séparait des options faites pour aller ensemble (`BigSilo_BuildCost` atterrissait à côté de `BigSilo`, loin du groupe où l'auteur l'avait rangé). 363 des 462 configurations du parc étaient réordonnées.
- **Modifier un réglage ne réécrit plus tout le fichier.** Seule la valeur touchée change ; le reste garde la forme exacte que l'auteur lui a donnée, `1.50` compris. Un fichier de configuration écrit avec des commentaires ou une virgule traînante s'ouvre désormais au lieu d'afficher « Format JSON invalide » : c'est ce que le jeu accepte lui-même.
- **L'enregistrement met la configuration précédente dans les sauvegardes de configurations** — datée et visible depuis leur écran — au lieu de déposer un `config.json.bak` dans le dossier du mod ; une par mod et par jour — c'est la première du jour qui fait filet, celle d'avant la première modification. Y compris quand le mod est en pause. « Restaurer la configuration » charge la version sauvegardée dans l'éditeur : c'est « Enregistrer » qui l'applique, après avoir mis l'actuelle à l'abri.
- **Quota Nexus épuisé : l'attendre, pas le tester tous les quarts d'heure.** L'instant de remise à zéro est connu depuis le relevé des en-têtes `x-rl-*` (2 000 requêtes/heure, 20 000/jour) : l'attente s'y aligne désormais. Sans cet instant, le plafond de 15 minutes reste.

### Fixed
- **L'éditeur de configuration s'ouvre sur les réglages**, et non plus sur le JSON brut, et ses contrôles s'alignent en colonne au lieu de tomber à trois abscisses différentes.
- **La description d'un réglage n'est plus tronquée à deux lignes** — elle s'affiche entière ; c'est souvent la seule chose qui explique à quoi sert le réglage. 158 des 1926 descriptions du parc dépassaient deux lignes, jusqu'à cinq pour la plus longue.
- **Un réglage à virgule s'affichait arrondi** — `0,5` s'affichait `0`, `1,25` s'affichait `1` — et le champ refusait ensuite la valeur qu'il venait d'afficher. 758 des 11 891 réglages du parc sont concernés.

## [1.25.0] - 2026-08-28

### Added
- **Onglet « Découvrir » : trouver un mod sans en avoir un pour point de départ.** Trois sections servies par Nexus — tendances, mises à jour récentes, sélection française — plus une recherche par nom. Chaque carte dit si le mod est déjà dans le parc, et « masquer les installés » affiche toujours combien il a masqué. Les listes sont mises en cache 24 h ; seul le bouton de rafraîchissement redemande au réseau.
- **Fiche éclair depuis une carte** — description rendue comme sur la page du mod, catégorie, auteur, endossements, et « Ouvrir sur Nexus » pour ramener le fichier dans l'app par `nxm://`. Sans clé d'API, l'onglet le dit au lieu de rester vide ; un quota atteint et une panne réseau ont chacun leur message.
- **Installer un mod directement depuis sa fiche.** Le bouton emprunte la chaîne des mises à jour — le fichier principal est résolu, téléchargé, et la feuille d'installation habituelle prend le relais. Il demande un compte Nexus Premium, faute de quoi l'API de lien refuse la demande ; sur un compte gratuit le bouton est grisé et le dit, « Ouvrir sur Nexus » restant la voie de toujours. Un mod déjà installé n'est pas réinstallé depuis la vitrine : sa mise à jour se fait depuis la liste des mods.
- **La catégorie sur chaque carte, et un filtre par catégorie.** La pastille est celle de la liste des mods installés — même couleur, même nom traduit. Le filtre part au serveur Nexus : choisir « Portraits » redemande des portraits plutôt que de trier les vingt mods déjà reçus, qui se répartissent sur une quinzaine de catégories. Il vaut pour les sections **et** pour les résultats de recherche, de sorte que le total annoncé parle du même ensemble que les cartes ; chaque catégorie garde son propre cache de 24 h.
- **Les cartes portent la vignette du mod** quand Nexus en sert une, sa place étant réservée dans tous les cas — beaucoup de traductions n'ont pas d'image, et une carte plus courte décalerait toute la rangée. Les images sont gardées en mémoire d'un défilement à l'autre. Les sections écartent les traductions d'autres langues que le français ; la recherche par nom, elle, rend ce qu'on lui a demandé.
- **Voir plus de mods dans une section, et dans les résultats de recherche.** Chaque bande s'arrêtait à vingt mods sur des sections qui en comptent des milliers ; un bouton en demande la suite et l'ajoute à ce qui est déjà là, sans doublon. Il disparaît quand tout est chargé.

### Changed
- **L'onglet Découvrir redessiné.** Une seule rangée de commandes au lieu de trois — les trois boutons de rafraîchissement des sections déclenchaient tous le même rechargement. La carte occupe désormais sa case de grille, sa vignette passe en 16/9 pleine largeur (elle laissait deux marges grises), et « Installé » se pose sur l'image en pastille verte pleine, lisible sur une vignette claire comme sombre, plutôt qu'en bas de pile. La fiche s'ouvre sur un bandeau illustré et une bande de quatre chiffres — endossements, version, âge de la mise à jour, catégorie.
- **Les sections s'affichent en grille, quatre mods d'abord.** Elles défilaient horizontalement : sur la largeur d'un écran, 4 ou 5 mods visibles sur 20, sans ascenseur pour dire qu'il y en avait d'autres. « Voir plus » déplie maintenant de quatre en quatre — d'abord ce qui est déjà en cache, puis la tranche suivante demandée au serveur — et une barre de liens saute directement à une section, y compris quand celle du dessus a été dépliée.
- **Un état vide propose ce qui le lève.** Sans clé d'API, il mène aux réglages ; trop filtré, il retire les filtres ; en panne, il réessaie — au lieu d'un simple constat. Le message de panne devient un bandeau visible plutôt qu'une ligne de légende.
- **« Ouvrir sur Nexus » ouvre l'onglet des fichiers** et referme la fiche derrière lui, au lieu de laisser la modale ouverte sur la description qu'on vient de quitter. Sur un compte gratuit, c'est aussi lui qui devient le bouton principal : l'installation directe y étant refusée par l'API, autant mettre en avant le chemin qui marche.
- **« 20 affichés sur 33 204 » ne comparait rien à rien.** Le second nombre était le catalogue entier du jeu, sans rapport avec la bande. Les sections annoncent maintenant ce qui est montré par rapport à ce qui a été **reçu** — ce que la mention voulait dire depuis le début : signaler qu'un filtre a écarté des mods. Les résultats de recherche gardent leur total serveur, qui lui dit bien que la liste est plafonnée.

### Fixed
- **La pastille « installé » s'allume dès la fin de l'installation.** Elle attendait le scan complet du parc — passe de réparation comprise, deux parcours de plus de cent mille fichiers — soit plusieurs secondes pendant lesquelles le mod qu'on venait d'installer s'affichait comme absent. L'app retient maintenant la page d'où vient l'installation immédiatement, y compris pour un pack livrant plusieurs dossiers et pour un mod dont le manifeste porte déjà son identifiant.
- **Le filtre par catégorie accepte un second choix.** Chaque sélection reconstruit la vitrine et la recherche affichée, donc la hiérarchie sous le menu ouvert : le choix suivant n'était plus pris en compte.
- **Une panne réseau ne laisse plus son bandeau d'erreur en haut de l'onglet.** Le message n'était effacé nulle part : une fois affiché, il survivait à tous les chargements réussis qui suivaient. Il disparaît maintenant dès la tentative suivante, et une section qui ne parvient pas à se rafraîchir le dit au lieu de laisser croire que ses mods sont à jour.
- **Une section vide ne dit plus « Rien n'est encore chargé ».** Elle avait pourtant répondu — ce sont les filtres qui ne laissaient rien passer, et le message invitait à rafraîchir pour rien.
- **Le cache des images est borné** (400 vignettes, 128 Mo, au poids réel des pixels). Il ne rendait la mémoire que sous la pression du système, alors que dérouler la vitrine peut demander des centaines de vignettes.

## [1.24.0] - 2026-08-27

### Added
- **Les mods que smapi.io refuse de juger sont repris auprès de Nexus.** Un mod dont smapi.io ne sait rien dire — page introuvable, aucune version indexable, clé de mise à jour malformée — restait sans verdict d'aucune source, et la fenêtre passait dessus en silence. Après chaque vérification, l'app interroge Nexus pour ceux-là (sans clé d'API, elle s'abstient), et un mod tranché quitte la liste des invérifiables. Sur le parc de référence : 52 mods repris sur 42 pages, et **10 mises à jour trouvées là où smapi.io seule n'en voyait que 3**. Deux comparaisons sont refusées volontairement — une page revendiquée par des mods de versions différentes, et un correctif `-unofficial` face à l'officiel de même numéro.
- **Le journal nomme chaque mod que la reprise Nexus tranche**, avec la version installée et celle de la page dans les deux cas. Une mise à jour trouvée finit dans la fenêtre, mais un mod *confirmé à jour* n'apparaissait nulle part — alors que c'est précisément le verdict qu'on vient de gagner sur un mod qui n'en avait d'aucune source. Une page qui ne publie aucune version le dit aussi, en comptant les mods qu'elle laisse sans réponse.

### Fixed
- **Un lot de 150 mods ne disparaît plus parce qu'un seul déplaît à smapi.io.** Le service répond « tout va bien » et une liste vide quand une entrée du lot lui est indigeste — 150 mods repartaient alors sans verdict, sans erreur, et sans que rien ne le dise. Un lot vide est désormais redécoupé jusqu'à isoler le mod fautif, qui rejoint la liste des invérifiables au lieu d'emporter ses voisins. Sur le parc de référence, un mod en pause dont l'auteur a livré un numéro de version non substitué privait 149 autres mods de toute vérification.
- **Un profil supprimé n'abandonne plus ses configs mémorisées sur le disque.** Le magasin d'un profil vivait dans `Application Support`, indexé sur son identifiant ; le supprimer laissait le fichier derrière, que plus rien ne lisait, ne nommait ni n'effaçait. Il part maintenant avec le profil, et la confirmation prévient de ce qui va disparaître quand il y a quelque chose à perdre. Les magasins laissés par des suppressions antérieures sont retirés au démarrage — jamais quand la liste des profils est vide, une préférence illisible ne devant pas passer pour « plus aucun profil ».

## [1.23.0] - 2026-08-27

### Added
- **Configurations par profil** — un mod peut désormais garder un `config.json` différent selon le profil. Le réglage se prend sur sa fiche ; le fichier est mémorisé quand on quitte un profil et restauré quand on y revient. Rien n'est écrit tant que le profil d'arrivée n'a rien mémorisé. Basculer de profil pendant que le jeu est ouvert ne mémorise rien : SMAPI garde les configs en mémoire et les réécrit à sa fermeture, donc l'app refuse volontairement d'y toucher et le journal le dit — les réglages changés depuis le dernier changement de profil « propre » ne sont pas mémorisés, et le prochain changement les écrase.
- **Comparer ce que deux profils retiennent d'un mod** — « Comparer avec… » sur la fiche d'un mod dont les configs sont gérées par profil montre, clé à clé et dans l'ordre du fichier, ce que le profil actif et un autre profil ont mémorisé de son `config.json` : les clés propres à l'un, celles propres à l'autre, et les valeurs qui divergent côte à côte. Lecture seule. Une config mémorisée illisible le signale, plutôt que d'afficher une comparaison inventée.
- **La fiche d'un profil compte ses configs mémorisées** — et nomme celles dont le mod n'est plus installé. Ces configs-là sont **gardées, pas purgées** : réinstaller le mod lui rend ses réglages.

### Changed
- **La restauration d'une config fusionne au lieu d'écraser.** Un mod mis à jour depuis la dernière mémorisation a souvent gagné des clés dans son `config.json` ; les réécrire tels que le profil les avait retenus les effaçait. Le fichier sur disque sert désormais de base, les réglages du profil se réappliquent par-dessus, et le journal distingue ce qui a été fusionné de ce qui a été restauré tel quel — un texte illisible retombe sur l'ancien comportement plutôt que d'être abandonné.
- **Supprimer un profil actif laisse choisir lequel activer ensuite.** L'app ne proposait que le profil par défaut ; elle propose maintenant chacun des profils restants, dans l'ordre de la liste. Supprimer sans en activer aucun reste possible et le bouton le dit — rien ne déplace de dossiers sans un clic explicite.
- **Les mises à jour se lisent par ordre alphabétique.** La liste annonçait « les plus récemment mises en ligne d'abord » — une promesse devenue fausse au passage à smapi.io, qui ne renvoie aucune date de mise en ligne : le tri portait donc sur des valeurs toutes égales, et pouvait rendre un ordre différent d'une vérification à l'autre sans que rien n'ait bougé. Les mods sont désormais triés par nom, casse et accents ignorés, comme la liste des alertes SMAPI juste au-dessus ; les mods invérifiables aussi. La mention d'ordre disparaît de l'en-tête : une liste alphabétique se voit.

### Fixed
- **La fenêtre des mises à jour taisait les mods invérifiables** — quand smapi.io répond une erreur pour un mod (page retirée, aucune version exploitable…), la fenêtre concluait « Tous les mods sont à jour » alors qu'il n'avait de verdict d'aucune source. Ces mods sont désormais comptés et nommés avec leur motif, et le satisfecit ne parle plus que des mods vérifiables.

## [1.22.0] - 2026-08-27

### Added
- **Un téléchargement Nexus ne se fait plus en aveugle.** Un mod de 500 Mo n'avait pour tout témoin qu'un rond qui tourne : ni progression, ni temps restant, ni moyen d'arrêter. Le pied de la barre latérale montre désormais le mod téléchargé, le volume reçu, le débit, le temps restant, et porte un bouton d'annulation — visible quel que soit l'onglet, puisqu'un lien `nxm://` peut arriver du navigateur à tout moment. Le pourcentage et l'annulation sont repris sur la ligne des mises à jour. Quand le serveur n'annonce pas la taille du fichier — fréquent sur un CDN —, ni barre ni pourcentage ni estimation : seulement le volume et le débit, qui eux sont vrais. Annuler son propre téléchargement n'ouvre plus d'alerte d'erreur.
- **Un profil dit ce qu'il affichera en français.** La ligne du profil porte désormais une pastille « FR 94 % · 23 à traduire », et l'écran de diagnostic nomme les mods concernés, du plus gros reste au plus petit, avec un bouton qui ouvre directement l'onglet Traduction du mod. Mesuré sur trois profils réels : 94 %, 86 % et 93 % des clés, pour 23, 50 et 21 mods à traduire. Une clé sans traduction s'affiche en anglais — rien n'est cassé, et l'écran le dit. Les mods qui n'ont rien à traduire et ceux qui ne sont plus installés ne comptent pas. La mesure est **gardée d'une session à l'autre**, validée par l'empreinte des fichiers de traduction de chaque mod : 14,8 s la première fois, 2,7 s ensuite — et un mod retraduit est remesuré tout seul.

### Changed
- **Le journal nomme le mod, au lieu de son seul numéro.** « Téléchargement du mod 41318 » demandait d'ouvrir Nexus pour savoir de quoi il s'agissait ; c'est désormais « Téléchargement de « Kalash's More Fruit Trees » (mod 41318) », et la bannière de la barre latérale porte le nom plutôt que le numéro. Le nom vient des mods installés ou de la liste des mises à jour ; quand aucun des deux ne le connaît — un lien `nxm://` pour un mod jamais vu —, le numéro seul reste, plutôt qu'un nom inventé.
- **La fenêtre des mises à jour dit ce qu'elle montre.** Sans mise à jour Nexus, elle répondait « Aucune alerte système » — le libellé d'une autre page. Les mods signalés par SMAPI n'avaient aucun en-tête, leur version s'affichait nue sous le nom du mod alors que c'est la version *disponible*, une phrase leur prêtait « de nouvelles fonctionnalités et des corrections de bugs » que l'app ne connaît pas, et leur bouton disait « Télécharger » alors qu'il ouvre une fiche où rien ne se télécharge. Ces mods sont maintenant triés par nom — SMAPI les listait dans son ordre de chargement, qui change d'un lancement à l'autre — et la liste Nexus annonce le sien : les plus récemment mises en ligne d'abord.

### Fixed
- **Une archive aux noms de fichiers à l'ancienne s'installe désormais.** `/usr/bin/unzip` refuse de créer un nom qui n'est pas de l'UTF-8 valide — les vieux zips encodent les leurs à la mode DOS — et il s'arrête en cours de route, après avoir extrait le reste. L'installation échouait alors sans rien dire. Elle se reprend maintenant avec `7zz` ou `unar`, qui transcrivent ces noms correctement. Mesuré sur « Kalash's More Fruit Trees » : `unzip` s'arrêtait à 315 fichiers sur 320, le repli les installe tous.
- **Le journal reçoit les erreurs d'installation.** Une extraction qui échouait ne laissait aucune trace consultable : il fallait relancer l'app depuis un terminal pour lire ce que l'outil avait dit. Le journal porte désormais le statut de l'extracteur et son message, ainsi qu'une note quand l'extraction a dû s'y reprendre avec un autre outil.
- **L'installation d'un gros mod ne se fige plus sur « Analyse de l'archive… ».** Le contrôle anti-zip-slip attendait la fin de `unzip` avant de lire ce que celui-ci écrivait. Passé la capacité d'un tube — 64 Ko, soit environ 1 500 fichiers —, les deux se bloquaient l'un l'autre : l'app restait sur l'analyse, et le processus `unzip` survivait, immobile. Un mod à 3 000 entrées produit 411 Ko de listing. Au passage, une archive qui contient deux fois le même chemin ne peut plus poser de question à laquelle personne ne répondra.

## [1.21.0] - 2026-08-27

### Added
- **Un mod peut porter une note, et la liste s'en souvient.** « Désactivé en multi car désync », « à mettre à jour » : des choses qu'on sait un jour et qu'on cherche six mois plus tard. La note s'écrit sur la fiche, se sauvegarde d'un clic ailleurs (pas de bouton), et vit **dans le profil actif** — elle documente l'usage de ce mod dans ce profil et change avec lui. L'icône près du nom la signale dans la liste, note entière en infobulle. Les profils existants se relisent sans rien perdre ; une note vidée est retirée plutôt que rangée vide.
- **La fiche d'un mod dit son âge quand il n'est plus mis à jour.** « Dernière mise à jour : 12/03/2021 » demandait une soustraction mentale ; la ligne dit désormais « 12/03/2021 · il y a 5 ans » — mais seulement à partir d'un an révolu, une mise à jour récente se lisant fraîche d'elle-même. La date de création Nexus reste non demandée : l'ancienneté de la dernière mise à jour est le signal qui décide.
- **La commande d'installation de l'outil RAR se copie d'un clic.** L'erreur d'extraction `.rar` la donne en toutes lettres (`brew install unar`) — il fallait la recopier à la main dans Terminal. L'alerte propose désormais « Copier la commande », sur cette erreur seule : aucune autre erreur d'installation n'en porte.
- **Un mod sans page Nexus en retrouve une, quand smapi.io la connaît.** Chaque vérification de mises à jour reçoit déjà l'identifiant Nexus de tout mod que la base de compatibilité connaît — l'app le jetait, sauf sur les lignes de mise à jour. Sans identifiant, un mod n'a ni suivi de version, ni bouton vers sa page, ni recherche de traduction, et rien ne le disait. Sur un parc réel, **148 mods n'ont aucune clé Nexus dans leur manifeste et 30 sont pourtant identifiés** : dix avaient été renseignés à la main, et **les dix concordent exactement** avec ce que smapi.io répond. Les 20 autres sont désormais reliés tout seuls. Ce qui est saisi à la main n'est jamais écrasé, et le manifeste garde le dernier mot.
- **Un mod que smapi.io ne connaît pas non plus peut être identifié à partir de son seul nom.** Sa fiche propose une recherche Nexus par nom, pour les 83 mods du parc réel restés sans identifiant. Les traductions sont écartées d'office — **61 % des candidats rendus**, mesuré, et le titre d'une traduction commence toujours par celui du mod, donc rien d'autre ne les sépare. La concordance d'auteur n'ordonne que la liste : le même mod publie parfois sous un autre pseudo, et filtrer dessus perdrait des candidats justes. Rien n'est relié sans un clic explicite — un mod lié à la mauvaise fiche suit les mauvaises mises à jour — et « aucun résultat », la réponse la plus fréquente (deux mods sur trois), est écrite en toutes lettres plutôt que laissée à deviner.
- **La quarantaine et les alertes système se rafraîchissent sur demande.** Aucun chemin ne rafraîchissait ces deux pages sans repasser par l'accueil : le rapport de quarantaine datait du dernier scan, les alertes du dernier lancement du jeu. « Relancer l'analyse » rejoue le rafraîchissement complet, réparation incluse, et se met en pause le temps du scan ; « Revérifier le journal » relit le seul journal SMAPI, sans réanalyser tout le parc — et reste proposé quand tout est vert, car un journal silencieux avant une installation ne dit rien d'après. Ces deux pages sont désormais **toujours dans la barre latérale** : elles n'y apparaissaient qu'après un problème, ce qui rendait la vérification inaccessible tant que tout allait bien — seule la pastille de compteur disparaît à zéro. La page des alertes proclamait aussi « Tous les mods sont à jour » en l'absence d'erreur — un message propre aux mises à jour Nexus, sans rapport avec elle ; elle dit désormais ce qu'elle est.

### Changed
- **La liste des mods suit l'alphabet, packs mêlés.** Les packs occupaient le haut de la liste et les mods simples venaient ensuite : chercher un nom y dépendait de la nature du mod, pas de l'alphabet. Packs et mods simples partagent désormais un seul ordre alphabétique ; les composants d'un pack restent dans sa ligne dépliable.

## [1.20.0] - 2026-08-26

### Added
- **An archive that is not a mod is no longer just refused.** Dropping a translation or a bag pack used to end on "manifest.json missing" and nothing else. The app now works out which installed mod the files are for and offers to add them — and when the archive's folder name matches no installed mod, it asks you which one rather than guessing. On a set of nine real archives, seven were placed on their own and two were handed back as a choice with the right mod first. Whatever is overwritten is backed up first, and a translation dropped this way gets the same **Remove** button on the mod's page as one found on Nexus.
- **A mod's page can find, install, follow and remove its French translation.** A translation is not a mod — it is files dropped *inside* the mod it translates — so it lives where it makes sense: on that mod's page. Nexus is searched by the mod's own name, narrowed by the `French` tag its authors use (77 of 80 translations carry it; the title is only a fallback). Installing puts every file it overwrites safely aside first, so removing gives back the `fr.json` the mod's own author shipped instead of leaving it with no French at all. A newer version is spotted by Nexus dates, not version numbers — translators routinely reuse the translated mod's number.
- **A mod known to be broken now says so — and says it before you turn it on.** Every update check already received smapi.io's verdict on each mod, and threw it away. It is now kept: the mod's page carries a banner naming the status, the Stardew Valley version that broke it, and buttons to whatever the entry points at — a replacement mod, an unofficial fix, a GitHub release. The same warning stands in the way of *turning a mod on*, of installing one, and of enabling it as a dependency; pausing one is never questioned, since that is the thing to do. **The SMAPI health card states both numbers**, because one without the other misleads: on a real library, 7 mods are reported broken — and **552 of 840 are unknown to smapi.io**, which is not the same as being sound.
- **The "Issues" tab now holds every kind of trouble, not just missing dependencies.** It listed one thing: an enabled mod whose required dependency was missing or paused. The badge beside a mod's name already covered more than that — logged errors, a manifest with no identifier — so a mod could carry a badge and still be absent from the tab meant to gather them. They now follow the same rule, and two more signals join it: **a mod smapi.io reports as broken**, and **a mod installed more than once**. Being paused no longer hides a mod from the tab; it grades it. A broken mod that is on, or two copies of the same mod both on, is an error — the rest is a warning, still listed, because a folder to delete is a folder to delete.
- **Mods installed twice are now named as such.** Same `UniqueID`, two folders: SMAPI loads one and ignores the other, and which one is not predictable. On a real library this found **7 mods installed twice across 14 folders — three of them with both copies on**, one mod present both loose and inside its download folder. Nothing had ever said so.

- **A mod's page can look for what plugs into it.** Bag definitions, compatibility patches, content packs built on top of it: Nexus has no notion of "add-on", so the search asks the only question it can answer — which mods name this one in their title — and says so plainly rather than pretending to certainty. Translations are set aside by the tag Nexus puts on them, which is the only thing that separates them: searching "Sword and Sorcery" returns 26 results of which the first eight are Japanese, Chinese, Hungarian and Brazilian translations. The list is capped and **the total is stated**: "Wildflour's Atelier Goods" yields 3 candidates out of 12, while "Content Patcher" holds 428, and a handful shown without that number would look like the whole answer.

- **A downloaded config file is now installed where it belongs.** A whole genre of Nexus downloads is a single file replacing one a mod already ships — an alternative `bagconfig.json` for ItemBags, say. Both recognisers turned it away: one sorts by folder structure and it has none, the other by JSON key signature and a config file has none it knows. The app now matches the file **name** against what installed mods carry at their root. On a real library **76 of 91 distinct root JSON names belong to exactly one mod**, which is what makes the answer certain — while `config.json` belongs to 544 and `content.json` to 522, so those ask which mod rather than guess, and a bare `manifest.json` is never treated as a replacement. The file it overwrites is backed up, and it can be removed from the mod's page afterwards.
- **What is already installed is shown as such, and stops being offered again.** Both the French-translation and the add-on sections now open with what the mod already carries, each row offering removal — and, when a newer version has been published, an update. Anything in place leaves the list of suggestions, so the two lists no longer overlap. An add-on installed as a mod of its own is named as such and left alone: it updates through the ordinary path.
- **Updates are followed for things installed by hand, which is all of them on a free account.** Direct download needs Nexus Premium, so every translation and add-on arrives through the install sheet — with no Nexus page attached, and therefore no way to spot a newer version. The app now recognises the page on its own: the downloaded file name carries the Nexus id (14 of 15 reference archives do) and the title confirms it. Two independent signals agreeing, or nothing is attached — a row with no update tracking beats a row tracking the wrong mod. A menu remains for the archive renamed by hand.

### Changed
- **Search results can be closed.** Once a search had run, its list stayed on the mod's page with no way to dismiss it. A close control now sits beside the search button. It clears only what is on screen: the "a newer version exists" mark on the installed row survives, and so do the add-ons the mod actually carries — those come from disk, not from the search.
- **The search buttons look like buttons, and say why they are greyed out.** They were plain clickable text with long labels, disabled and silent when no Nexus key was saved. They are now bordered and short — "French translation", "Add-ons" — and the reason is written out, not just offered as a tooltip, since a disabled control is not guaranteed to show one.
- **The app no longer offers a download your account cannot make.** Nexus reserves direct API downloads for Premium accounts; on a free one every such button ended in the same error, discovered only after clicking. The account's status is now read once and kept for a week, and the three places that offered a direct download — mod updates, profile diagnostics, translations — disable it and say why. A **Nexus** button sits next to it, opening the mod's Files tab where the free Mod Manager download lives. Nothing is hidden while the status is unknown: a button that might fail beats a missing button for someone entitled to it.

### Fixed
- **Searching Nexus for a mod whose name starts with `[CP]` no longer comes back empty.** That bracketed prefix names the *framework* that loads the content pack — Content Patcher, Farm Type Manager, Alternative Textures — a folder convention, not part of the mod's title on Nexus. The search matches a substring of the title, so the prefix made it fail outright, silently: the page simply said no French translation exists. Measured on six names from a real library: 0 results with the prefix, 1 to 12 without. **148 manifests out of 995 carry one.**
- **An archive of several bags now installs all of them.** A file recognised as content for another mod — an ItemBags bag, say — was installed one at a time: the first of the archive, silently, with the rest left behind. Two of the reference archives hold ten and five bags. Every recognised file now goes in, and the confirmation names the count and the folder that will receive them.

## [1.19.1] - 2026-08-25

### Added
- **The mod list flags what is going wrong.** An orange badge next to a mod's name gathers three signals: errors and warnings SMAPI logged for it, a required dependency that is missing or paused, and a manifest with no identifier — which SMAPI will not load at all. Hover for the detail. The counts cover **the installed version only**, like the mod's own page: on a real library one mod had 76 errors on record but a single one on the version actually installed, and three others only had history against a version replaced since. A pack shows its components' trouble on its header, so nothing hides behind a collapsed row.

### Changed
- **The mod list lines up.** Category, author and version, then dates, weight, languages and French coverage: each value sits in a column of its own, at the same place on every row — comparing two weights or two dates across 863 mods no longer means hunting for them. A field with nothing to show keeps its slot, so what follows never shifts up. A long author name is trimmed in the middle, keeping both the original author and whoever maintains it now, with the full name on hover; so is a long version number. The bullets that used to separate these fields are gone — columns need no separators.

## [1.19.0] - 2026-08-25

### Added
- **Mods can be starred, and a profile can import what you starred.** A star on every row of the mod list, a chip in the toolbar to scope to them, and an "Import favourites" entry in a profile's ⋯ menu. The import says what it did: how many entered the profile, and by name the ones that could not — a mod uninstalled since, or one whose manifest declares no identifier, which a profile cannot hold. On the active profile it asks first, since importing there enables the mods on disk right away. A pack is starred as a whole and brings in every component it holds.
- **The mod list carries the weight of every mod, and can be sorted by it.** Finding what takes up the room used to mean opening mods one at a time. The figure sits in each row's metadata strip and turns orange past 100 MB — on a real library that marks 22 folders out of 863, holding 87% of the 16.8 GB. A new "Weight" sort brings them to the top, and the toolbar totals whatever the filters currently keep: scope to paused mods and it reads 12.7 GB, which is the answer to "how much can I get back".
- **The sidebar now says what your mods weigh, and what is left on the disk.** A bar splits the total between active and paused mods, and on a real library it lands where it hurts: 16.8 GB of mods, of which **12.7 GB paused** — 746 folders out of 863, three quarters of the weight returning nothing. The bar counts mods only; free space stays a line of text below, turning orange when less room is left than the mods already take. A mod's own weight also shows on its detail page; a pack states the weight of its whole folder rather than repeating it on each component. The measurement runs in the background after every scan of the mods folder, and says so while it works.
- **The Nexus quota left is now visible in Settings.** Nexus announces on every single response how many calls you have left today and this hour — the app simply threw those numbers away. They now show under the Nexus section, with the reset time, and are read on failures too: a refused call is exactly when the remaining count reads zero. No extra request is made to obtain them. Since the app only talks to the Nexus API on demand, a fresh install says so plainly rather than showing a blank or a false zero.

### Changed
- **The "All" view no longer groups mods by enabled/disabled.** It split the page into two sections before anything else, which overrode the sort you picked: sorting by weight surfaced the heaviest *enabled* mod, never the heaviest mod, even though three quarters of the weight sits in paused ones. The list now follows its sort order straight through. A mod's state still reads at a glance from the green or grey accent bar and the dot beside its name.

### Fixed
- **Creating a profile without a name silently did nothing.** Both "Create empty profile" and "Take the mods currently enabled" closed the dialog without creating anything, indistinguishable from Cancel. The name field now arrives filled in, and the two buttons are disabled if you clear it.
- **Deleting the active profile left the mods with no owner.** No profile was active any more, while the mods the deleted profile had enabled stayed on disk, and nothing said so. The delete dialog now also offers "Delete and activate <profile>", which picks up the default profile — next to plain deletion, since re-activating on its own would move hundreds of folders unasked.
- **A saved DeepL key no longer leaves its field open for editing.** Like the Nexus key, it is replaced by a mask once saved, so an existing key cannot be overwritten by accident.

## [1.18.0] - 2026-08-24

### Added
- **A translation can be recovered key by key, not just as a whole file.** When a mod update resets its French file and you retranslate part of it, replacing the file would cost you what you just wrote. The keys the installed file no longer has are put back one by one, leaving everything else untouched — and the screen shows the full comparison with the backup: keys only in the backup, keys added since, and the ones whose text changed, side by side. Translations that merely differ from their backup are listed too, for comparison only: nothing to replace there, the installed file is the newer one.
- **A backup can now give back a single file, without restoring the whole mod.** Updating a mod overwrites its entire folder, taking with it what the author does not ship — the French translation you installed by hand, your settings. The backups page lists what a backup can give back: files that are gone from the mod, or whose backup holds settings the installed file no longer has. A file you simply changed is never listed — that is not a loss. Preview before writing, one file at a time, and what is already in place is backed up first. On a real library: ten French translations that only exist in a backup.
- **A profile now says what will stop it from working.** An orange badge on the profile row opens a diagnostic in two parts. The mods it asks for and no longer has: named where anything still knows them, with a restore from backup when one exists and a Nexus download when the identifier is known. And the required dependencies the profile leaves out — a mod you added without its framework: the profile would pause SpaceCore and the mod that needs it would not run. One click adds the dependency back. It matters most for frameworks — a missing SpaceCore or Json Assets breaks every mod that depends on it, and the game used to just start without them.
- **Profiles now remember the name and Nexus id of each mod they hold.** Until now a profile stored bare identifiers, so a mod uninstalled later could not even be named. Profiles saved before this version keep working; they fill in as you change them.
- **A profile can be duplicated.** From its ⋯ menu: the copy carries the same mods under its own name, and is not activated — duplicating is how you start from a working set and change a few things.
- **The backups page can be browsed at last.** It listed every backup flat — 1 494 of them on a real library. Now one collapsible row per mod, its versions inside, plus search across name, folder, author and version, and four sort orders.

### Changed
- **A new profile now starts empty.** Creating one silently captured whatever was enabled at that moment — while the dialog claimed the opposite. It now asks: an empty profile, to fill mod by mod, or a copy of the mods enabled right now.
- **Restoring a backup now tells you what it did.** Instead of "restored successfully": the mod and version written, how many files, the folder they went to, whether the mod is enabled or paused, and which replaced version was kept as a backup — with a button to open the folder in the Finder.

### Fixed
- **Switching profiles no longer freezes the app, and shows what it is doing.** The mod folders were moved on the interface's own thread with nothing on screen: on a large library the window sat locked, with no sign of progress and no way to tell whether anything was happening. The moves now run in the background, behind a progress overlay that counts the folders as they go.
- **A profile no longer absorbs an activation that failed.** When a mod folder could not be moved — held open, permissions — or when the profile named a mod that is no longer installed, the app wrote the resulting state back into the profile: the mod left enabled by the failure became a mod the profile *asked for*, and the missing one was dropped for good. The profile now keeps what you asked for, and clicking the active profile again resumes the move instead of recording where it stopped.
- **Rolling back to an older version is no longer reported as up to date.** The app kept claiming the version it had before the restore — the update check refuses to follow a version *down*, reading it as an unfinished update — so the newer release you deliberately stepped away from stopped being offered. A restore now anchors the version it actually wrote.
- **Restoring a backup no longer leaves two copies of the mod.** Restoring over a mod you have enabled dropped the backup into a paused folder beside the live one — the same mod twice, the restored version invisible to the game. It now replaces the mod where it sits, and lands paused only when the mod is gone.
- **Backups stop piling up.** Copies byte-identical to another backup of the same folder are dropped — 172 MB on a real library — and the retention sweep now runs after an install, not only when you happen to open the backups page.

## [1.17.0] - 2026-08-21

### Added
- **You can now translate a mod with the chat you already use — no local server, no API key, no quota.** Export the keys with no French yet into one self-contained file, hand it to the chat, reimport what comes back. Existing French is never overwritten; a moved source, or a marker the chat lost or doubled, sets that one key aside by name — the rest still imports.
- **When the local AI fails — or isn't there at all — DeepL can take over.** Off by default, inert without a key, with a link to where DeepL shows it (the desktop app isn't one). Markers are shielded, your quota is read from your account, and the report says what came from where.
- **Select an English word or phrase and have just that translated.** Right-click the source, or use the button under it: the proposal comes back as a chip you click to insert where you want it. The whole sentence travels as context, untranslated.

## [1.16.0] - 2026-08-20

### Added
- **The app can now suggest a French translation, from a model running on your own machine.** One key at a time, or a batch you can stop. Suggestions arrive marked *Needs review*, with a filter to find them, and the game's markers are verified before anything is written. Nothing leaves your Mac.
- **The app warns when your model reasons before answering.** It spends its whole answer budget deliberating, so every key comes back truncated and refused — on one Mac, over 300 seconds for a single word. Settings asks the server what the model does, and says so before you start a batch.
- **The app now tells you which model to install.** A fresh Ollama has no model, and the right name is not guessable. Settings reads this Mac's memory, names one that answers rather than deliberates, and gives the command to run — or points at a suitable model you already have.
- **Suggestions speak the game's own French.** A glossary built from your installed game — 1 126 names, from items and tools to characters, locations and seasons — is imposed on the model, so a suggestion reads *Minerai d’iridium*, not an invented synonym. The terms show as chips in the editor.

### Fixed
- **A marker mismatch you accepted no longer comes back to block you.** Saying yes to a deliberate omission is recorded on the key, but it was dropped the moment the key was re-anchored — the next translation pass refused the save again, on a divergence you had already approved.
- **A translation key written twice now reads the value the game uses.** The game keeps the **last** value of a duplicated key, the app kept the first — so the Translation tab could show text the game never displays, and saving a mod wrote back the value the game ignores. The parser now keeps the last value, at the first occurrence's position: the game's own rule, measured on its bundled Newtonsoft.Json. On a real library, 58 translation files carry a duplicated key and 39 of them show two values that disagree.

## [1.15.0] - 2026-08-18

### Added
- **You can now translate a mod into French from the app.** The Translation tab was a report; it is now an editor. Click any line to open it side by side — English on the left, read-only; French on the right, yours to write — then step to the next key, or back to the previous one, without returning to the list. A mod with no French file yet gets one on the first save.
- **The game's markers are protected as you translate.** A translation mixes the sentence with things the game reads: a Content Patcher token, a dialogue break, the command that changes a portrait's expression. Losing one breaks the mod, silently. They show as clickable chips you insert rather than retype, and a save that drops one is refused, naming what is missing — with a way through when the omission is deliberate, since a gender-neutral French sentence has no use for a gender switch.
- **The Translation tab now opens on mods that have no French at all.** It was shown only where the work was already done: 115 translatable folders in a real library had no way in.

### Fixed
- **Clicking a line in the Translation tab opens it.** Selectable text covered nearly the whole row and swallowed the click, so only the status icon and the margins responded — the editor looked inert on every line you would naturally aim at.
- **A mod's existing French no longer vanishes when one of its folders ships no English file.** The whole component was dropped, and since a sibling folder still listed keys, nothing said so — 724 already-translated lines were simply absent from the tab.
- **Game markers are highlighted correctly in the Translation tab.** Three forms were being cut in half, so part of a command showed as ordinary text a translator could edit: `$10` read as `$1`, leaving the `0` behind; `%kid1` and `%kid2` both read as `%kid`, making the first and second child indistinguishable; and `#$action AddQuest` shrank to `$a`, leaving "ction AddQuest" looking translatable. Found by measuring the reader against 2365 real translation files.

### Removed
- **Internal: the update check's dedupe window is gone.** It had held no value and answered no question since the check moved to smapi.io — nothing stamped the timestamp, nothing read it. Behaviour is unchanged; the orphaned `nexusLastCheckAt` preference is simply no longer used.

## [1.14.1] - 2026-08-14

### Fixed
- **The update list no longer changes count between a check and a restart.** Mods belonging to one pack were grouped into a single row when the app started, but not after clicking Check for updates — so the same library read differently depending on how you got there. The list shown is now always the grouping of the list stored, whichever path you take. A stored row could also end up carrying a pack's name in place of its own.
- **Removing your Nexus API key no longer erases the updates found.** They were cleared along with the cached account data, from a time when they came from Nexus itself. They come from smapi.io, which has no account — there was nothing to clear, and getting them back meant running the whole check again.

## [1.14.0] - 2026-08-14

### Added
- **"I already have it" on an update you've already installed.** Some authors ship a new version without bumping the `Version` in their manifest, so the check sees a gap that isn't there and reports it again at every pass, forever. The row now carries a button that records the version you actually have and drops the row. On a pack it covers the component the row stands for, not every mod in the pack.

### Fixed
- **A `nxm://` link no longer leaves the app stuck.** Clicking "Mod Manager Download" on Nexus while StarHubFR was closed started the download during the launch screen, so the install window opened on a main window that wasn't on screen yet: it couldn't be closed, and the app itself couldn't be reached. The link is now handled once the window is up. A window that appears during launch can also no longer be mistaken for the main one and revealed in its place.
- **An update now carries the mod's own name.** The row was labelled from SMAPI's compatibility list, which only covers mods listed there: on a real library 15 of 23 updates fell back to the raw identifier — "xzqute.ChoreTrail" instead of "ChoreTrail". Each row now shows the name the mod declares, the same one the mods list shows, so a mod no longer changes name from one screen to the next.
- **The download button is back on updates that had lost it.** A row only offered the in-app download when smapi.io returned the mod's Nexus id, and it only knows that for mods on its compatibility list: on a real library 15 of 23 updates came back without one, though every one of them declared a Nexus link in its own manifest. That link is now read when smapi.io has nothing. A mod tracked only on GitHub or CurseForge still shows no download button — there is no Nexus page to fetch.
- **The update check no longer comes back empty.** The request never said which client was asking, and smapi.io answers such a client with metadata only — it computes no update suggestions at all, leaving the caller to compare versions itself. So the check ran its seven batches, got an answer for all 909 mods, and reported not one update. The same request with that one field declared finds 42.
- **A stray character in the game version can no longer empty the whole check.** The version is read from the SMAPI log with a pattern that accepts a trailing dot, and smapi.io answers an unparsable version with an empty list — no error, no message, every mod in the batch simply gone. Only a version the server can read is sent now, with a known-good fallback otherwise.
- **Installing one mod no longer clears another mod's update.** The just-installed mod's row was dropped by Nexus id, and a Nexus id names a page, not a mod: 47 of them in a real library are claimed by several mods, and one — 8828 — by three unrelated mods whose author reused the same update key. Installing any of the three made the other two read as up to date until the next check. Only what was actually written to disk is cleared now.
- **Checking for updates no longer needs a Nexus API key.** The check runs through smapi.io, which asks for neither key nor quota, but the button stayed greyed out without one — and the "add a key" prompt sat where the list of updates should have been, so a user without a Nexus account saw no update at all. The key is now only what it still is: what the in-app download needs.
- **Mod updates are found again.** The app was recording whatever Nexus had published as the version you had installed, so it compared that version against itself, concluded you were current, and dropped the row — every update erased itself on the next check. A mod the check couldn't reach keeps its row instead of passing for up to date, and the Logs tab reports how many mods could not be checked at all — 109 of them on a 966-mod library, where nothing distinguished them from a mod verified and current.
- **A mod no longer shows a version it doesn't have.** 52 folders of a 966-mod library displayed the version published on Nexus instead of the one their own `manifest.json` declares — the same wrong reading that made updates vanish. Each mod now shows its own version.
- **A mod installed from Nexus is now linked to its Nexus page.** The app knew the mod's id at download time and discarded it, so a mod whose manifest omits `UpdateKeys` was never checked for updates again, with nothing said. New installs only — mods already installed still need the id entered by hand.
- **Deleting, duplicating, backing up or restoring a save no longer freezes the window.** Each copies or removes a whole save folder — tens of megabytes over hundreds of files — on the main thread. They now run in the background, buttons disabled meanwhile so a second click can't start a second copy.
- **Installing a pack no longer fires a burst of Nexus requests.** Once installed, the app looks up each mod's Nexus page, and the loop sent every request at once — a 20-mod pack opened 20 connections in one go, the fastest way to get rate-limited. They now go six at a time, the same bound the update check uses.

## [1.13.1] - 2026-08-11

### Added
- **A French translation the English has moved past is now flagged.** The mod's page names the date English was last edited and the gap to the French translation, and a "To review" filter gathers them. Its Translation tab marks outdated keys too, once opened, old English struck through.

### Fixed
- **Installing a `.7z` or `.rar` works again.** The zip-slip guard added in 1.13.0 read the archive's own absolute path from the listing header and took it for an entry escaping the folder, so every such archive was refused as "failed to extract". Only zips were unaffected — anyone on 1.13.0 could not install a 7z or RAR mod at all.
- **A mod's translation file saved as UTF-32 is now readable.** It came back with a null character between every letter, because its byte-order mark starts with UTF-16's. Measured against .NET's own reader, which the game uses — as was a second, smaller alignment: a file name holding a stray newline now folds to its language code the way the game folds it.
- **A translation key holding a quote is no longer orphaned.** The Translation tab read `a\"b` where the parser gives `a"b`, so the key matched nothing: no section, no rank, no place in the outline.
- **Editing a save field that was empty now works.** Filling in a blank favourite thing changed nothing on disk — and still reported success.
- **The config editor speaks French.** Nine of its messages were written in English whatever the interface language, and a failed `.bak` restore left no trace at all: the file picker just opened, unexplained. The backup counter also read "12 gérer les sauvegardes"; it now reads "12 sauvegarde(s)".
- **A SMAPI install that half-succeeds now says so.** The version marker can fail to write while SMAPI itself installs fine — the app would then believe SMAPI was missing at the next launch, with nothing in the Logs tab about it.
- **Mod install errors now speak the app's language.** The ten failures an install can report — extraction refused, backup failed, mod not found — only ever came out in English, whatever the interface was set to.
- **A downloaded archive is no longer lost when a second Nexus link arrives.** A second `nxm://` link while the install sheet was open replaced the waiting archive: the first was orphaned in the temp folder, and the cleanup then deleted the wrong one. The second download is now refused until the first is installed.
- **A translation the game will never load no longer counts as one.** The game opens bare language codes only, so a `pt-BR.json` is dead weight — 26 of them in a real library. They were credited to their base language; the mod's page now names each and the name it should carry.

## [1.13.0] - 2026-08-06

### Added
- **The translation tab now has an outline.** Sections an author wrote in their file are headed, collapsible, and carry what's left to do in them — so a section that's done stops competing for attention. A sections list jumps straight to one: Ridgeside Village has 1881 of them.
- **See the French of a mod key by key.** A new Translation tab on a mod's page lists every key with its English and French side by side, and what state it's in — translated, to translate, empty, same as English, orphan. Each filter carries its count, so "Empty 3" catches the eye before you click. Components of a multi-part mod stay separate, each with its own English source.
- **What must not be translated is now visible.** A translation value mixes the sentence with marks the game reads: a Content Patcher token, a dialogue separator, the command that changes a portrait's expression. Translate or move one and the mod breaks. They now show in monospace and colour, in both columns. Across 450 French files, 54% of values contain at least one.
- **A French translation lost to a mod update is now reported.** Mod updates replace the whole folder, and authors don't always ship back the community translations sent to them — the `fr.json` just vanishes. Where a StarHubFR backup still holds one, the mod's page says so with its date. In a real library that's 43 of the 86 translatable mods without French: half of them.
- **A mod's page now says what's missing from its French, not just how much.** A key that's *absent* falls back to English and nothing breaks; a key that's *empty* shows nothing at all, silently — a mod at 98% whose last 2% are empty is more broken than one at 60%. The two are listed separately, empty first. 24 mods in a real library carry empty keys and nothing flagged them. A progress bar and the key counts sit above.
- **The translation filter can now show the mods you've started but not finished.** 392 mods fully translated against 31 partly done: those 31 are the work left, and they were unfindable among the rest.
- **Every mod now shows how much of it is actually translated into French.** The list carried "FR available" as soon as an `fr.json` existed — a half-truth on a mod translated at 8%. A pill now gives the rate: green when it's complete, amber when it isn't. It only reads 100% when every key is done, so a mod one key short reads 99%. The figure is measured in the background after a scan, so it appears shortly after the list.
- **A download that belongs inside another mod is now installed there.** Some Nexus files are content for a framework, not mods of their own — an ItemBags bag, say — and carry no `manifest.json`. The app recognises them and offers to put the file where it belongs, showing the exact path first. It works while the host mod is paused, and says so. An existing file is backed up first; a backup that fails cancels the install rather than overwriting anyway.
- **Mod translation files are read the way their authors write them.** Comments, trailing commas, unquoted keys, raw line breaks, CRLF endings — a strict JSON reader refuses 912 of the 2357 files in a real modlist. Checked against the game's own JSON library, file by file: what it loads, we now read.

### Fixed
- **A failed quarantine action no longer looks like a success.** Emptying the trash could fail, but the error was shown with a green checkmark; a failure now shows in red with an error icon.
- **A mod's update link is now clickable, and its dead info button is gone.** The "visit website" URL rendered as raw Markdown text instead of a link; the info button next to it did nothing, so it was removed.
- **The cancel button on the restore confirmation now says Cancel, not OK.**
- **The Thai translation hub now matches a mod the same way when checking and when installing.** The two steps stripped the `[CP]` prefix differently, so a content pack whose name had no space after `[CP]` could be detected but installed under the wrong zip name.
- **A logged mod name now resolves to the right mod, not just the first whose name contains it.** An exact match is tried first, and among partial matches the most specific (shortest) name wins — so "Farm" no longer resolves to "FarmExpansion".
- **Installing a Thai translation no longer uses a blind `unzip`.** It now extracts through the same archive handler as mod installs, so a translation shipped as `.7z` or `.rar` installs instead of silently failing.
- **Cloning a save no longer reports success when rewriting its internal XML fails.** The clone got a new folder name but its inner name fields were left stale, so Stardew saw a save that didn't match — yet it was shown as a success. A failed rewrite now aborts and removes the partial clone.
- **A mod's version is now read through its JSON parser, not a raw text match.** A `"Version"` left in a comment — common in Stardew's JSONC manifests — was matched before the real one, so the wrong version could be read or compared.
- **A failed Nexus download is no longer saved as the mod file.** A 403 (expired link) or 429 (rate limit) returns an HTML page, which was kept as the archive; the HTTP status is now checked before saving.
- **Duplicate detection no longer truncates a mod's path when the mods folder appears more than once in it.** It reuses the canonical relative-path helper instead of a string replace that cut at every occurrence.
- **A leftover set-aside folder is now removed even when it carries read-only permissions.** The old version moved aside during a restore couldn't always be deleted, leaving a `.stale_*` folder the mod scanner mistook for a paused mod.
- **The zip-bomb guard now covers 7z and RAR archives, not just zip.** It relied on `unzip -l`, which only lists zips, so a crafted 7z or RAR — which compresses far harder than zip — slipped past the pre-extraction size check. The 7z tool, which also reads RAR, now lists those formats first so the same 2 GB cap applies.
- **Finding a broken mod by bisection no longer blames the wrong step.** Each step's log evidence was read from a value that had already advanced to the next trial by the time the log was parsed, so the "appears only with" clue was computed on shifted data. The mods enabled for a step are now frozen at the moment it is answered.
- **An archive whose name lies about its format no longer fails as corrupt.** A `.zip` that is really a `.7z` was read by its extension, sent to the wrong extractor, and rejected as "corrupted". Format now comes from the file's signature, as the Nexus download path already did, and it installs in its true format.
- **Toggling a mod on then straight off no longer leaves it on.** A rapid double-click scheduled the on and the off one after the other, and both fired — so the first click won, the second was lost, and the mod ended up in the state you'd already moved away from. The second click now cancels the first before it runs.
- **The profile list no longer loads on the wrong thread at startup.** The launch sequence read the saved mod profiles on a background queue and assigned them straight to a published property — a pattern SwiftUI flags as unsafe, which could leave the profile list empty or inconsistent until the next redraw. The load now runs on the main queue, with the rest of the launch steps.
- **Updating a mod no longer discards its translations.** The "install with backup" path snapshotted a mod's `config.json` and language files before replacing the folder, then restored them — but it looked for `fr.json` and the rest at the mod's root, where they never live, instead of under `i18n/`. They were never snapshotted, never restored: a community translation the author didn't ship back vanished on every update. The manual config backup had the mirror flaw, restoring language files to the root where SMAPI never reads them. Both now key by relative path and recreate `i18n/`, through one shared search so they can't diverge again. The 16 `fr.json` that survive only in a backup are how long this went unnoticed.
- **A mod description's links no longer break when its text uses Windows line endings.** The Nexus web editor writes `\r\n`, which Swift counts as a single line-break character — so a check for `\n` missed it. A multi-line link label was then emitted as broken Markdown, and its closing `](https://…)` showed up raw. Headings and coloured spans had the same blind spot; all now detect a line break by what it is, not by the character it isn't.
- **Branching a save whose name has a dot no longer produces an empty branch.** Stardew ties a save folder to an internal file of the same name. Branching from a backup recovered that name by splitting on `.` and taking the first piece — fine for `Alice`, wrong for `Farm.1`, which became `Farm`. The internal file was then never renamed to match the new folder, so the game ignored the branch silently. The backup already carried the original name; the branch now reads it from there.
- **Three more kinds of code are now flagged in translations.** The gender selector `${him^her^them}$` — 1520 of them in a real library — had its `^` read as a line break and its words as translatable text, so translating "him" would have broken the selection. Mail commands like `%item object 349 10 %%` only had their first word marked, leaving the item IDs exposed.
- **Translation files that aren't UTF-8 are read again.** Four files in a real library were refused outright: one in UTF-16, three in a legacy 8-bit encoding. The game reads all four — the first perfectly, the other three with their accents replaced — and the app now does the same, telling the two cases apart instead of rejecting both.
- **The "to translate" filter no longer buries what you're looking for.** It returned 397 mods, 310 of which ship no translation files at all — a mod with no text to translate isn't missing a French translation, it's beside the point. The filter now asks for mods that can actually be translated: 87 instead of 397. Renamed too: "No FR" described an absence, "To translate" describes what you'll find.
- **The French filter no longer misses most of your translated mods.** Language detection only looked at `<mod>/i18n`, and only at file names. But a content pack keeps its `i18n` one level down, and a mod can put a whole folder per language. On a 821-mod library that came to **90 mods read wrongly, 81 of them with their French invisible** — so the filter, the mod page and the language list were all wrong about them. Regional variants (`pt-BR`) now count towards their base language, and Vietnamese was missing from the list of languages entirely.
- **An archive that isn't a mod no longer tells you to check the file for damage.** Refusing it is right; sending you to re-download an intact file was not. The app now says the archive is fine and what the file appears to be. Same for a dropped file whose format isn't supported.
- **A save whose farm, player or spouse name contains `&` or `<` no longer turns unreadable.** These characters are illegal in raw XML, and the save editor wrote them in as-is; at the next scan the save failed to parse and dropped out of the list. Names are now escaped on write and unescaped on read, matching how Stardew itself stores them.
- **Installing a mod where one already exists no longer deletes the old folder if the copy then fails.** The destination was removed before the copy began, so a full disk or a permission error mid-copy left nothing to fall back to. The existing folder is now set aside first and restored if the copy fails.
- **Restoring your mods after an interrupted bisection no longer disables them all.** The restore path filtered the folders to re-enable through a list that is empty in recovery mode, so it ended up enabling none — turning "Restore" into "disable everything". The recovery path now applies the saved set directly.
- **A crafted archive can no longer write files outside its install folder during extraction.** The extractor ran the archive tool without first checking its entry list, so an entry like `../../etc/x` would land above the install folder (zip-slip). Entry paths are now validated before extraction.
- **The config editor no longer offers Save on an empty box.** An empty `config.json` is invalid, and the Save button stayed active when the text was cleared, so a misclick wrote an empty file that stops the mod loading.
- **String values in a mod's `config.json` array are now editable.** Only numbers and toggles were modelled; a name or a path sat as raw text the editor silently dropped, so changing it did nothing.
- **A backup's note no longer drifts onto a different backup when a newer one is added.** The list was keyed by row index, but it is ordered newest-first, so each new backup shifted every index down by one and inherited the note being typed on the row that took its place.
- **Deleting a config backup now tells you if it failed, instead of silently reloading the list.** A read-only backup couldn't be removed, but the error was swallowed and the row stayed, looking like the click did nothing.
- **A mod's picture no longer shows the previous mod's image when its own fails to load.** The old image was left in place if the new URL errored, so a missing banner showed whatever you had open before.

### Changed
- **Internal —** Every shipped build now carries its own build number. `release.py` increments `CFBundleVersion` before building instead of it being kept by hand, which is the number macOS and any future update check compare. The version you see is unchanged.
- **Internal —** Development tooling: a domain-knowledge document for contributors, and a ratchet that fails the build on any *new* breach of the project's Swift conventions while leaving the existing ones alone.
- **Internal —** A full audit of the Swift codebase (~72 findings across 8 areas) is now written down in `docs/audit-swift-2026-08-05.md`, each one verified by reading the code. The previous audit's detail lived only in a session and was lost between them. The nine high-severity findings it raised have been fixed.

## [1.12.1] - 2026-08-01

### Fixed
- **System files no longer show up as paused mods.** The scan treats any dot-prefixed folder as a paused mod, but its idea of "system litter" was narrower than the app's three other copies of that same rule — it didn't know `.Spotlight-V100`, `.Trashes` or a folder's custom `Icon` file. A `.Spotlight-V100` therefore sat in the list as a disabled mod named "Spotlight-V100".
- **Updates SMAPI reports are detected again.** The "You can update N mods" block SMAPI writes at startup was read until the first line not carrying an `ALERT SMAPI` tag — but the real format puts a blank line between entries, right after the header. The block was therefore closed before a single entry had been read, so no such update ever showed up: not in the sidebar count, not on the Updates screen, not in the footer, and with nothing said about it.

## [1.12.0] - 2026-08-01

### Added
- **Pause or delete a mod from its own page.** Both actions were only in the list, so deciding a mod's fate meant going back to it — right after reading the very description, dependencies and error history that informed the decision. Same confirmations as the list, and a pack's components don't carry them: the pack header does, as before.

### Fixed
- **The mod list keeps its sort, filters and page when you open a mod and come back.** Sorting by install date, scoping to one category, paging to the mod you wanted, opening it — and landing back on page 1 of an unsorted, unfiltered list. Opening a mod replaces the list rather than covering it, so it was rebuilt from scratch on the way back; leaving for another tab did the same. The search box keeps its text too.

## [1.11.1] - 2026-08-01

### Added
- **The mod the search found is no longer just a name.** Its page in the app and its Nexus page open in one click, and "keep this mod paused" closes the search without switching it back on — until now the only button on that screen turned the culprit back on, and accepting the verdict meant clicking nothing. The mods the log blames open the same way.

### Fixed
- **Jumping to a mod now works for packs.** Opening a mod from a log line, from the health card or from the search looked it up by display name among individual mods only, so a multi-component pack matched nothing and the jump did nothing at all.
- **The end of a search no longer claims your mods are back on before they are.** The closing screen is reached before the restore finishes, so a restore that partly failed left the claim on screen while the failure alert contradicted it. The screens now state what actually happened, and say what to try — closing a Finder window on the Mods folder is the usual culprit.


## [1.11.0] - 2026-08-01

### Added
- **Find the mod that breaks your game.** The app pauses half your mods, starts the game, and asks one question — "is the problem still there?" — narrowing down over roughly seven steps for a hundred mods. It ends on a confirmation run, because halving produces a lead, not a proof.
- Each step reports how many mods are already in the clear. When no single mod can be blamed, the ones still involved are named rather than withheld.
- The mods in the clear, and those still in the trial, can be expanded and copied out of the app; the lists scroll and flow into columns.
- **The report says what each error was, and what makes it appear.** Naming a mod and a count answers neither "what went wrong" nor "why does it sometimes stop". Each blamed mod now shows the error itself, and — by comparing the steps where it complained against those where it ran quietly — the mods that have to be on for that error to show up at all.
- **The log is watched while you play, and cross-checked against the search.** StarHubFR's own log view now stays current instead of refreshing only when you answer. Mods the log blames are named at the end, with how often each appeared while the problem was present — an intermittent error shows up in some steps, not all.
- When the log blames a different mod than the search concluded, the card says so: two mods that don't get along make either one "the" culprit, and the search can only name one of them.
- Nothing is deleted: your starting state is written to disk before any folder moves, and "put everything back" is one click away at every step. A search interrupted by quitting the app is offered back on the home screen.

### Fixed
- **Errors SMAPI logs on a mod's behalf are now attributed to that mod.** SMAPI writes some failures itself, with the mod's name only as a prefix in the message — `[SMAPI] [ERROR] Gunther's Guide: …`. Those went to nobody: not to the mod's own error history, not to the guided search. Warnings count now too, not just errors.
- **Mods whose manifest keeps SMAPI's own template comments now install.** The template ships with `//` comments and a trailing comma, which many authors leave in place. Only the scan accepted them, so a valid mod was refused with "manifest.json missing" while showing up fine if copied in by hand. All four places that read a manifest now share one reader. Reproduced on *Susan of Emerald Farm* (Nexus 45990).
- An archive with no recognisable mod structure now lists what it does contain, instead of only saying what it lacks.
- **The search no longer accuses the wrong mod.** Pausing a framework left the content packs that need it running without it, changing the game for reasons unrelated to the mod being hunted. Packs are now paused alongside their framework.
- The next step waits for you to quit the game, instead of launching a second copy over the running one.
- **Skipped-mod lines fold into one row.** SMAPI names the mod without quotes, so nothing matched — a search that pauses fifty folders filled the log with fifty near-identical lines.
- The diagnostic card no longer pushes the log list and its own collapse chevron off-screen.

## [1.10.3] - 2026-07-31

### Added
- **`.7z` archives install**, alongside `.zip` and `.rar`, on all four routes: drag-and-drop, the install button, a Nexus update, and an `nxm://` click. Extraction uses whichever of `7zz`, `7z`, `7za`, `7zr` or `unar` is present.
- A 7-Zip status row on the home screen, beside the one for The Unarchiver, so a missing tool is visible before an install fails.
- The launch screen shows the app version, beside its name.

### Fixed
- **An unsupported archive is no longer called corrupted.** The message now names the formats that are accepted.
- **A mod downloaded from Nexus keeps its real format.** The temporary file was named from the download URL, which for free downloads carries no usable extension — a `.7z` was saved as `.zip` and handed to `unzip`. The format is now read from the file's own first bytes.
- Extraction tools are found wherever they are installed: MacPorts, Nix, `~/bin` and the user's `PATH` were all missed by the previous four-directory search.
- A mod folder no longer keeps its archive extension when the archive has no enclosing directory.

## [1.10.2] - 2026-07-31

### Added
- **Mod descriptions render their structure, not just their text.** Headings, lists, code blocks, quotes and centring are now drawn in the app's own typography; author colours are honoured after automatic contrast correction to WCAG AA, and `[u]` is a real underline. Verified across 51 cached descriptions.

### Fixed
- **Descriptions no longer show their own markup.** Rendering was a chain of text substitutions, which cannot see structure. Twelve distinct defects, all reproduced on real Nexus pages:
  - Nested spoilers printed a leftover `[/spoiler]` and hid 5 of 22 images.
  - `[size]` became bold whatever its value, so pages where the author sized their paragraphs came out entirely bold, headings indistinguishable.
  - `[CP]` was erased — it is not markup but the literal name of SVE's folders, so install instructions were displayed wrong.
  - Images inside a heading, a list or a link were printed as markup; stray `**` and bare `](https://…)` appeared throughout.
  - Nested colours were mispaired, emphasis ate the space beside it, and a multi-line link label produced a broken link.
- **Updating a mod whose folders are read-only no longer fails.** Some archives ship directories as `r-xr-xr-x`, and removing a directory's contents needs write access on it — the app could not undo a tree it had just written. Permissions are normalised at extraction, and a blocked update repairs them and retries.

## [1.10.1] - 2026-07-30

### Fixed
- **Archives packaged on Windows are no longer rejected.** They use backslashes as path separators; `unzip` converts them and extracts everything, but exits with a warning status the app treated as failure. Since most of what Nexus serves is packaged on Windows, this affected a large share of installs. Success is now confirmed on what actually landed on disk.
- **RAR mods can be updated, not just installed.** Every Nexus download was written to a file named `.zip` regardless of its format, so a RAR update was handed to `unzip`.

### Changed
- The install flow no longer claims to accept only zip files: eight of its nine strings said "zip" while RAR has been accepted since 1.7.1.
- The missing-RAR-tool error is localized, and recommends `unar` — the same tool the home screen names.

## [1.10.0] - 2026-07-30

### Added
- **Repetitive log lines are folded into families** — a real SMAPI log is ~90 % TRACE, dominated by a few shapes with a varying name (`Content Patcher loaded asset 'X'` ×646, `Loaded 'X'` ×396). Runs of five or more consecutive same-shape lines now collapse into one expandable row showing the first message and "N similar lines", taking a 4000-line log down to a few hundred readable rows. Nothing is discarded: the detail is one click away, and "copy all" and the entry count still cover every real line.
- **Optional per-mod grouping in the Logs tab** — a toolbar toggle switches the log from one chronological stream to collapsible per-mod sections, each with its line count and a red or orange dot so a mod with errors can be spotted while collapsed. Sections are ordered by what needs attention (errors, then warnings, then the noisiest), and SMAPI's own output gets its own section that always sorts last. Chronological remains the default.
- **Per-version error tracking for each mod** — StarHubFR now records the errors and warnings a mod logs, per mod version, and the mod detail page shows them under **"Error tracking"**: counts, when they were last seen, a few sample messages, and a marker on the version you currently have installed. This answers the question a new version raises — does it behave worse than the one before? Stored as its own file so the install registry stays untouched, and forgotten when a mod is deleted.
- **Jump between a diagnostic and what it refers to** — every mod named in the health card carries two buttons: one opens it in the Mods list (scoped to it), the other filters the log down to its lines. Risk-category headers also get a button showing SMAPI's own block for that category — the complete list of affected mods as written in the log, beyond the few the card displays.
- **Plain-language SMAPI diagnostics** — the health card now explains what the log means instead of quoting it. It leads with **"What you can do"**: actionable advice in the user's language (install a missing dependency, remove a duplicate install, update a mod that doesn't support your game version, back up saves before playing with a save-serializer mod, narrow down a crash by halving the list of code-patching mods). Below it, each risk category — mods changing game code, mods changing your saves, broken mods, console-access mods — is listed with a one-line, jargon-free explanation of what it means for the player, plus the mods logging the most errors. Risk categories are parsed from SMAPI's own warning-group sections (skipping the separator line, unlike the reference implementation) and are treated as informational, so a large modlist doesn't read as permanently "unhealthy".
- **"Errors you can ignore" in the SMAPI diagnostics** — known-harmless log lines are recognized and explained rather than alarming the player: platform sign-in (GOG Galaxy), an optional integration with another mod that couldn't be wired up (typically a config menu, usually a version gap), an optional companion mod that isn't installed, and mods failing to read their own data. Each entry names the mod, shows how many times it recurred, quotes the original message as evidence, and offers a button that scopes the Logs view to that mod's lines. Matching works on families of phrasings rather than exact wordings, and a mod that declares its own warning ignorable is taken at its word. Crucially these no longer feed the per-mod error tally, which was blaming working mods for optional integrations they can live without; genuine errors keep their full weight.
- **SMAPI health card in the Logs tab** — a new collapsible card above the log list (visible on the All and SMAPI tabs) summarizes SMAPI log health at a glance: SMAPI + Stardew Valley versions, loaded mod and content-pack counts, skipped mods (with reasons), failed mods (with reasons, missing dependencies surfaced plainly), and known external conflicts (e.g. RivaTuner Statistics Server). It auto-collapses to a green "All healthy" summary when there are no problems and expands to list issues when some are found. An orange badge flags a stale log when `SMAPI-latest.txt` predates the current StarHubFR session (i.e. no game launch logged since the app opened), shown with a relative timestamp, and an "Open SMAPI log in Finder" button reveals the file. Backed by a new pure, unit-tested `SmapiDiagnostics` parser (Core target) mirroring `SMAPILogDoctor` output; mod update alerts stay on the separate Updates tab.
- **Tooltips on icon-only buttons** — the icon-only buttons across the app now show a localized tooltip on hover explaining what they do: Mods list pagination (previous/next page), window back/forward navigation, Saves view-mode (list/grid) + reload + expand/collapse + close editor + clear inventory slot, install-preview mod details, save-timeline edit-note + delete-backup, and the Logs clear-search button. (11 new tooltip strings, en/fr; `InfoPopoverButton` was deliberately skipped since it already surfaces help via a popover.)
- **Logs tab: clearer app activity + destructive-action guard** — StarHubFR now logs previously-silent user actions in the user's language: app startup ("StarHubFR started", previously the stale "StarHubTH started"), profile creation (name + mod count) and deletion, and Nexus download success/failure (only the start was logged before). "Clear logs" in the Logs tab now asks for confirmation before wiping, and clarifies that only StarHubFR entries are removed (SMAPI entries are kept).

### Changed
- **The launch splash is its own window** — it used to be drawn inside the main window, so the 900×600 frame and its title bar were on screen before anything had loaded, and the native menus had to be torn down and restored just to stop Cmd+W acting on a half-built UI. The splash is now a separate centred panel and the main window doesn't appear at all until the app is ready, then fades in. Its backdrop is tinted from the cover artwork rather than flat black, which read as a hole punched behind the image.
- **"Logs" is now "Diagnostics & Performance"** — the sidebar entry name reflects what the tab has become: a health card that explains your SMAPI log, not just a stream of lines.
- **The diagnostics card is readable at a glance** — it had grown into eight sections stacked with identical spacing, everything between 9 and 12pt, with no way to gauge the situation without expanding and counting entries by hand. The header now carries the verdict: status, versions, and a strip of counts per severity (won't load / missing / to watch / harmless). Each section became its own tinted card with a severity rail and an icon chip, colour-coded by how much it matters — a skipped mod no longer looks like a console-access note. Per-mod actions are grouped into one control with proper hit targets, raw log excerpts sit in their own inset block, and suggestions are numbered in priority order. The expanded card takes two thirds of the view and no longer blends into the log list behind it.
- **Logs tab: faster rendering + leaner filter bar** — the source and level filters are merged into one row (was three stacked bars), reclaiming vertical space for the list. Filtering is now single-pass (one pass per render instead of ~9 recomputed filter passes), and the list moved from `List` to a lazy stack — opening the "All" tab no longer spins the wait cursor for several seconds on large SMAPI logs (the previous `List` built/measured all ~2000 rows instead of virtualizing).
- **Logs tab surfaces severity at a glance** — StarHubFR's own log entries are now colored by level (badge + message), so an app error/warning is no longer indistinguishable from an info entry; SMAPI TRACE entries are dimmed to stay readable. The level filter pills now carry per-level count badges (scoped to the selected source), the app source tab is labeled "StarHubFR" (was the stale "StarHubTH"), and "Reload SMAPI log" now replaces the previous snapshot instead of relying on a manual clear.

### Fixed
- **Startup warnings and errors were missing from the Logs tab** — they were counted and explained in the diagnostics card, and plainly present in `SMAPI-latest.txt`, but absent from the list. The card parses the whole file while the list capped at 2000 entries by keeping the *last* 2000 — and SMAPI writes its entire diagnostic at startup, at the top of the file. On a 4038-line log that discarded the first 2038 lines, holding 174 WARN/ERROR/INFO entries. Trimming now sheds TRACE noise instead of the head of the log, so every warning and error survives (measured on the same log: 3 kept before, 11 after — all of them).
- **Clicking a mod name in the log showed the full mod list** — the click switched to the Mods tab but the list arrived unfiltered, because the request was handled by a view that doesn't exist until that tab is open. It now travels through the ViewModel, so the list scopes itself to the mod on arrival, clearing any filter that would exclude it.
- **"Reload SMAPI log" wiped the StarHubFR log** — reloading appended up to 2000 SMAPI entries then trimmed the combined list from the front, which evicted the StarHubFR (app) entries whenever the SMAPI log was large. The cap is now budgeted per source, so app entries are never evicted.
- **Copied log lines lost their origin and mod** — "Copy line" / "Copy all" now include the source (StarHubFR/SMAPI) and the mod name: `[ts] [Source] [LEVEL] Mod: message` (mod prefix omitted when absent).
- **TRACE level label leaked "SMAPI"** — the internal level case (rawValue "SMAPI") was renamed `.trace` (`"TRACE"`), so copied TRACE lines read `[SMAPI] [TRACE]` instead of the confusing `[SMAPI] [SMAPI]`; the TRACE level pill is also now hidden on the StarHubFR source (app entries are never TRACE).
- **Duplicate SMAPI log entries piled up on every game launch** — `startSmapiLogWatcher()` (called after each launch path) routed to `loadSmapiLog()` → `parseAndAppendSmapiLog()`, which appended the full `SMAPI-latest.txt` without clearing or dedup, so N launches left N stacked copies in the Logs tab. Fix: `parseAndAppendSmapiLog` now replaces the existing `.smapi` entries (reload semantics) before appending. Also removed the dead `logOutput` buffer (written app-only, never read) and simplified `appendLogEntry`/`log()`.
- **Launch splash progress bar looked frozen / teleported** — `launchProgress` is published as a few discrete weights (0.05 → 0.15 → 0.25 → …) with real wall-clock gaps between them, so the bar snapped between weights then sat still during the registry decode and the folder-repair sweep (which runs before per-mod names stream), giving the impression of a frozen bar that jumped straight to ~15 %. It also briefly regressed at the end of the scan: clearing `scanProgress` before advancing `launchProgress` to the scan-end weight snapped the bar back to the scan-start value. Fixes: (1) the progress bar now *creeps* toward its target on a timer — always moving, even mid-gap, never teleporting; (2) `scanMods` publishes an early `(0/N)` frame ("Preparing mods…") before the repair sweep so the count + caption show during that phase instead of nothing; (3) `launchProgress` is advanced to the scan-end weight before `scanProgress` is cleared, so the bar no longer dips at the end of the scan.
- **Multi-component mod packs installed as separate mods instead of one pack (e.g. Lilybrook)** — `ModZipInstaller.detectZipStructure` classified any zip with more than one manifest folder as `.multiMod`, and `buildInfo` then used only the last path component as each component's install destination (`destFolderName = lastPathComponent`), discarding the shared parent folder. A pack like Lilybrook (`[CC]`, `[CP]`, `[FTM]` under one `Lilybrook/` folder) was therefore extracted as separate top-level folders under `Mods/`, and since the scanner only groups mods nested under a single top-level folder, it appeared as individual mods. Fix: in the `.multiMod` branch, when every component shares one top-level parent, preserve it (`Mods/<Parent>/<leaf>`) via a new `commonParent(of:)` helper so the scanner groups the pack into a single entry; flat collections (no shared parent) keep the existing one-folder-per-component behavior. Also fixes a related defect: a bundled dependency shipping its own nested manifest (e.g. `MyMod/lib/SomeDep/manifest.json`) was yanked to a separate top-level mod folder — a manifest folder nested under another manifest folder is now ignored during structure detection.

## [1.9.1] - 2026-07-28

### Changed
- **Default Nexus auto-check setting set to true** — `autoCheckNexusUpdates` now defaults to `true` (using `UDKey.autoCheckNexusUpdates` in `SettingsView.swift` and `StarHubTHViewModel.swift`), enabling automatic Nexus update checks at startup when an API key is saved.
- **Dot-prefix mod toggle (Mods/.X = disabled)** — toggling a mod no longer moves its folder between `Mods/` and `Mods_disabled/`. Instead, a disabled mod is renamed in place inside `Mods/` with a leading dot (e.g. `Mods/CJBCheats` ↔ `Mods/.CJBCheats`), which SMAPI ignores natively. The toggle is now an atomic same-parent rename (O(1)) instead of a cross-folder move, eliminating the brief UI freeze on large mods. `ModItem.folderName` stays logical (never dotted) so the install registry, profiles, activation timestamps and backups are unchanged.
- **One-way migration on first launch** — on the first launch of this version, any mods in the legacy `Mods_disabled/` folder are moved into `Mods/` as `.X` and `Mods_disabled/` is removed. The install registry, activation timestamps and profiles need **no** migration (they key on the logical folder name, which is unchanged). This is a one-way door: downgrading after this migration loses visibility of disabled mods. A permanent warning surfaces in the log if `Mods_disabled/` is ever recreated (by another tool or a cross-version skip).
- **"Clean disabled mods" now removes `Mods/.*`** — the setting no longer deletes a `Mods_disabled/` folder; it enumerates the top level of `Mods/` and removes every dot-prefixed disabled entry. The no-op and error messages were updated accordingly.
- **Duplicate UniqueID detection scans Mods/ only** — the repairer now detects duplicates between an enabled (`Mods/X`) and a disabled (`Mods/.X`) mod within the same `Mods/` folder, instead of across two folders.
- **Manifest decode cache in the scanner** — `scanMods()` now caches each manifest's decoded JSON keyed by file mtime, so a rescan following a single-mod toggle (which re-stat()s every mod but only one manifest changed) does ~N `stat()` calls and zero JSON decodes instead of N decodes.
- **Instant mod toggle (no rescan)** — toggling a mod previously triggered a full `scanMods()` that re-walks the entire `Mods/` tree (enumerating every file of every mod: ~5 s for ~900 mods) just to reflect one folder's renamed state. The toggle still renames `Mods/X ↔ Mods/.X`, but now flips `isEnabled` in memory and rebuilds the lightweight dependency index instead of rescanning — O(toggled) instead of O(total files). The recursive folder-repair pass is also skipped after a toggle (a rename can't create junk, orphans or X/.X duplicates); it still runs on launch, refresh, install, delete and profile-apply. The index rebuild was extracted into `rebuildDependencyIndexes()` so the full scan and the toggle share it.
- **Faster launch + live scan progress** — the launch scan took ~17 s for large mod collections (~900 mods): the folder-repair pass re-decoded every manifest a second time (via `collectUniqueIds`) on top of the scanner's own decode, and the overlay's progress bar froze at 25 % for the whole "Scanning mods" phase. Duplicate detection now runs O(N) in memory from the already-scanned mods (new `ModFolderRepairer.detectDuplicates(from:)`); `scanMods` calls the repair with `detectDuplicates: false` and computes duplicates after the scan. `_Trash_*` folders are excluded from the top-level scan (quarantined mods no longer appear or pollute duplicate detection) and the unused per-file `isDirectory` prefetch is dropped. While scanning, `scanMods` streams the current mod name + `done/total` (throttled ~12/s) via `scanProgress`, so the overlay refines the bar within the scan slice and shows `NomDuMod (X/N)` instead of freezing.

### Fixed
- **Stale Nexus overview header version reported in updates (e.g. latest version 1 vs 2 on Files tab)** — `fetchModInfo` previously relied solely on the `version` field from `mods/{id}.json`, which can be left outdated by mod authors when uploading new versions (e.g. Mod #49782 showing header version "1" while the Files tab features version "2.0.0"). Fix: `NexusUpdateChecker` now queries `files.json` for the primary Main file (`category_id == 1`), resolving the true latest version of the downloadable file.
- **Mod packs failed to activate / toggle (e.g. Stardew Valley Expanded)** — in `scanEntryForMods`, checking `pathComponents.count > 1` on subfolder relative paths (which are evaluated relative to the top-level folder entry itself, yielding a component count of 1 for 1-level-deep sub-mods) caused multi-mod pack folders to split into individual standalone items instead of grouping under the top-level folder. Toggling any of these sub-mods failed because `performToggle` searched for `Mods/<SubMod>` instead of the actual on-disk folder `Mods/<PackFolder>/<SubMod>`. Fix: pass `topLevelLogicalFolder` to `scanEntryForMods` so all manifests found inside a top-level folder correctly group into a single `isGroup` pack with `folderName` set to the top-level folder.
- **Nexus auto-check was skipped silently at startup** — when `autoCheckNexusUpdates` was disabled or no Nexus API key was set, `checkNexusUpdates` returned silently without feedback. An explicit log message is now recorded explaining why auto-check was skipped (`"Auto-check for Nexus updates skipped (disabled in Settings)"` or `"Auto-check for Nexus updates skipped (no Nexus API key set)"`).
- **Removed invalid server entry in `.mcp.json`** — cleaned up the project `.mcp.json` config file by removing an invalid `github` HTTP server block.
- **Disabled mods couldn't be re-enabled, opened in Finder, or config-edited** — for a top-level disabled mod whose on-disk folder is `.X`, `scanMods()` derived `folderName` from the physical path's last path component, yielding `.X` *with* the dot. Since `ModItem.physicalFolderName = "." + folderName`, every on-disk path then resolved to the non-existent `Mods/..X`: the toggle's `fileExists` guard skipped the rename (so the switch snapped back), "Open in Finder" opened nothing, and the config editor couldn't find `config.json`. Only simple (non-pack) disabled mods were affected — pack children derive `folderName` from a `relativePath` that is already computed against the physical root and never carries the dot. Fix: strip the leading dot when deriving the logical folder name in `parseModFolder`, mirroring the `logicalFolder` stripping `ModFolderRepairer` already did.
- **`build_app.py` failed to compile on macOS 26 / Tahoe** — `swiftc` was invoked directly with no explicit deployment target, so it derived `arm64-apple-macosx26.0` from the SDK and failed with `unable to load standard library for target 'arm64-apple-macosx26.0'`; and even with a pinned target the direct invocation lacked the toolchain env (SDKROOT) that `xcrun` provides. Fix: pin `-target <arch>-apple-macosx14.0` (matching `Package.swift` / `Info.plist`, with host-arch detection so Intel isn't broken) and run swiftc through `xcrun`.

### Added
- **Download spinner on Mod Updates rows** — when a Nexus mod download is in flight (both the Premium in-app download and the free `nxm://` "Mod Manager Download" path), the row's action buttons are replaced by an inline spinner tagged to the specific mod being fetched (`downloadingNexusModId`), instead of just disabling every Premium button. Other rows keep their buttons disabled until the download completes.
- **Mod-list row metadata strip** — each mod row now surfaces a compact metadata line under the category/author/version: shipped i18n language codes (with a green "FR available" badge when `i18n/fr.json` is present), the Nexus last-updated date (relative format), and the local install date (folder modification time). The strip is omitted entirely when none of the values are known.
- **French-translation filter** — a new three-state chip ("Trad. FR" / "FR available" / "No FR") in the Mods toolbar scopes the list to mods that ship (or don't ship) an `i18n/fr.json`. Works with the same AND semantics as the existing config-only and category filters, and resolves packs via their children.

## [1.9.0] - 2026-07-27

### Added
- **Smaller, centered launch splash with hidden menus** — the launch overlay is no longer stretched to fill the entire window. It now renders as a contained card centered on an opaque dark scrim: the cover artwork is capped at 440pt wide (preserving its native 16:9 ratio), with the app name and progress bar stacked below it. Native macOS menus (File / Edit / View / Window / Help) and their keyboard shortcuts are hidden for the duration of the splash via `NSApp.mainMenu = nil`, then restored verbatim once `isLaunching` flips to false — so no Cmd+W / Cmd+R etc. can act on the half-loaded UI. The hide also runs in `onAppear` (not only `onChange`) so the menus are gone from the very first frame.
- **Determinate launch overlay with cover artwork** — the indeterminate spinner shown during cold launch is replaced by a full-window overlay using the project's `nexus_cover_final.png` as background, with the app name at the top and a linear progress bar + localized step label at the bottom. The bar advances through every startup phase so the user sees concrete progress instead of a generic "Loading…":
  1. *Initializing…* (0–5%)
  2. *Loading mod registry…* (5–15%) — warms the in-memory JSON cache
  3. *Scanning mods…* (15–70%) — walks `Mods/` and `Mods_disabled/`, parses every manifest, syncs the registry
  4. *Loading saves…* (70–80%)
  5. *Loading profiles…* (80–90%) — also fetches the Steam user identity and seeds Nexus caches + user overrides
  6. *Ready* (100%)
  The cover image is bundled as a resource by `build_app.py` (no dependency on the source tree at runtime).

### Changed
- **Faster time-to-first-paint** — `StarHubTHViewModel.init()` previously blocked the main thread on ~6 UserDefaults JSON decodes (Nexus updates / categories / extras caches, user overrides) plus a pack-consolidation pass, all before the app window could even appear. All that work now runs on the background launch task (`seedNexusAndUserData`), so the window renders the launch overlay immediately. The Nexus caches, user category overrides, activation timestamps, and profile list are seeded asynchronously and published on the main thread once ready.
- **In-memory cache for the install registry** — `loadInstalledModRegistry` no longer re-decodes the ~100KB JSON blob from UserDefaults on every call. It now memoizes the registry in a thread-safe (NSLock-guarded) instance property, refreshed on every save. Since `effectiveVersion` calls `installedModNexusVersion` once per mod during each scan, this previously triggered 100+ full JSON decodes per scan (~10MB of decode churn). After the fix, the decode runs once per session.
- **Install registry save skips no-op writes** — `syncInstalledModRegistry` now tracks a `didChange` flag and skips the JSON encode + double UserDefaults write when nothing actually changed (the common case of a plain refresh with no install, no delete, no version bump). `saveInstalledModRegistry` also encodes the blob exactly once instead of twice (the primary and backup share the same `Data`).
- **Mod Updates sidebar entry always visible** — the "Mod Updates" item in the sidebar was previously hidden when there were zero pending updates, leaving no way to reach the tab to manually trigger a Nexus check. It is now always visible; the numeric badge is hidden when the count is 0.
- **Sidebar search bar removed** — the search field at the top of the sidebar duplicated nothing useful (the Mods list has its own search) and consumed vertical space. It has been removed along with its `searchText` state and `matchesSearch` helper.
- **Centralized Nexus request builder** — all Nexus API calls now go through a single `NexusRequestBuilder.makeRequest(...)` helper (`StarHubTH/Models/NexusRequestBuilder.swift`), which reads the app version live from the bundle's `CFBundleShortVersionString`. Previously `Application-Version` was hardcoded inconsistently (`"1.0.9"` in `NexusUpdateChecker`, `"1.1.0"` in `NexusDownloader`), making Nexus see two different clients for the same app and producing wrong usage statistics.
- **Centralized UserDefaults keys** — shared keys (`gameDir`, `currentLanguage`, `modProfiles`, `activeProfileId`, `launchProfile`, `closeAfterLaunch`, `chainToggleDependencies`, `installedModRegistry`, `installedModRegistryBackup`) now live in a single public `UDKey` enum (`StarHubTH/UDKey.swift`), replacing 16 raw-string literals across 5 files. Typos are now compile-time errors instead of silent cross-key writes.
- **Shared Nexus UpdateKeys parser** — the `nexus:<id>[@variant]` parsing convention (used to resolve a mod's Nexus id) is centralized in `ModManifest.parseNexusId(fromUpdateKeys:)` (public static). Previously duplicated inline in `StarHubTHViewModel.parseModFolder` and `ModManifest.init`.
- **`LANG=C` enforced on child Processes** — `Process()` invocations that parse text output (notably `/usr/bin/unzip -l` in `ModZipInstaller.uncompressedSize`) now set `LANG=C` / `LC_ALL=C` via a shared `cLocaleEnvironment`. Without this, a non-English user locale would translate the summary line ("3 files" → "3 fichiers") and silently disable the zip-bomb size guard when parsing failed.
- **`[weak self]` on background closures** — four `DispatchQueue.global().async` closures in `StarHubTHViewModel` (`refresh`, `performInitialLoad`, `loadSmapiLog`, `reloadSaves`) now capture `self` weakly, matching the convention already applied to the other 11 sites. Prevents future retain cycles if the VM ever stops being an app-lifetime singleton.
- **No `.allowFragments` when a dict is expected** — manifest.json parsers (`ModZipInstaller.scanFolder`, `ModInstallBackupManager.extractModMetadata`, `ModFolderRepairer.collectUniqueIds`) no longer pass `.allowFragments`, which was redundant (the subsequent `as? [String: Any]` would have failed on a non-object fragment anyway) and masked genuinely corrupt files. `.json5Allowed` is preserved where relevant; `.fragmentsAllowed` is kept on Nexus API responses because mod descriptions embed raw control chars.

### Fixed
- **Nexus UpdateKeys with leading whitespace silently dropped** — `parseNexusId` now trims the key *before* the `hasPrefix("nexus:")` check, so values like `"  Nexus:240"` (previously rejected) resolve correctly. Latent bug in both pre-refactor call sites, surfaced by the new `ParseNexusIdTests` suite.
- **Force-unwrapped `as!` in `CodeEditorView`** — the `scrollView.documentView as! NSTextView` casts in `makeNSView` and `updateNSView` are replaced with defensive `guard let ... as?` so a future AppKit change degrades gracefully instead of crashing.

### Fixed
- **Mods re-flagged as updatable after a non-Nexus install** — when a mod was installed/updated by drag-and-drop, manual folder copy, or any path other than the in-app Nexus download, the install registry never recorded the Nexus version (only the in-app flow called `reconcileManifestVersion`). Mods whose author forgot to bump the manifest Version were therefore permanently re-flagged as updatable, because the update checker kept comparing the stale manifest version against the live Nexus version. The registry is now populated for ALL install paths: `syncInstalledModRegistry` reads the Nexus version from the cached `nexusModExtras` map (keyed by Nexus mod id) on every scan, regardless of how the mod landed on disk.
- **`nexusVersion` lost on update** — when `syncInstalledModRegistry` detected a version change (re-install/update), it rebuilt the `InstalledModRecord` without carrying over the previously reconciled `nexusVersion`, silently dropping it back to `nil` and re-introducing the false-positive flag on the next check. The record now preserves (or refreshes) the known Nexus version across updates.
- **`recordInstalledModNexusVersion` no-op when entry missing** — the function silently returned if the folder wasn't yet in the registry, which could happen when it was called right after an install but before the first scan completed. It now creates the entry instead of bailing.

### Added
- **`NexusRequestBuilder`** — single source of truth for Nexus API URL request construction (`apiBase`, `gameDomain`, `appName`, `appVersion` from bundle, `userAgent`).
- **`UDKey`** — centralized `UserDefaults` keys (public enum).
- **`ParseNexusIdTests`** — 6 new unit tests locking the contract of `ModManifest.parseNexusId(fromUpdateKeys:)` (plain key, case/whitespace tolerance, `@variant` suffix, multi-key selection, zero/negative rejection, nil/empty input).
- **Nexus auto-check toggle in Settings** — a new `Auto-check Nexus updates at startup` toggle lives under the Nexus Mods settings section. When enabled **and** a Nexus API key is stored, the app automatically triggers `checkNexusUpdates(force:)` right after the launch overlay dismisses. The toggle is persisted via `UDKey.autoCheckNexusUpdates` / `L10n.Settings.nexusAutoCheck` with matching `en.json` and `fr.json` strings.

### Changed
- **Splash image enlarged to 640×360** — the launch card's cover artwork now uses a larger contained frame while preserving its native 16:9 aspect ratio (`nexus_cover_final.png` is 1672×941). The progress bar width stays at 400pt, keeping the card visually balanced.
- **Navigation buttons hidden when unused** — the back/forward toolbar buttons are now hidden (`opacity = 0`, animated) when there is no navigation history or forward stack, instead of only being disabled. This removes dead UI chrome from the first frame and from any tab with no history.

## [1.8.0] - 2026-07-26

### Added
- **Automatic mod folder repair** — a new `ModFolderRepairer` runs before every scan, quarantining OS junk files (`.DS_Store`, `__MACOSX`, `._*`, `Thumbs.db`), empty folders, and orphan folders without any `manifest.json` into a timestamped `_Trash_<datetime>/` folder inside the game directory. Nothing is ever deleted; the user can inspect or restore quarantined items manually.
- **Duplicate UniqueID detection** — the repairer detects mods that exist in both `Mods/` and `Mods_disabled/` under the same UniqueID and reports them without auto-resolving (surfaced in a new Quarantine tab).
- **Quarantine tab** — a new sidebar section provides access to the last repair report, an "Open Quarantine Folder" button, and an "Empty to Mac Trash" action that moves all `_Trash_*` folders to the Mac Trash via `NSWorkspace.recycle` with a confirmation dialog.
- **SMAPI error logging** — SMAPI errors detected by `parseSMAPILog()` are now journaled to the app log (level `.warning`). The Journaux tab is now visible to all users and serves as the persistent consultable record of system alerts.
- **Content-diffing for SMAPI error journaling** — the VM tracks the last-logged error set, so only genuinely new alerts are appended to the log across re-parses (no duplicate re-logging when counts fluctuate).
- **Launch spinner overlay** — a full-window `ProgressView` overlay (with localized caption) is shown during the initial mod scan + profile load (`vm.isLaunching`), giving immediate feedback on cold launch instead of a blank window. The scan runs off-main-thread via `performInitialLoad()` and flips the flag once `mods` is published.
- **Per-row spinners for destructive operations** — mod deletion, backup restore/delete, and profile activation now show an inline `ProgressView` on the affected row instead of leaving the UI silent during the (potentially slow) folder operation:
  - **Mod deletion** (`ModListView`): the trash button is replaced by a spinner while `vm.pendingDeleteFolder` matches the row; other delete buttons are disabled concurrently.
  - **Backup restore/delete** (`ModInstallBackupsView`): the global `isBusy` bool is replaced by `busyBackupId: UUID?`, showing a spinner on the in-flight row and disabling the rest.
  - **Profile activation** (`ModProfilesView`): the Activate button collapses to a spinner while `vm.applyingProfileId` matches the row's profile.
- **Profile activation error reporting** — when a profile application has problems (move failures and/or missing mods), the alert now names the affected mods (capped to 8 with a "+N" suffix). Each move failure is logged individually with a localized structured message, and profile entries referencing uninstalled mods are detected and reported as "missing" — instead of being silently skipped.
- **Persistent install-date registry** — a new JSON registry (`installedModRegistry`) records the version and install timestamp of every mod on disk, replacing the unreliable on-disk folder mtime for same-version update detection. The registry is synchronized at the end of every scan (`syncInstalledModRegistry`), so mods added by any means — app installer, drag-and-drop, or manual copy into `Mods/` / `Mods_disabled/` — are automatically tracked. Entries for deleted folders are pruned. When a mod's version changes (update/overwrite), its record is stamped with the current time. The registry is backed by a redundant copy (`installedModRegistryBackup`): if the primary blob is corrupt or missing, it is transparently restored from the backup; if both are unavailable, the registry is fully rebuilt from disk on the next scan and the event is logged.

### Changed
- **Sticky mods header & pagination** (`ModListView`) — the toolbar (scope picker, filters, sort) and the pagination footer are now fixed above and below a scrollable list, mirroring `LogsView`'s layout. Previously the entire view (toolbar + list + pagination) scrolled together.
- **Sidebar reorganized** — the bulky 48px account badge is replaced by a compact `AccountHeaderCard` (macOS System Settings style) that consolidates the user identity, active profile, and key metadata (mods active/total + SMAPI status) into a single card. The floating `SystemStatusFooter` (redundant with the card) is removed. The Logs entry moves into the System section (was floating without a header), and the duplicate Quarantine entry is removed (the conditional badge at the top of the sidebar suffices).
- **Sidebar badge items separated** — "Mod Updates" (Nexus updates + out-of-date mods) and "System Alerts" (SMAPI errors) are now distinct sidebar items with their own accent colors (blue and orange) and dedicated views. The Quarantine item appears only when items have been moved.
- **UpdatesView simplified** — the SMAPI errors section has been moved to its own `SystemAlertsView` with a "View Logs" shortcut to the Journaux tab.
- **Overwrite install preserves nested pack-child location** — when overwriting a mod installed inside a pack group folder (e.g. `PackName/ChildMod`), the installer now preserves the full nested `folderName` instead of dropping the child to top-level.
- **`showDeveloperLogs` AppStorage removed from MainView** — the Logs tab is always visible; the dead `@AppStorage` property on `MainView` was unused and removed.
- **Sidebar labels clarified** — "Mods" → "Gestion des mods" and "Mod Backup Management" / "Gestion des sauvegardes de mods" → "Sauvegardes des mods" (EN: "Mod Management" / "Mod Backups"), for clearer navigation labels matching their content.

### Fixed
- **Same-version mods re-flagged as updatable after install** — `FileManager.copyItem` preserves the source folder's mtime (the modder's packaging date, not the install date), so the update checker's same-version detection (`nexusUpload > folderMtime`) always saw a stale date and re-listed the mod on every check. The install date is now sourced from the persistent `installedModRegistry` (stamped with `Date()` on every install/update), with the folder mtime used only as a fallback for pre-existing mods. The installer also touches the installed folder's mtime to `now` as an additional safety net.
- **Backup/restore now handles nested pack-child paths** — `ModInstallBackupManager.createBackup`, `restoreBackup`, and `registerSetAsideFolderAsBackup` correctly create intermediate parent directories for nested folder names like `PackName/ChildMod`.
- **Install tolerates corrupted missing existing mods** — `ModZipInstaller.install()` catches `.modNotFound` during backup as non-fatal when the existing folder is already gone from disk.
- **Temp file leaks in install** — config snapshot files now have a `defer` cleanup that runs regardless of whether the install completes or fails mid-way.
- **Temp extract dir leak on install failure** — `ModInstallView` now calls `cleanupTempDir` on the error path as well as the success path.
- **Background-thread mutation of `@Published` properties** — the `lastRepairReport` from `ModFolderRepairer` is captured on the background scan thread and published on the main queue alongside `self.mods`.
- **Manifest parsing parity for JSON5** — `ModFolderRepairer.collectUniqueIds` now matches the scanner's reading options (`.json5Allowed` on macOS 12+), so JSON5 manifests are not silently skipped by duplicate detection.
- **Dead localization keys** — `quarantine_empty` and `logs_system_alerts_section` (unused) were pruned to maintain the 590-key parity contract between `en.json` and `fr.json`.
- **Multi-mod pack false-positive updates** — `NexusUpdateChecker` de-duplication now keeps the candidate with the highest version per Nexus mod id, instead of the first alphabetically-encountered child. Multi-mod packs (e.g. Swim Mod) that share a Nexus id via `@variant` UpdateKeys no longer permanently flag a false-positive update because a lower-versioned child was selected.
- **Stale manifest versions no longer cause false updates** — `parseModFolder` now resolves an `effectiveVersion` from the registry's recorded Nexus version when it is newer than the manifest's `Version`. Authors who forget to bump the manifest no longer cause permanent re-flagging, and the manifest.json is never rewritten.
- **Registry stores Nexus version instead of patching manifest** — `reconcileManifestVersion` now records the Nexus version in the `installedModRegistry` rather than surgically editing the user's manifest.json. This removes fragility and unexpected disk writes while achieving the same anti-re-flagging behavior.
- **Registry uses install time instead of folder mtime** — `syncInstalledModRegistry` now stamps new entries with `Date()` rather than the folder's modification date, which `FileManager.copyItem` preserves from the modder's archive packaging and would otherwise trigger a spurious same-version update.
- **One-shot registry migration** — a `registryMigrationV2Done` flag wipes and rebuilds the install registry on first launch after this fix, so existing stale mtime-based entries are replaced with clean `Date()` timestamps and the false-positive cycle is broken exactly once.

## [1.7.1] - 2026-07-25

### Added
- **Config & translation preservation on update** — when updating an installed mod (overwrite + backup), the installer now preserves not only `config.json` and `fr.json` but every supported SMAPI language file (`default.json`, `en.json`, `de.json`, `es.json`, `fr.json`, `hu.json`, `id.json`, `it.json`, `ja.json`, `ko.json`, `pl.json`, `pt.json`, `ru.json`, `th.json`, `tr.json`, `uk.json`, `zh.json`) via the shared `ModConfigFiles.preservable` list. The full mod folder is still backed up before overwrite.
- **Dependency sorting & filter toggle in install preview** — dependencies are now sorted by priority (missing/disabled required → missing/disabled optional → satisfied), and a toggle switches between "problems only" (default) and "show all". A pack with many dependencies no longer buries the critical missing ones.
- **Nexus search menu on missing dependencies** — the install preview's missing-dependency rows now offer the same name/author search menu (by mod name via `?gsearch=`, by author via `/games/stardewvalley/mods?author=`) used elsewhere, replacing the old generic `?terms=` link.
- **Resizable install preview sheet** — the popup is now scrollable as a whole and capped to a reasonable height, so packs with many mods/dependencies/conflicts no longer push the action buttons off screen.
- **RAR archive support** — `.rar` mods are now accepted (drag-and-drop, file picker, and validation). Extraction uses the first available of `unrar`, `unar`, or `7z` (checked at runtime in Homebrew/standard PATH). If none is installed, a clear error message prompts `brew install unrar`.
- **Multi-mod pack with wrapper folder detection** — a zip like `Parchment/` containing `Parchment/` + `[CP] Parchment Example Pack/` (multiple mods under a shared wrapper folder) is now correctly classified as a multi-mod pack. Previously only one mod was scanned and the rest silently dropped.
- **Pack-group conflict detection** — updates of mods installed as part of a multi-mod pack group (whose headers have an empty `uniqueId`) are now correctly detected as conflicts, offering backup/overwrite.

### Changed
- **Nexus missing-dependency search** — clicking a missing dependency now opens a menu offering two distinct searches: by mod name (readable split-camelCase, e.g. `Content Patcher`) or by author (e.g. `Pathoschild`). The author search uses the dedicated Nexus filter (`/games/stardewvalley/mods?author=`) for precise results, and is applied consistently in both the mod list and the dependency tree in the detail pane.
- **Mod list search reverted to real-time** — the 200 ms debounce introduced in 1.7.0 caused perceived input lag; restored the instant real-time filtering of 1.6.0 (the precomputed dependency index keeps per-keystroke cost negligible).
- **Deprecated `onChange(of:perform:)` migrated** — all 8 occurrences across `ModListView`, `LogsView`, `MainView`, and `ModConfigEditorView` now use the macOS 14+ two-parameter `onChange(of:initial:_:)` API, removing all deprecation warnings.

## [1.7.0] - 2026-07-25

### Added
- **Design token system** — introduced `AppDesignCore` (SPM-testable pure tokens) and `AppDesignUI` (SwiftUI fonts/colors) to eliminate magic numbers across the UI. All spacing, radius, and opacity values now go through `AppDesign.Spacing/Radius/Opacity`.
- **Design system tests** — 10 tests in the new `StarHubTHCore` target verifying token values and migration correctness.
- **Accessibility infrastructure** — added `ContrastChecker` (WCAG 2.1 compliant luminance utility in SPM for testability) and 7 new `ContrastCheckerTests`.
- **System status footer** — new compact sidebar bar showing enabled mod count, pending updates, and SMAPI error count at a glance.
- **Empty-state drop zone** — when no mods are installed, the list shows a large visual drop zone rather than plain text.
- **Cached async image loader** — `CachedAsyncImage` replaces the system `AsyncImage` in the mod detail pane, caching fetched mod pictures in `NSCache` to avoid redundant downloads.

### Changed
- **Accessibility labels added** — 17 total `accessibilityLabel`/`Value`/`Hint` calls across `ModListRow`, icon-only buttons, sidebar nav, search bar, `SystemStatusFooter`, and `EmptyStateDropZone` so VoiceOver announces the full UI in French or English.
- **Nexus dependency search aligned** — missing-dependency buttons now use the same `…/search/?gsearch=` format as the dependency tree and present human-readable terms (`Content Patcher` instead of `Pathoschild.ContentPatcher`).
- **LazyVStack reverted in ModSectionGroup** — pagination already caps rows at 15, so `LazyVStack`'s benefit is marginal; switched back to deterministic `VStack`.
- **EmptyStateDropZone hover fill semantics** — `.overlay` replaced by `.background` since the hover tint is a fill behind the content, not on top.
- **Nexus tooltip fixed** — the `info.circle` button on each row now correctly opens the mod details sheet (was pointing to the wrong action).
- **Localized accessibility strings** — all VoiceOver strings now go through `L10n` (e.g. `main_system_status_a11y`), removing hardcoded English accessibility copy.

### Fixed
- **Toggle spinner while enabling/disabling mods** — replaced an `alert(isPresented:)` that showed on every toggle with an inline `ProgressView` tied to `pendingToggleFolder`.
- **Dead code warning for `InstallationError`** — the typed enum was never instantiated; confirmed removed from `Package.swift` and its phantom L10n keys were pruned.

## [1.6.0] - 2026-07-25

### Added
- **Home page banner**: the home page now leads with a full-width Nexus banner, with the **Steam avatar floating on the banner** (overlapping its bottom edge over a solid disc so it reads as one cohesive hero), followed by the username and version — replacing the standalone centered avatar.
- **README banner**: the README is now headed by the banner image, above the badges row.

### Changed
- **Richer mod / pack detail pane**: the detail pane now leads with a **fixed hero** — a full-width illustration banner plus a metadata band showing the mod/pack **name**, its **category tag** (Nexus category or the inferred type), version/author, Nexus & bug-report links, and metadata stacked on the right: **last Nexus update**, **install date**, and the mod's **languages** (detected from its `i18n/` folder, recursing subfolders, with `default.json` counted as English). The **Description / Changelog / Dependencies** tabs stay pinned under the hero while their content scrolls; a **pack now lists its contents** (each child mod + enabled state + version) inside the Description tab, alongside the category and Nexus-id editors.
- **Mod packs now show their latest Nexus version** in the mod list: a pack is a single Nexus mod installed as several sub-mods, whose own manifest versions can differ or lag, so the list previously showed a shared child version or "—". It now displays the pack's latest Nexus version (the Main file / changelog version) once an update check (or a per-mod fetch) has retrieved it.

## [1.5.0] - 2026-07-25

### Changed
- **French is now the default language**: the app launches in French regardless of the system locale (an existing saved language choice is still respected); English is used only when explicitly selected.
- **Language & theme switchers moved to the sidebar**: language (🇫🇷 / 🇬🇧) is now a flag toggle pinned bottom-right of the sidebar, and the app theme (System / Light / Dark) an icon toggle bottom-left — one-click access, both re-localize / re-theme the UI live. The corresponding pickers were removed from Settings (its remaining "Developer" section keeps the developer-logs toggle).

## [1.4.0] - 2026-07-25

### Added
- **Default mod profile on first run**: a fresh install now automatically gets a "Default" profile capturing the current mod setup, so there is always an active profile to work from. It is created once (never re-created if you delete your other profiles) and **cannot be deleted**.
- **Active-profile indicator on the Mods page**: the mod list's filter row now shows which profile is currently applied (a read-only accent chip), so you always know the context you're editing in.
- **Install Backups moved to its own sidebar section**: the automatic pre-install / pre-update / pre-restore backups now have a dedicated **Install Backups** sidebar entry (a redesigned `ModInstallBackupsView`) — card-style rows with a reason badge, a backup count, icon-only restore/delete buttons, and a clearer empty state — instead of being reachable only from a button inside the install sheet. The view also spells out the **backup retention policy** (kept up to 30 days, plus the most recent backup per calendar month for longer history, always keeping at least the 5 most recent).

### Changed
- **Mod Profiles page redesigned**: profile actions now live directly on each row instead of behind an info-button detail sheet. Each row shows its **mod count** and a clear **"Active" badge**; an **Activate** button switches to a profile, **Manage mods** applies it and jumps to the Mods page to edit it (replacing the redundant in-sheet mod checklist that duplicated the main mod manager), and a **⋯ menu** (also right-click) offers **Rename** and **Delete**.
- **Safer profile activation**: the profile row is no longer one big tap target that silently switched profiles (which moves mod folders on disk) — switching now requires an explicit button. Activation is **serialized** (the Activate/Manage buttons disable while another profile is still being applied) and **exclusive** (only one profile active at a time). Deleting a profile now asks for confirmation.
- **Mod install window polish**: the install sheet gained a close (✕) button, and its drop zone is now **clickable to browse** for a `.zip` (in addition to drag-and-drop); the redundant "Manage Backups" button was removed from its header.
- **Sidebar reorganized**: the **Thai Translation Hub is now hidden by default** (behind a toggle) to declutter the bilingual app, game-related items were reordered (Profiles before Saves), and several sidebar labels were clarified ("Saves" → "Game Saves", "Config Backups" → "Configuration Backups", "Manage Backups" → "Mod Backup Management").

### Fixed
- **Profile data loss**: applying a profile no longer sweeps mods that have no manifest `UniqueID` into `Mods_disabled`. Profiles key on `UniqueID`, so such mods could never be "covered" and were silently disabled on every profile switch — they are now left untouched.
- Removed a dead "Help" button on the profile detail (its click did nothing).

## [1.3.0] - 2026-07-24

### Changed
- **Mod list toolbar redesign**: the flat single-row toolbar is split into a **two-tier layout** for clearer visual hierarchy — the scope segmented picker (All / Enabled / Disabled / Issues) and primary actions (bulk toggle, install button) sit on the top row, while secondary filters (sort, config-only toggle, category picker) are grouped below with visual dividers so they read as a single "refine the list" unit.
- **Pagination redesign**: the clunky text-field "go to page" input is replaced by **numbered page buttons** with smart ellipsis logic (first, last, current, and neighbors shown; gaps collapsed with "…"). The current page is highlighted in accent color. Removed the now-dead `pageJumpDraft` state and `commitPageJump()` helper.
- **Mod list row UX overhaul** (`ModListView`): each mod row now carries a colored **status accent bar** on its left edge (green = enabled, muted = disabled) for instant at-a-glance scanning, and disabled mods are **visually dimmed** (content opacity reduced to ~72%, name in secondary color, inline status dot) so active mods naturally draw the eye first. The toggle's tint changed from blue to green to match the new accent, and **hover** now shows a tinted fill with a subtle accent focus ring instead of a flat gray wash.
- **Version badges**: mod versions are now displayed in a compact monospaced pill (`VersionBadge`) instead of bare text, making them stand out as distinct scannable units in the metadata row.
- **Dependency warnings restyled**: missing/disabled-dependency warnings now appear in a tinted red box with a border, and disabled dependencies are shown in **orange** (vs. red for missing) for clearer severity distinction.
- **Link cursor fix** (`ViewExtensions`): `.pointingHandCursor()` now uses `onContinuousHover` instead of `onHover`, so the pointing hand correctly persists over links inside `.textSelection(.enabled)` description text (the hosted NSTextView was re-asserting the I-beam cursor on every mouse move).

## [1.2.0] - 2026-07-24

### Added
- **Bulk enable/disable all mods**: a power-button menu in the mods toolbar lets you enable or disable every installed mod at once, with a confirmation dialog.
  - A **full-screen progress overlay** (determinate progress bar + done/total counter) blocks the list during the operation, keeping the UI responsive by running all file moves on a background queue.
  - **Lossless moves**: each move uses a stale-duplicate-aside safety pattern — if a move fails, the destination is restored, so no mod can ever end up lost from both `Mods/` and `Mods_disabled/`. Individual toggles are blocked during the operation to prevent concurrent folder races.
- **Delete mod / mod pack**: a trash button on every mod row (and a context-menu entry) permanently deletes a mod from disk after a per-row confirmation dialog. Packs show a dedicated message clarifying that all child mods are deleted together. Fails with a user-visible alert if the folder can't be removed.
- **Rich mod detail pane**: the small mod-info popover is replaced by an inline detail pane (in the detail column, reached from the mod's info button) with **Description / Changelog / Dependencies** tabs.
  - **Rich description rendering**: the full Nexus description is rendered as native text — BBCode/HTML converted to **bold**/italic/lists/links (with a pointing-hand cursor on links), inline images shown at their **native size** (never upscaled/blurred), collapsible **spoilers** (which now render their own images and formatting), and `[hr]`/`[line]` shown as real dividers. The parser strips *every* stray/unknown tag (not just a whitelist) so no raw BBCode leaks onto the screen, collapses large blank-line runs, and drops meaningless empty/punctuation-only emphasis.
  - **Complete changelog**: pulled from Nexus's dedicated all-versions changelog endpoint (not a single file's changelog), newest version first.
  - **Fast & offline-aware**: raw description/changelog are file-cached and shown instantly on reopen, then refreshed in the background; offline (or no API key) falls back to the local manifest description. Mod **packs** resolve to their first child with a Nexus id so the pane still shows content.
  - The **category override editor** and a **Nexus mod-id editor** (with on-save metadata fetch) moved from the old popover into the pane's settings section.
- **Transitive dependency tree** (mod detail pane, Dependencies tab): the flat dependency list is replaced by an interactive, indented tree showing dependencies-of-dependencies (cycle-safe), with each entry resolved to its installed mod's name/author and a three-state status (enabled / installed-but-disabled / missing). Per-row actions: **Enable** a disabled dependency, open an installed one on **Nexus**, or **Search Nexus** for a missing one; clicking an installed row opens that mod's own detail pane. Content packs now resolve their framework dependency correctly (the manifest's `ContentPackFor` is read alongside `Dependencies`), which also sharpens the Issues filter.
- **Offline mod type tags**: each mod is auto-classified into a type (UI, Framework, Content Patcher, Translation, Cosmetic, NPC, Audio, Map, Gameplay, …) inferred from its manifest — shown as a badge and filterable. Used as an **offline fallback** for the category filter: mods with no Nexus category are now grouped under their inferred type instead of a single "uncategorized" bucket. Ported from upstream, localized (en/th/fr).
- **Launch Game button** (Home page): starts Stardew Valley directly from StarHubFR using the launch profile configured in Settings (SMAPI or Vanilla), with the active profile shown beneath the button — wiring up launch logic that previously existed in the code but was never reachable from the UI.
  - Install-type aware: Steam installs launch through Steam (`steam://run/413150`), while direct/GOG installs run SMAPI's in-place launcher (`StardewValley`) directly. Previously the launch always routed through Steam whenever Steam was installed at all, which hijacked direct/GOG launches (Steam opened but the game never started).
- **Mod Config Editor** (`ModConfigEditorView` / `CodeEditorView`): Edit a mod's `config.json` directly from the app, opened via the "Code Editor" entry in a mod's context menu.
  - Hierarchical **visual editor**: settings are parsed into a searchable tree of typed rows (boolean, string, number), grouped by their nesting path, with an inline search bar to filter by key.
  - **Raw JSON editor** tab: a line-numbered, monospaced code editor (`CodeEditorView`, an `NSViewRepresentable` text view) for direct JSON editing, with live validation and an invalid-JSON warning.
  - **Reset** button (revert unsaved edits) and **Restore Config** button (roll back to a local `config.json.bak`, or pick another `.json` file to restore from), independent of the existing `ModConfigBackupManager` history reachable from the "ConfigBackups" tab.
- **In-App Changelog Viewer** (`AppChangelogView`): New sidebar entry rendering this `CHANGELOG.md` inside the app itself (lightweight Markdown: headings, bullets, inline emphasis), bundled into the app resources at build time.
- **Mod List Toolbar Rework**: the Install button moved from its own row to the right end of the filter row and renamed "Install mods"; the sort menu gained Name (Z-A), Author, and Version options (its button icon is now fixed instead of changing per selection); a new "With Config" filter scopes the list to mods (or packs with a qualifying child) that have a `config.json`; each configurable mod's row now shows a gear icon opening the config editor directly, matching upstream's discoverability while keeping the existing right-click "Code Editor" entry as a second access point.
- **Full French Localization** (`assets/fr.json`, 496 strings): French added as a third supported app language (alongside English and Thai), selectable in Settings and prioritized as the default for French-locale systems — matching this fork's own name (StarHubFR).
- App renamed to **StarHubFR** in the version string shown on the Home page.
- App Info's Developer row now credits **mrbabilo** for this fork's development, alongside **AppleBoiy** for the original app.
- **In-App Nexus Downloads** (on the **Mod Updates** page — the mod-update panel, previously mislabelled "Software Update"): Download mods directly from StarHubFR, complementing (never replacing) manual drag-and-drop install. Both paths feed the existing install pipeline (`ModZipInstaller`), which shows the conflict preview before installing:
  - **Premium update** — an in-app button that fetches the file directly (requires a Nexus Premium account for a direct download link; a clear message points free users to the Nexus path otherwise).
  - **Nexus update** — opens the mod's **Files** tab on Nexus, where the free green "Mod Manager Download" button hands the app an `nxm://` link; the app downloads the file and opens the install preview. The app now uses a single `Window`, so repeated `nxm://` links always route into the existing window instead of stacking new ones.
  - The **Mod Updates** list drops a mod as soon as you install its update (and won't re-list it on next launch), and orders mods most-recently-updated first.
- **Manifest version auto-correction**: after installing a mod update downloaded from Nexus (premium button or free `nxm://`), StarHubFR reconciles the installed `manifest.json` so the mod stops showing a phantom "update available". If the author forgot to bump the `Version`, it is surgically corrected to the mod's Nexus version — the exact version the update checker flags on, so the mod actually clears (only the `Version` value changes — comments/formatting preserved; never downgrades). For a same-version minor update (version unchanged but the Nexus upload is newer), it instead refreshes the mod's modification date so the update checker stops flagging it. Abstains on structured-dict version forms and multi-mod packs.

### Changed
- **App renamed to StarHubFR**: the app now identifies as **StarHubFR** to macOS — Dock, menu bar, Finder, and window title (`CFBundleName`/`CFBundleDisplayName`), and the built bundle and executable are now `StarHubFR.app` / `StarHubFR`. Only the bundle identifier (`com.appleboiy.StarHubTH`) is kept unchanged, to preserve access to the Keychain-stored Nexus API key and existing user preferences.
- **Settings Layout**: the Nexus Mods API key section moved from the bottom of Settings to right after the language picker; its footer now explains that the key is stored in the macOS Keychain, encrypted by the system, and never saved in plain text.
- **Mod Config Backup Manager**: now backs up every language/translation file a mod ships (en/de/es/fr/hu/id/it/ja/ko/pl/pt/ru/th/tr/uk/zh + `default.json`), not just `fr.json` — a backup now captures a mod's full set of localized overrides.
- **Automated test coverage** expanded across `SaveManager` (backup/restore/duplicate/branch folder operations), `ModConfigBackupManager`, and `ModInstallBackupManager` (created/restore/delete/cleanup-retention paths), using Swift Testing against a dedicated SPM package (`Package.swift`) — including a same-second backup-folder-name collision fix and a `listBackups` parsing fix uncovered while writing the new coverage.

### Removed
- **Thai UI language**: Thai is no longer a selectable app language — its translations (`assets/th.json` / `th.lproj`) and the Thai README (`README_TH.md`) were removed, leaving the app **bilingual (English / French)**. The **Thai Translation Hub** (browsing/tracking Thai translation mods) is unchanged. Existing users set to Thai fall back to French (French-locale systems) or English.

### Fixed
- **SMAPI Installer — installation was completely broken.** Two compounding issues, both root-caused against SMAPI's actual current distribution:
  - The hardcoded download endpoint (`smapi.io/get/latest`) no longer exists (confirmed: bare HTTP 404, no redirect). Fixed by resolving the current release dynamically through the GitHub Releases API instead, so this can't go stale again on future SMAPI versions.
  - Even after the download was fixed, installation still failed: SMAPI's packaging changed from a flat `internal/mac/payload` folder (which this app used to copy file-by-file) to a real installer program (`internal/macOS/SMAPI.Installer`) that decides internally which files go where and under what names — not something recoverable from the zip's structure alone. `install()`/`uninstall()` now run this official installer directly (non-interactively, via its stdin prompts) instead of reimplementing its file placement by hand. This also fixes `uninstall()` leaving orphaned `StardewModdingAPI*` files behind, which the old manual/local removal never accounted for.
- **SMAPI Installed Version Display**: `getInstalledVersion()` relied on `smapi-internal/manifest.json`, which no longer exists in SMAPI's current packaging, so the version shown right after installing stayed a generic "Installed" with no number until the game had been launched once. `install()` now records the exact release tag it downloaded, and the version display reads that back first.
- **Mod List Pagination**: toggling the new "With Config" filter didn't reset the current page, unlike every other filter — could leave the pagination footer's prev/next buttons in a stale state until the next navigation.

## [1.1.0] - 2026-07-22

### Added
- **Mod Zip Installer** (`ModZipInstaller` / `ZipModInfo`): Install mods by drag-and-dropping `.zip` files directly into the app. Heuristic multi-level structure detection: single folder with `manifest.json` → base folder; multiple folders with `manifest.json` → multi-mod pack; `manifest.json` at root → base = root.
  - Integrity validation: `.zip` extension + ZIP file signature (`PK\x03\x04`) + size limit (< 500 MB) + zip-bomb detection via `unzip -l` uncompressed-size check before extraction.
  - Dependency handling: scans dependencies via `manifest.json`, flags missing ones, suggests enabling installed-but-disabled mods, lists missing mods with Nexus links.
  - Config protection: never overwrites existing mods' `config.json` or `fr.json` (conflict reported instead).
  - Temporary extraction into `/tmp/StarHubTH_<timestamp>/` with conflict preview, then atomic move to `Mods_disabled` after user validation for full rollback.
  - Active-mod update preservation: when updating an already-enabled mod (in `Mods/`), the new version installs directly into `Mods/` to preserve enabled state; disabled or new mods always go to `Mods_disabled/`.
- **Mod Install Backup Manager** (`ModInstallBackupManager`): Automatic backup before overwriting an existing mod installation. Hybrid 3-tier retention: (1) 5 most recent always kept, (2) all backups ≤ 30 days kept, (3) beyond 30 days the most recent per calendar month kept.
- **Mod Config Backup Manager** (`ModConfigBackupManager`): Backup and restore `config.json`/`fr.json` files for enabled mods.
  - New dedicated error case (`.nothingToBackUp`) distinguishing "no enabled mods" from "mods exist but have no config files" — the empty backup folder is removed instead of creating a zero-content entry.
  - `createDirectory` failures are now propagated instead of silently swallowed.
  - Auto-cleanup removes index entries only after confirmed file deletion on disk.
  - Locking around on-disk JSON index prevents lost updates from concurrent create/restore/delete/cleanup calls.
  - Fixed nested folder path flattening for single-mod "pack" folders.
- **Nexus Mods Update Checker** (`NexusUpdateChecker`): Manual check for mod updates via Nexus Mods API (button-triggered, never automatic).
  - API key stored per-user in macOS Keychain (shared/embedded keys banned by Nexus).
  - Update detection: version strictly higher, OR same version but Nexus upload date more recent than local `installedFileDate` (folder modification date).
  - Bounded concurrency (6 parallel requests via `DispatchSemaphore` + `DispatchGroup`) with immediate abort on HTTP 429.
  - Category names (`category_2..27`) now localized instead of silently falling back to English.
- **Nexus Category Mapping** (`NexusCategory`): Full mapping of 26 Nexus Mods categories with localized names.
- **Install Preview View** (`InstallPreview`): Conflict preview screen showing existing vs. incoming files before installation.
- **Mod Install/Config Backups Views**: Dedicated UI for browsing and restoring installation and configuration backups.
- **Complete Localization**: Added 138 missing translation keys across English and Thai (100% key parity, 480 total keys) so every UI label resolves to real text instead of the raw key.
- **French Documentation**: Introduced `README.md` in French as the default project README, with cross-references to Thai (`README_TH.md`) and English (`README_EN.md`) versions.

### Changed
- **SMAPI Installer**: Refactored `install` and `uninstall` to run asynchronously on a background queue (`DispatchQueue.global(qos: .userInitiated)`) with staged progress updates (20% → 60% → 100%) so the caller is no longer blocked.
- **Mod List View**: Major rebuild (`+1135` lines) with category filter menu, pagination (15/page with direct page jump), uncategorized mod filter, mod activation order sorting, and mod description image support.
- **Main Thread Safety**: `fetchSteamUser`, `editSave`, `saveInventory`, and `zipToDesktop` (Settings backup buttons) now perform file I/O off the main thread instead of blocking the UI.
- **Dependency Cascade**: `applyChainToSet`'s disable cascade now only walks through currently-enabled mods, matching `toggleMod`'s equivalent BFS.
- **Save Manager**: Refactored (`+265`/`-` lines) with improved save branching and XML manipulation safety.
- **Thai Translation Hub**: Refactored view for cleaner download logic using GitHub Releases with normalized zip name comparison (handles dots vs. spaces in GitHub asset naming).
- **Toggle Button**: Fixed visual rebound and data-loss race condition during toggling.
- **Nexus Cache Reads**: `hasRecentCheck`/`cachedUpdates`/`cachedCategories`/`cachedExtras` now take the same lock every cache-write path already used.
- **Shared Avatar Component**: Remaining inline avatar-circle implementations in `ModProfilesView` now use the shared `InitialsAvatar` component (already applied elsewhere in this release).
- **Toggle Staleness**: `toggleMod`'s target enable/disable state is now re-derived from the current mod list at execution time instead of the (possibly stale) snapshot captured when the toggle was queued.

### Fixed
- **Nexus Update Checker**: A run that found real data (updates and/or categories/extras) no longer gets collapsed into `.error`/`.rateLimited` just because one other candidate failed or a 429 cut it short — previously discarded already-fetched data.
- **Category Counts**: `availableCategories` now resolves the same way the `.category` filter branch does (top-level mod), instead of counting each group child individually.
- **String Formatting**: 3 sites in `installThaiTranslation` building `"%@"`-template messages via concatenation instead of `String(format:)` now format correctly.
- **SMAPI Message Keys**: Concatenation bug in SMAPI message keys fixed.
- **Localization**: Hardcoded English strings routed through L10n: `build_app.py` codesign return code now checked, Steam Account/Player fallback/None tag and avatar-preset tooltips (previously Thai-only), missing "Profiles" case in `navigationTitleText`, unused `saves_item_id` key now applied.
- **Empty Backups**: Fixed creation of empty backup entries when no `config.json`/`fr.json` files are found in any enabled mod.
- **Index Consistency**: Fixed backup index diverging from disk when file deletion fails during automatic cleanup.
- **Mod Config Backup Path**: Fixed `ModConfigBackupManager` flattening a mod's nested folder path (single-mod "pack" folders resolved to the wrong phantom location).
- **Temp Directory Leak**: Fixed temp-dir leak on mid-analysis sheet dismissal and guarded against dropped zip destroying in-flight temp directories.

## [1.0.9] - 2026-07-18

### Fixed
- **Thai Translation Hub**: Fixed a bug where Group Mods were not correctly evaluated as installed. The app now recursively checks sub-folders (children) of group mods for the `th.json` translation file.
- **Thai Translation Hub**: Enhanced the UI by removing the confusing yellow warning triangle icon for installed translations, and updated the localized text to a positive confirmation message.

## [1.0.8] - 2026-07-08

### Added
- **Inventory Editor**: Added a new section in the Save Editor to view and modify player inventory items.
  - Safely edit stack amounts for items.
  - Delete items directly from your inventory.
  - Implemented safe XML manipulation using `XMLDocument` to prevent save file corruption.

### Fixed
- Fixed an issue in `StandardSection` where excessive padding caused large gaps between UI rows in Settings and App Info pages.

## [1.0.6] - 2026-07-04

### Added
- **SMAPI Log Viewer v2** — Logs page fully rebuilt:
  - **Source tabs**: Clearly separates StarHubTH app logs from SMAPI logs. Switch tabs to view only the source you need.
  - **Level filter pills**: Filter by INFO / WARN / ERROR / TRACE at any time. Works in combination with source tabs (e.g. SMAPI + WARN = only SMAPI warnings).
  - **Structured log entries**: Each entry carries a level, real SMAPI timestamp (HH:MM:SS), message, source, and mod name.
  - **Continuation line merging**: SMAPI log lines without a `[` prefix (continuation lines) are automatically merged into the previous entry.
  - **Reload button**: Reload `SMAPI-latest.txt` at any time without clearing app logs. SMAPI buffers and flushes in batches, not line-by-line.
  - **Clear app logs**: "Clear Logs" button removes only app-generated entries, leaving SMAPI log intact.
  - **Search bar**: Real-time search across message text and mod names.
  - **Clickable mod name badges**: Mod names in SMAPI log entries are clickable — navigates to the Mods page and highlights that mod.
  - **Copy button**: Copies all currently filtered entries to the clipboard.
  - **Auto-scroll toggle**: Opt in or out of auto-scrolling to the latest entry.
  - **Status bar**: Shows filtered entry count vs. total.
  - **Context menu**: Right-click any entry to copy that line.
  - **Color coding**: Red (ERROR), orange (WARN), blue (SMAPI/TRACE), default (INFO/app).
- **Centralized JSON Localization Source**: Added `assets/en.json` and `assets/th.json` as the source of truth for UI text. `build_app.py` now regenerates `Localizable.strings` from these files and fails if Thai/English keys do not match.

### Changed
- `LogEntry` now has a `source` field (`.app` / `.smapi`) to distinguish log origin.
- `log()` in ViewModel always sets `source: .app`.
- `loadSmapiLog()` sets `source: .smapi` and parses timestamps directly from the SMAPI format `[HH:MM:SS LEVEL  Context]`, including double-space handling. SMAPI buffers log output and flushes it in batches rather than line-by-line, so the Reload button may need pressing again after closing the game to see the complete log.
- Removed Japanese localization and the Japanese language picker option. The app now supports English and Thai only.
- Unsupported or removed saved language values now normalize to a supported language, preferring Thai when the user's system language is Thai.
- Thai save-branching terminology now uses "สร้างเซฟใหม่" instead of "แตกสาขา".
- `build_app.py` now uses a project-local Swift module cache so local builds work without writing to the user-level compiler cache.

### Fixed
- Fixed Thai season names appearing inside the English Saves list by making save seasons use centralized localization keys.
- Fixed nested save branches disappearing from the parent-child Saves tree by rebuilding the hierarchy recursively from detected parent folders instead of using a single-level `_copy` / `_branch` regex.
- Fixed mixed-language Backup Timeline labels by localizing backup, restore, branch/create-save, relative time, and date display through the selected app language.
- Fixed several remaining hardcoded Save/Settings/Logs/Mod List strings so Thai and English translations stay in sync.

## [1.0.5] - 2026-07-04

### Added
- **Typed Localization System (L10n)**: Replaced all raw Thai string keys with a typed `L10n` enum. Every UI string now goes through `vm.L(L10n.Section.key)` — compiler will catch missing or mistyped keys instead of silently falling back.
- **Auto-toggle Dependencies Setting**: Added a new "Mod Behavior" section in Settings with a toggle to enable/disable automatic dependency chain toggling. When enabled, opening a mod also enables its required dependencies, and closing a mod closes mods that depend on it. Can now be turned off for manual per-mod control.
- **Mod Profile Improvements**:
  - Profile detail sheet now reflects actual filesystem state when the active profile is opened (no more "0 mods" display).
  - Creating a new profile now snapshots currently enabled mods automatically instead of starting empty.
  - Profile checkbox list now groups mods the same way as the main Mod List page (groups stay grouped instead of being flattened).
  - Checking a mod in a profile now respects the "Auto-toggle Dependencies" setting — checking one mod can cascade-enable its dependencies.
  - Toggling mods on the main Mod List page now syncs the active profile's stored list automatically.
  - Fixed a critical bug where group mods (e.g. Eli & Dylan with 15 sub-mods) were incorrectly matched by `uniqueId = ""` in `applyProfileToFilesystem`, causing only standalone mods to apply correctly. Groups now match by checking if any child is in the enabled list.
  - `updateProfile` (OK button) now correctly applies changes to the filesystem when editing the active profile, instead of being overwritten by a sync from the old filesystem state.
- **Core Extensions — 3-State Status**: The Core Extensions section on the Home screen now distinguishes between three states:
  - ✅ Green: Installed and enabled
  - 🟠 Orange: Installed but disabled
  - ❌ Red: Not installed
- **Core Extensions — Author & Version**: Each core mod row now shows the author name and installed version when the mod is found on disk.
- **Core Extensions — SVE**: Added Stardew Valley Expanded (SVE) to the Core Extensions tracking list.
- **English README & Nexus Description**: Added `README_EN.md` and `nexus_description_en.txt` for international users. Added `[!IMPORTANT]` callout at the top of the Thai README linking to the English version.

### Changed
- `smapiInstalledVersion` changed from `String` (using a Thai sentinel string) to `String?` (`nil` = not installed) — removes a fragile string comparison from business logic.
- `SmapiInstaller` status messages now use `L10n.Smapi` keys instead of `String(localized:)`, ensuring they go through the same runtime language bundle as the rest of the app.
- `applyChain` in `ProfileDetailSheet` now delegates entirely to `vm.applyChainToSet(mod:enable:currentEnabled:)` in the ViewModel — single source of truth, guaranteed identical behavior between the Mod List page and the Profile detail page.

### Fixed
- Fixed profile mod count showing 0 on re-open by loading from actual filesystem state for the active profile in `onAppear`.
- Fixed `applyProfileToFilesystem` not moving group mod folders because `uniqueId` for groups is always `""`.
- Fixed `syncActiveProfileIds` being called after `applyProfileToFilesystem` overwrote the newly saved `enabledModIds` with the old filesystem state.
- Fixed sidebar section headers being re-translated via `LocalizedStringKey` after already receiving a translated string — headers now use `Text(string)` directly.
- Fixed hardcoded Thai strings in `SaveEditorView`, `SettingsView`, `ModListView`, `MainView` alert, and `toggleMod` log messages.

## [1.0.4] - 2026-07-04

### Added
- Added **Mod Profiles** feature: Create, switch, and delete multiple mod profiles to manage different mod setups easily.
- Added a Profile Indicator badge next to the Steam avatar on the Home screen to quickly identify the active profile.
- Added "Select All" and "Deselect All" buttons in the Mod Profiles management window.
- Added Mod ID (`UniqueID`) support to the Mod List search bar, allowing you to search mods by their internal ID.

### Changed
- **Smart Dependency Management**:
  - When enabling a mod, the app now automatically and recursively enables all REQUIRED dependencies.
  - When disabling a mod, the app now automatically and recursively disables all enabled mods that rely on it, preventing crashes from missing dependencies.
  - This system correctly navigates group folders to find the exact sub-mods involved in the dependency chain.
- Enhanced the Dependency Status Indicator in the Mod Info popup with 3 clear states:
  - ✅ Green Checkmark: Dependency is installed AND enabled.
  - ❕ Orange Exclamation: Dependency is installed BUT disabled.
  - ❌ Red Cross: Dependency is NOT installed.
- Simplified the Mod List toolbar by removing the redundant API status indicator (this status is already available on the Home screen).

### Fixed
- Fixed a major flaw in the mod toggle logic where group folders failed to resolve sub-mod dependencies.
- Fixed the API indicator styling conflict that caused a "double border" glitch due to native macOS toolbar styling.

## [1.0.3] - 2026-07-03

### Changed
- Standardized UI components (Settings/Toggles) to match native macOS aesthetics.
- Replaced custom toggle switches with native macOS `SwitchToggleStyle`.
- Improved UI alignment by allowing components to size naturally and align right in settings.
- Moved search bars and action buttons (like refresh/status badges) to the native macOS Navigation Toolbar.
- Renamed "Game System Info" section to "App Info".
- Added native-style section headers to the Sidebar (e.g., "Game Management", "System Settings", "Online Services") to group menu items logically.

### Fixed
- Fixed app launching to the incorrect default tab (now opens to the Home/Profile page).
- Implemented full Navigation History, allowing the macOS Back/Forward toolbar buttons to correctly navigate through previously visited tabs.
- Reduced sizes of toggle switches and info popover buttons to be properly proportional to the surrounding text.
- Removed redundant English parenthetical texts from localized Thai UI strings.
- Fixed a bug where English and Japanese localizations in the Settings page failed to display properly due to mismatched translation keys.

## [1.0.2] - 2026-07-03

### Added
- Added full **Japanese Localization** (Trilingual Support).

### Fixed
- Fixed a bug where navigation titles and `String(localized:)` did not dynamically update when changing languages in-app.
- Fixed a type mismatch bug that caused save file money to display as corrupted memory addresses when formatted with commas.
- Improved localized format strings in the Saves View to respect native language grammar structures.
- Cleaned up redundant English parentheses in Thai and Japanese UI texts.

## [1.0.1] - 2026-07-01

### Added
- Added partial Thai translation (~41%) for **Sword & Sorcery** by DaisyNiko.
  - ✅ **Mateo** — Core dialogue, Events (0H–14H), Marriage dialogue, Custom Talk (CH2–CH5)
  - ✅ **Hector / Biróg** — Core dialogue, Events (0H–14H) including D&D session, river restoration, and grove revelation; Marriage dialogue; Custom Talk (CH2–CH5 + Other)
  - ✅ **Eyvind** — Chapter 2–4 dialogue (backstory with Mateo)
  - ✅ **Cirrus** — Core dialogue, Festival dialogue (all seasons), Gift reactions, Movie reactions, Resort dialogue, Player Death reactions
  - 🔄 **Cirrus** — Marriage dialogue, Events (0H–10H), Strings (in progress)
  - ⏳ **Dandelion, Roslin, and remaining characters** — Pending
- Updated README.md to include Sword & Sorcery and added full Thai-language README section.

## [1.0.0] - 2026-07-01

### Added
- Initial release of the Thai translation collection.
- Added translation for **UI Info Suite 2 Alternative** (v2.8.32) by DazUki.
- Added translation for **Unlockable Bundles** (v4.3.1) by DeLiXx.
- Added translation for **Wear More Rings** (v7.9) by bcmpinc.
- Added translation for **World Navigator** (v1.4.2) by pneuma163.

[Unreleased]: https://github.com/mrbabilo/StarHubFR/compare/v1.52.0...HEAD
[1.52.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.51.0...v1.52.0
[1.51.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.50.0...v1.51.0
[1.50.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.49.0...v1.50.0
[1.49.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.48.0...v1.49.0
[1.48.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.47.0...v1.48.0
[1.47.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.46.0...v1.47.0
[1.26.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.25.0...v1.26.0
[1.25.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.24.0...v1.25.0
[1.24.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.23.0...v1.24.0
[1.23.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.22.0...v1.23.0
[1.22.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.21.0...v1.22.0
[1.21.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.20.0...v1.21.0
[1.20.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.19.1...v1.20.0
[1.19.1]: https://github.com/mrbabilo/StarHubFR/compare/v1.19.0...v1.19.1
[1.19.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.18.0...v1.19.0
[1.18.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.17.0...v1.18.0
[1.17.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.16.0...v1.17.0
[1.16.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.15.0...v1.16.0
[1.15.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.14.1...v1.15.0
[1.14.1]: https://github.com/mrbabilo/StarHubFR/compare/v1.14.0...v1.14.1
[1.14.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.13.1...v1.14.0
[1.13.1]: https://github.com/mrbabilo/StarHubFR/compare/v1.13.0...v1.13.1
[1.13.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.12.1...v1.13.0
[1.12.1]: https://github.com/mrbabilo/StarHubFR/compare/v1.12.0...v1.12.1
[1.12.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.11.1...v1.12.0
[1.11.1]: https://github.com/mrbabilo/StarHubFR/compare/v1.11.0...v1.11.1
[1.11.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.10.3...v1.11.0
[1.10.3]: https://github.com/mrbabilo/StarHubFR/compare/v1.10.2...v1.10.3
[1.10.2]: https://github.com/mrbabilo/StarHubFR/compare/v1.10.1...v1.10.2
[1.10.1]: https://github.com/mrbabilo/StarHubFR/compare/v1.10.0...v1.10.1
[1.10.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.9.1...v1.10.0
[1.9.1]: https://github.com/mrbabilo/StarHubFR/compare/v1.9.0...v1.9.1
[1.9.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.8.0...v1.9.0
[1.8.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.7.1...v1.8.0
[1.7.1]: https://github.com/mrbabilo/StarHubFR/compare/v1.7.0...v1.7.1
[1.7.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.6.0...v1.7.0
[1.6.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.5.0...v1.6.0
[1.5.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/mrbabilo/StarHubFR/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/mrbabilo/StarHubFR/compare/e38c4eb...v1.1.0
[1.0.9]: https://github.com/mrbabilo/StarHubFR/commit/e38c4eb
[1.0.8]: https://github.com/mrbabilo/StarHubFR/commit/b367896
[1.0.6]: https://github.com/mrbabilo/StarHubFR/compare/v1.0.5...v1.0.6
[1.0.5]: https://github.com/mrbabilo/StarHubFR/compare/v1.0.4...v1.0.5
[1.0.4]: https://github.com/mrbabilo/StarHubFR/compare/v1.0.3...v1.0.4
[1.0.3]: https://github.com/mrbabilo/StarHubFR/compare/v1.0.2...v1.0.3
[1.0.2]: https://github.com/mrbabilo/StarHubFR/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/mrbabilo/StarHubFR/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/mrbabilo/StarHubFR/releases/tag/v1.0.0
