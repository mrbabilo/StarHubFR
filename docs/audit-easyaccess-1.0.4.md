# Easy Access Buttons 1.0.4 et Auto Patcher 1.0.1 (2026-10-22)

**Verdict : bien écrit, mais un défaut réel trouvé après audit — gels de ~8 s
par frame sur un grand parc.** Voir « Le défaut trouvé en jeu » plus bas : deux
patchs de l'Auto Patcher appellent `AccessTools.TypeByName` dans des délégués
de visibilité évalués plusieurs fois par frame, et le `TypeByName` d'Harmony
n'a **aucun cache** — chaque appel réénumère tous les types de tous les
assembly chargés. Sur le parc (592 DLL de mods), chaque appel coûte ~8 s de
CPU à 100 % avec tempête d'allocations et de GC (RAM mesurée à 1,2 Go) :
FPS 0 dès qu'un coffre est ouvert ou que le GameMenu se rouvre. Remède en
attendant un correctif amont : `"ChestsAnywhere": false` et
`"ConvenientChests2": false` dans `patches.json` (les boutons visés restent à
leur place d'origine ; les quatre autres patchs cachent leurs champs en
statique et sont sains).

## Périmètre et preuves

Décompilation ILSpy (`ilspycmd`, scratchpad `/tmp/audit-eab/`, rien exécuté) des
deux DLL du parc, lecture intégrale (31 fichiers C#), lecture des manifestes,
`config.json`, `patches.json`, `i18n/` (9 langues), README. Journal SMAPI du
parc (`SMAPI-latest.txt`, session du 2026-10-20 22:10) et page Nexus 53328
consultées.

| Binaire | SHA-256 |
|---|---|
| EasyAccessButtons.dll 1.0.4 | `51d0eab49b13715f4e8f03fedcf5bbf560d7e76a3dc0d0f3c917b3ea2600ff5e` |
| EasyAccessAutoPatcher.dll 1.0.1 | `ac98447817000e9ec40e06dad2c51af5468792ac0b1fc2653ccfd398eab3ce00` |

Versions : la page Nexus porte 1.0.4 (fichier principal) et 1.0.1
(Auto Patcher, optionnel), tous deux du 2026-10-20 — **à jour**, mêmes versions
et même date que les dossiers du parc. La page annonce le retrait des six
anciens patchs optionnels séparés (« older single patches will no longer be
maintained ») : aucun dossier `Yadm.*` orphelin sur le parc, la migration est
propre. Aucun ancien patch à supprimer à la main.

Sur ce parc, le journal SMAPI confirme l'application de cinq des six patchs du
Patcher : Chests Anywhere, Convenient Chests 2, Convenient Inventory,
Qi's Perfection Tracker, UI Info Suite 2 Alternative. Le sixième
(UnlockableBundles, `DLX.Bundles`) vise un mod absent — il est sauté sans
bruit, comme prévu. Generic Mod Config Menu est chargé, donc les engrenages
« Options » du menu de disposition sont fonctionnels.

## Ce que fait la paire

**Easy Access Buttons** remplace la pile verticale des boutons à droite de
l'inventaire par une grille réglable (1 à 3 colonnes, jusqu'à 6 rangées, pas de
72 px, cellules de 64) avec défilement à la molette ou aux flèches, un engrenage
et une corbeille repositionnée. Les boutons vanilla (Centre de Junimos,
Ranger, Remplir les piles, couleur du coffre, OK) entrent dans la grille, leur
clic est réimplémenté côté mod (`organizeItemsInList`, ouverture du menu du
Centre). L'engrenage ouvre `ButtonLayoutMenu` : ordre, afficher/cacher par
bouton, engrenage par bouton tiers qui ouvre le menu GMCM du mod concerné,
réinitialisation. Une API publique (`AddButton`, `Reserve`,
`ReserveContainerInventory`, `GetBounds`, `SetSettings`) laisse d'autres mods
poser leurs boutons dans la colonne.

**Auto Patcher** est l'envers de l'API : au lancement, il déplace dans la
colonne les boutons de six mods connus (Chests Anywhere, Convenient Chests 2,
Convenient Inventory, UI Info Suite 2 Alternative, Unlockable Bundles,
Qi's Perfection Tracker) par réflexion typée, chacun désactivable dans
`patches.json` (lu, jamais écrit). Si l'ancien patch mono-mod d'Easy Access est
encore installé, le patch correspondant saute — c'est la règle « le bouton ne
doit pas bouger deux fois » du README.

`HoverTipClamp` mérite une mention à part : c'est un patch **global** sur
`IClickableMenu.drawHoverText` (surcharge `StringBuilder`), qui repositionne
n'importe quel info-bulle du jeu — y compris ceux des autres mods — quand il
sortirait de l'écran. C'est une amélioration voulue, mais elle change le
comportement du jeu entier, pas seulement des menus visés. À se rappeler si un
jour un info-bulle d'un autre mod se met à mal positionner.

## Qualité du code

Les garde-fous sont systématiques et corrects : chaque délégué fourni par un
mod tiers (visibilité, nom, clic) tourne dans un `try`/`catch` qui journalise
(`LogOnce` pour éviter le spam) et dégrade sans casser ; le transpileur du
dessin sous info-bulles cherche un motif IL précis et, s'il ne le trouve pas,
annonce « les boutons restent dessinés au-dessus » au lieu de planter ; chaque
patch du Patcher vérifie l'existence du type et de chaque champ avant de
s'appliquer, et dit en log ce qu'il laisse en place. L'état par menu (position
d'origine de la corbeille, défilement, décalage du sélecteur de couleur) vit
dans des `ConditionalWeakTable` indexées par l'instance du menu : rien ne
survit à la fermeture d'un menu, rien ne fuit entre deux coffres.

Hygiène : pas un seul accès réseau dans les deux DLL ; écritures limitées à
`config.json` du mod (à chaque réordonnancement dans le menu de disposition) ;
lectures de fichiers étrangers limitées à `patches.json` et au `config.json` de
Chests Anywhere, tous deux en lecture seule, le second avec cache par date de
modification. `i18n` : parité 15/15 entre `default.json` et `fr.json`, français
naturel (« Son mod le cache pour l'instant », « Ranger l'inventaire ») ; les
noms des boutons tiers sont repris dans la langue du mod ciblé avant de
retomber sur un libellé anglais, ce qui est le bon ordre.

## Points relevés — tous mineurs

1. **Réflexion à chaque tick, toute la session** (UI Info Suite 2 Alternative).
   `UiInfoSuitePatch.OnUpdateTicked` reste abonné à vie et interroge quatre
   champs statiques par réflexion à chaque tick (60/s) dès que le monde est
   prêt, y compris hors menus — c'est le seul code de la paire qui tourne hors
   menus. Coût estimé négligeable (quelques microsecondes par tick) mais
   évitable : un test « le menu du jeu est-il ouvert » coûterait moins que
   quatre `GetValue`. (Qi's Perfection fait mieux : il se désabonne après avoir
   chargé son icône.)
2. **`stat` disque à chaque frame, menu coffre ouvert** (Chests Anywhere).
   La visibilité du bouton « Ranger l'inventaire » relit la date de
   `config.json` de Chests Anywhere à chaque évaluation, donc à chaque frame
   tant qu'un coffre est ouvert. Deux appels système par frame, bornés, mais
   un cache d'une seconde suffirait.
3. **`GetProperty` non mis en cache** (Convenient Chests 2). Le déplacement des
   boutons lock/note/categorize recherche ses propriétés `X`, `Y`, `Width`,
   `Height` par réflexion à chaque appel de `Move`, soit une vingtaine de
   recherches par frame quand l'overlay est visible. Petit mais répété ; les
   autres patchs mettent leurs `FieldInfo` en cache statique dès l'entrée.
4. **Double mise en page par frame** dans `ItemGrabMenu.draw` (préfixe et
   postfix réappliquent `ContainerLayout.Apply`), et `FullOrder` réalloue ses
   listes et re-trie à chaque appel, donc plusieurs fois par frame quand
   l'inventaire est ouvert. Tout est borné (une dizaine de boutons) : coût réel
   faible, coût de principe plus élevé que nécessaire.
5. **Patch global des info-bulles** — voir plus haut. Voulu, mais hors
   périmètre des menus du mod.
6. **Fragilité générique face à 1.7.** Toute la paire repose sur des
   signatures actuelles : surcharge `StringBuilder` de `drawHoverText`, champs
   privés d'`InventoryPage` et `ItemGrabMenu`, motif IL de
   `InventoryPage.draw`, types internes des six mods ciblés. Le code prévient
   proprement quand une cible bouge — sauf un cas : si `TargetMethod` de
   `HoverTipClamp` ne trouve plus sa surcharge, il rend `null` et
   `PatchAll` lève, ce qui fait échouer l'`Entry` entière pendant que les
   patchs déjà posés restent en place. En 1.6.14 la surcharge existe ; c'est le
   point à relire le jour où 1.7 sort.
7. **Recouvrements A5-T7 : néant.** Les patchs visent des méthodes de menus
   (`draw`, `performHoverAction`, `receiveLeftClick`, `ReinitializeComponents`,
   `DrawUi`) que rien d'autre du parc ne touche ; aucun recoupe avec
   UltraSmooth, Stardropium ou Radiance.

## Le défaut trouvé en jeu (2026-10-22, après l'audit statique)

L'audit statique n'a rien vu parce que le code est borné ; le défaut est un
**coût par appel qui dépend de la taille du parc**. Prouvé par capture :

1. **Symptôme** : FPS 0 et RAM qui grimpe (footprint 1,2 Go, GC en tempête)
   pendant ~8 s à chaque ouverture de coffre, et à chaque réouverture du
   GameMenu après un passage par le calendrier/bilboard. Récurent tant que le
   menu reste ouvert. Aucune exception.
2. **Capture** : pile managée nommée par `dotnet-stack` (la socket IPC
   `dotnet-diagnostic-*` vit dans `$TMPDIR`) sur le process gelé :
   `ChestsAnywherePatch.OptionOn()` → `HarmonyLib.AccessTools.TypeByName` →
   `Enumerable.FirstOrDefault(AllTypes(), t => t.FullName == name)` →
   `RuntimeType.get_FullName()` → `TypeString::AppendType` (récursion ~2 100
   niveaux dans l'échantillon natif), le tout sous
   `ContainerLayout.Apply` ← `ItemGrabMenu.performHoverAction` (chaque frame).
3. **Cause** : `ChestsAnywherePatch.OptionOn()` (bouton « Ranger l'inventaire »
   de Chests Anywhere) fait `AccessTools.TypeByName("Pathoschild.Stardew.ChestsAnywhere.ModEntry")`
   **à chaque évaluation de visibilité** ; idem `ConvenientChestsColumn`
   (`HidingSideTab` → `TypeByName("ConvenientChests.ModEntry")`, et
   `ModuleOn` ×2) pour les boutons lock/note/categorize, y compris sur la
   grille d'inventaire du GameMenu. Le `TypeByName` d'Harmony 2.3 enchaîne
   `Type.GetType` raté puis **deux passes complètes sur tous les types de
   tous les assembly**, sans mémorisation. L'auteur avait mis en cache la
   lecture de `config.json` (date de modification), pas la recherche de type.
4. **Échelle** : invisible sur un petit parc (passe = millisecondes),
   ~8 s par appel sur 592 DLL de mods. L'audit initial avait mesuré le coût
   par frame du code lu, pas le coût par appel d'une dépendance qui croît
   avec l'écosystème installé.
5. **Bisect** : `patches.json` tout `false` → plus aucun gel ;
   tout `true` sauf `UIInfoSuite2` → gel reproduit (même signature) ;
   pile capturée au troisième gel. `createdump` échoue sur un process Rosetta
   (`thread_get_state FAILED`) — `dotnet-stack` est l'outil qui marche.

## Pour StarHubFR

**À signaler à l'auteur** (Yadm, Nexus 53328) : cacher les résultats de
`AccessTools.TypeByName` dans des champs statiques remplis à `Apply()`, comme
il le fait déjà pour `ConfigTime` — quatre sites d'appel concernés
(`ChestsAnywherePatch.OptionOn`, `ConvenientChestsColumn.HidingSideTab`,
`ModuleOn` ×2). Le remède utilisateur (`patches.json`) désactive aussi les
boutons, pas seulement le coût.

Rien d'autre à porter : le mod couvre un besoin en jeu (une colonne au lieu
d'une pile) sans rapport avec nos axes. Seule remarque d'écosystème : son API
publique (`AddButton`/`Reserve`) est exactement le genre de contrat que notre
axe E devra décrire quand il listera les boutons d'un mod — six mods passent
déjà par elle plutôt que par leur propre emplacement. Entrée enregistrée dans
`SOURCES.md` § 6.
