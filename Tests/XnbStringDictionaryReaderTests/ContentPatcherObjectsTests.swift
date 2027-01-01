import Foundation
import Testing
@testable import StarHubTHCore

/// La lecture d'un pack Content Patcher (B6-D1) : `EditData` des deux tables
/// d'objets, `Load` de PNG, `Include`, jetons simples — et leur rassemblement
/// depuis la liste de mods de l'app (B6-D2, suites 2 : un seul parcours du
/// dossier `Mods`, celui du scanner). Packs fabriqués dans un dossier
/// jetable — aucun jeu ni mod du parc dans le dépôt ; les PNG y sont des
/// octets quelconques (leur décodage est B6-D3) ; le parc réel seulement
/// derrière `STARDEW_MODS_DIR`.
///
/// `.serialized` : la mémoire de `cachedRead` est celle du **processus** et
/// ne garde qu'une entrée — les tests qui la touchent (dont le parc réel,
/// ~1 min) ne peuvent pas se croiser sans s'évincer mutuellement.
@Suite(.serialized)
struct ContentPatcherObjectsTests {
    /// Un dossier jetable avec le pack dedans (`content.json` à sa racine) ;
    /// `writeOutside` pose des fichiers **à côté** du pack pour prouver
    /// qu'on ne les lit jamais. Les écritures jettent (revue B6-D) : une
    /// fixture mal posée fait échouer le test au lieu de le laisser tourner
    /// à vide sur un dossier absent.
    private struct PackFixture {
        let home: URL
        let pack: URL
        init() throws {
            home = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            pack = home.appendingPathComponent("[CP] Pack")
            try FileManager.default.createDirectory(at: pack, withIntermediateDirectories: true)
        }
        @discardableResult
        func write(_ relative: String, _ text: String) throws -> URL { try write(in: pack, relative, text) }
        @discardableResult
        func writeOutside(_ relative: String, _ text: String) throws -> URL { try write(in: home, relative, text) }
        private func write(in base: URL, _ relative: String, _ text: String) throws -> URL {
            let url = base.appendingPathComponent(relative)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try text.write(to: url, atomically: true, encoding: .utf8)
            return url
        }
        func read(modId: String, language: String = "fr") -> ContentPatcherObjects {
            ContentPatcherObjects.readPack(at: pack, modId: modId, language: language)
        }
        func remove() { try? FileManager.default.removeItem(at: home) }
    }

    /// Le PNG stocké est l'emplacement résolu du fichier : même normalisation
    /// pour l'attendu (`/var` est un symlink sur macOS, §4.9).
    private static func location(_ url: URL) -> URL {
        url.resolvingSymlinksInPath().standardized
    }

    /// Le dossier `Mods` d'un jeu, fabriqué dans un dossier jetable : mods C#,
    /// groupes, packs actifs ou désactivés — la lecture s'y exerce sur la
    /// liste de mods de l'app (suites 2). Même règle d'écriture que
    /// `PackFixture` : jeter, pas avaler.
    private struct ModsFixture {
        let mods: URL
        init() throws {
            mods = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString).appendingPathComponent("Mods")
            try FileManager.default.createDirectory(at: mods, withIntermediateDirectories: true)
        }
        @discardableResult
        func write(_ relative: String, _ text: String) throws -> URL {
            let url = mods.appendingPathComponent(relative)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try text.write(to: url, atomically: true, encoding: .utf8)
            return url
        }
        /// Un pack CP minimal : `manifest.json` pour Content Patcher, un
        /// `content.json` qui définit un objet de `SpriteIndex` donné.
        @discardableResult
        func writePack(_ folder: String, uniqueID: String, id: String, spriteIndex: Int) throws -> URL {
            try write("\(folder)/manifest.json", """
            {
                "Name": "\(folder)",
                "UniqueID": "\(uniqueID)",
                "ContentPackFor": { "UniqueID": "Pathoschild.ContentPatcher" }
            }
            """)
            return try write("\(folder)/content.json", """
            {
                "Changes": [
                    {
                        "Action": "EditData",
                        "Target": "Data/Objects",
                        "Entries": { "\(id)": { "Name": "\(id)", "SpriteIndex": \(spriteIndex) } }
                    }
                ]
            }
            """)
        }
        /// Un pack CP dont le `content.json` se réduit à une inclusion :
        /// réécrire l'inclusion ne touche ni le `manifest.json` ni le
        /// `content.json` — le pack change sans que sa signature bouge,
        /// c'est le levier des tests de mémoire.
        @discardableResult
        func writeIncludePack(_ folder: String, uniqueID: String, id: String, spriteIndex: Int) throws -> URL {
            try write("\(folder)/manifest.json", """
            {
                "Name": "\(folder)",
                "UniqueID": "\(uniqueID)",
                "ContentPackFor": { "UniqueID": "Pathoschild.ContentPatcher" }
            }
            """)
            try write("\(folder)/content.json", #"{"Changes": [{"Action": "Include", "FromFile": "patches/fig.json"}]}"#)
            return try includedPatch(folder, id: id, spriteIndex: spriteIndex)
        }
        /// (Ré)écrit l'inclusion d'un pack — sans toucher son `manifest.json`
        /// ni son `content.json`, et toujours à la même date fixe (secondes
        /// entières : une date relue puis reposée perd sa précision) : le
        /// contenu change sans que l'état du pack bouge, c'est le levier des
        /// tests de mémoire (`touch` : une date neuve, que la mémoire voit).
        @discardableResult
        func includedPatch(_ folder: String, id: String, spriteIndex: Int, touch: Bool = false) throws -> URL {
            let path = mods.appendingPathComponent("\(folder)/patches/fig.json").path
            let url = try write("\(folder)/patches/fig.json", """
            {"Changes": [{"Action": "EditData", "Target": "Data/Objects",
                          "Entries": {"\(id)": {"Name": "\(id)", "SpriteIndex": \(spriteIndex)}}}]}
            """)
            let date = touch ? Date(timeIntervalSince1970: 1_800_000_000) : Date(timeIntervalSince1970: 1_700_000_000)
            try FileManager.default.setAttributes([.modificationDate: date], ofItemAtPath: path)
            return url
        }
        func remove() {
            try? FileManager.default.removeItem(at: mods.deletingLastPathComponent())
        }
    }

    /// Un `ModItem` comme le scanner de l'app le poserait pour ce dossier :
    /// `folderName` **logique** (jamais de point, §4.1), `uniqueId` du
    /// manifeste, composants dans `children` pour un groupe.
    private static func modItem(_ folder: String, uniqueId: String, enabled: Bool = true,
                                children: [ModItem]? = nil, version: String = "") -> ModItem {
        ModItem(uniqueId: uniqueId, name: folder, folderName: folder, version: version, author: "",
                description: "", nexusUrl: "", nexusModId: "", isEnabled: enabled,
                dependencies: [], children: children, isGroup: children != nil)
    }

    @Test func anEditDataEntryWithItsLoadedPng() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Format": "2.9.0",
            "Changes": [
                {
                    "Action": "Load",
                    "Target": "Mods/{{ModId}}/Objects",
                    "FromFile": "assets/objects.png"
                },
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": {
                        "{{ModId}}_Fig": {
                            "Name": "Fig",
                            "DisplayName": "Fig",
                            "Texture": "Mods\\{{ModId}}\\Objects",
                            "SpriteIndex": 3
                        }
                    }
                }
            ]
        }
        """#)
        let png = try f.write("assets/objects.png", "png")
        let result = f.read(modId: "Author.Mod")
        guard let fig = result.objects["Author.Mod_Fig"] else {
            Issue.record("entrée Author.Mod_Fig manquante")
            return
        }
        // Le jeu écrit `Mods\Author.Mod\Objects` : l'entrée porte l'asset en `/`.
        #expect(fig.texture == "Mods/Author.Mod/Objects")
        #expect(fig.spriteIndex == 3)
        #expect(fig.displayName == "Fig")
        #expect(result.textures[ContentPatcherObjects.assetKey("Mods/Author.Mod/Objects")] == Self.location(png))
        // Revue S1 — un dossier donné avec barre finale se lit pareil : le
        // lecteur normalise sa racine (`resolvingSymlinksInPath`).
        let slashed = ContentPatcherObjects.readPack(at: URL(fileURLWithPath: f.pack.path + "/"),
                                                     modId: "Author.Mod", language: "fr")
        #expect(slashed.objects["Author.Mod_Fig"]?.spriteIndex == 3)
        #expect(slashed.textures[ContentPatcherObjects.assetKey("Mods/Author.Mod/Objects")] == Self.location(png))
    }

    /// B6 plan 2 : les champs de création d'une entrée `EditData` (défauts du jeu si absents,
    /// `nil` si un champ présent est illisible).
    @Test func creationFieldsOfEditDataEntries() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Format": "2.9.0",
            "Changes": [
                { "Action": "EditData", "Target": "Data/Objects", "Entries": {
                    "A_Fig": { "Name": "Fig", "Type": "Basic", "Price": 120, "Edibility": "15", "SpriteIndex": 3 },
                    "A_Bare": { "SpriteIndex": 4 },
                    "A_Tok": { "Name": "Tok", "Price": "{{Unknown}}", "SpriteIndex": 5 }
                } },
                { "Action": "EditData", "Target": "Data/BigCraftables", "Entries": {
                    "A_Keg": { "Name": "Keg", "Price": 50, "CanBePlacedOutdoors": false, "IsLamp": true }
                } }
            ]
        }
        """#)
        let result = f.read(modId: "A")
        #expect(result.objects["A_Fig"]?.creation == GameCatalog.Creation(name: "Fig", type: "Basic", price: 120, edibility: 15))
        #expect(result.objects["A_Bare"]?.creation == GameCatalog.Creation(name: "A_Bare", type: nil, price: 0, edibility: -300))
        #expect(result.objects["A_Tok"] != nil)
        #expect(result.objects["A_Tok"]?.creation == nil)
        #expect(result.bigCraftables["A_Keg"]?.creation == GameCatalog.Creation(
            name: "Keg", type: "Crafting", price: 50, canBePlacedOutdoors: false, canBePlacedIndoors: true, isLamp: true))
    }

    @Test func hatsBootsAndFurnitureTextEntries() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("i18n/default.json", #"{ "hat.name": "Top Hat" }"#)
        try f.write("i18n/fr.json", #"{ "hat.name": "Haut-de-forme" }"#)
        try f.write("content.json", #"""
        {
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/hats",
                    "Entries": {
                        "{{ModId}}_Top": "Top/desc/true/false//{{i18n:hat.name}}/4/Mods\\{{ModId}}\\Hats",
                        "{{ModId}}_NoIndex": "Bare/desc/true/false//Sans index//Mods\\{{ModId}}\\Hats",
                        "{{ModId}}_Dyn": "Dyn/desc/true/false//Dyn/2/Mods\\{{Season}}\\Hats"
                    }
                },
                {
                    "Action": "EditData",
                    "Target": "Data/Furniture",
                    "Entries": { "{{ModId}}_Sofa": "Sofa/couch/-1 -1/3 1/1/100/-1/Canapé/6/Mods\\{{ModId}}\\Furniture" }
                }
            ]
        }
        """#)
        let read = f.read(modId: "Me.Pack")
        let top = read.families[.hat]?["Me.Pack_Top"]
        #expect(top?.displayName == "Haut-de-forme")
        #expect(top?.spriteIndex == 4)
        #expect(top?.texture == #"Mods\Me.Pack\Hats"#)
        // Identifiant non numérique sans index, ou planche à jeton inconnu : pas d'entrée.
        #expect(read.families[.hat]?["Me.Pack_NoIndex"] == nil)
        #expect(read.families[.hat]?["Me.Pack_Dyn"] == nil)
        let sofa = read.families[.furniture]?["Me.Pack_Sofa"]
        #expect(sofa?.size == .init(width: 48, height: 32))
        #expect(sofa?.displayName == "Canapé")
        // La fusion pose les meubles du pack sans écraser le jeu.
        let merged = GameCatalog.build(objects: GameCatalogTests.table([]), bigCraftables: GameCatalogTests.table([]),
                                       language: "fr", tables: ItemFamilyTables()) { _ in nil }.merging(read)
        var item = InventoryItem(slotIndex: 0, itemId: "Me.Pack_Sofa", name: "Sofa", stack: 1, isObject: false)
        item.family = .furniture
        #expect(merged.entry(for: item)?.spriteIndex == 6)
    }

    @Test func targetTokensInFromFile() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Changes": [
                {
                    "Action": "Load",
                    "Target": "Mods/A/Fig, Mods/A/Plum",
                    "FromFile": "assets/{{TargetWithoutPath}}.png"
                }
            ]
        }
        """#)
        let fig = try f.write("assets/Fig.png", "png")
        let plum = try f.write("assets/Plum.png", "png")
        let result = f.read(modId: "A")
        #expect(result.textures.count == 2)
        #expect(result.textures[ContentPatcherObjects.assetKey("Mods/A/Fig")] == Self.location(fig))
        #expect(result.textures[ContentPatcherObjects.assetKey("Mods/A/Plum")] == Self.location(plum))
    }

    @Test func configTokensUseDefaultThenConfigJson() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "ConfigSchema": {
                "Style": { "AllowValues": "Red, Blue", "Default": "Red, Blue" }
            },
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": {
                        "A_Fig": { "Name": "Fig", "Texture": "Mods/A/{{Style}}", "SpriteIndex": 0 }
                    }
                }
            ]
        }
        """#)
        // Default "Red, Blue" : le premier élément de la liste.
        #expect(f.read(modId: "A").objects["A_Fig"]?.texture == "Mods/A/Red")
        // config.json du joueur l'emporte sur le défaut du schéma.
        try f.write("config.json", #"{"Style": "Blue"}"#)
        #expect(f.read(modId: "A").objects["A_Fig"]?.texture == "Mods/A/Blue")
    }

    @Test func anIncludedFileIsRead() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Changes": [
                { "Action": "Include", "FromFile": "patches/objects.json, patches/more.json" }
            ]
        }
        """#)
        try f.write("patches/objects.json", #"""
        {
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "A_Plum": { "Name": "Plum", "SpriteIndex": 1 } }
                }
            ]
        }
        """#)
        try f.write("patches/more.json", #"{"Changes": [{"Action": "EditData", "Target": "Data/Objects", "Entries": {"A_Nut": {"Name": "Nut", "SpriteIndex": 2}}}]}"#)
        let result = f.read(modId: "A")
        #expect(result.objects["A_Plum"]?.spriteIndex == 1)
        #expect(result.objects["A_Nut"]?.spriteIndex == 2)
    }

    @Test func anUnresolvedTokenDropsTheEntry() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": {
                        "{{Season}}_Fig": { "Name": "Fig", "SpriteIndex": 0 },
                        "A_Berry": { "Name": "Berry", "Texture": "Mods/A/{{Season}}", "SpriteIndex": 1 }
                    }
                }
            ]
        }
        """#)
        let result = f.read(modId: "A")
        #expect(result.objects["{{Season}}_Fig"] == nil)
        #expect(result.objects["A_Berry"] == nil)
    }

    /// Revue B6-D — une entrée `{}` (objet vide, pas `null`) reste une entrée
    /// de repli, comme au jeu : nom = identifiant, planche par défaut, case 0.
    @Test func anEmptyEntryStillCounts() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "A_Fig": {} }
                }
            ]
        }
        """#)
        let result = f.read(modId: "A")
        guard let fig = result.objects["A_Fig"] else {
            Issue.record("entrée A_Fig manquante — un objet vide reste une entrée")
            return
        }
        #expect(fig.displayName == "A_Fig")
        #expect(fig.texture == nil)
        #expect(fig.spriteIndex == 0)
    }

    /// Revue B6-D — comme Content Patcher, la **dernière** définition gagne
    /// dans un même pack : deux `EditData` successifs, deux `Load` du même
    /// asset, l'`Include` lu avant les `Changes` du `content.json` compte
    /// comme définition la plus ancienne. Entre packs, `absorb` garde
    /// « première gagne » (`absorbKeepsTheFirst`).
    @Test func theLastPatchWinsInsideAPack() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Changes": [
                { "Action": "Include", "FromFile": "patches/first.json" },
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "A_Fig": { "Name": "Fig", "Texture": "Mods/A/Objects", "SpriteIndex": 1 } }
                },
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "A_Fig": { "Name": "Fig", "Texture": "Mods/A/Objects", "SpriteIndex": 7 } }
                },
                { "Action": "Load", "Target": "Mods/A/Objects", "FromFile": "assets/first.png" },
                { "Action": "Load", "Target": "Mods/A/Objects", "FromFile": "assets/last.png" }
            ]
        }
        """#)
        try f.write("patches/first.json", #"{"Changes": [{"Action": "EditData", "Target": "Data/Objects", "Entries": {"A_Fig": {"Name": "Fig", "SpriteIndex": 0}}}]}"#)
        let first = try f.write("assets/first.png", "a")
        let last = try f.write("assets/last.png", "b")
        let result = f.read(modId: "A")
        #expect(result.objects["A_Fig"]?.spriteIndex == 7)
        #expect(result.textures[ContentPatcherObjects.assetKey("Mods/A/Objects")] == Self.location(last))
        #expect(result.textures[ContentPatcherObjects.assetKey("Mods/A/Objects")] != Self.location(first))
    }

    /// Revue B6-D — un nombre de config reste un nombre (`1` → `"1"`, pas
    /// `"true"`), un booléen JSON rend `"true"`/`"false"` : le pont
    /// `NSNumber` → `Bool` confond les deux, seul le type CF départage.
    @Test func aNumericConfigValueStaysANumber() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "A_Fig": { "Name": "Fig", "Texture": "Mods/A/{{Style}}", "SpriteIndex": 0 } }
                }
            ]
        }
        """#)
        try f.write("config.json", #"{"Style": 1}"#)
        #expect(f.read(modId: "A").objects["A_Fig"]?.texture == "Mods/A/1")
        try f.write("config.json", #"{"Style": true}"#)
        #expect(f.read(modId: "A").objects["A_Fig"]?.texture == "Mods/A/true")
    }

    /// Revue B6-D — un BOM UTF-8 en tête d'un JSON du pack (certains
    /// éditeurs Windows en posent) ne vide pas le pack : la marque se
    /// retire dans `PackFile.json`, avant `ManifestJSON.decode`.
    @Test func aBomDoesNotEmptyThePack() throws {
        let f = try PackFixture()
        defer { f.remove() }
        let json = #"{"Changes": [{"Action": "EditData", "Target": "Data/Objects", "Entries": {"A_Fig": {"Name": "Fig", "SpriteIndex": 0}}}]}"#
        try (Data([0xEF, 0xBB, 0xBF]) + Data(json.utf8))
            .write(to: f.pack.appendingPathComponent("content.json"))
        #expect(f.read(modId: "A").objects["A_Fig"]?.spriteIndex == 0)
    }

    @Test func aBannerCommentDoesNotSwallowThePack() throws {
        let f = try PackFixture()
        defer { f.remove() }
        // La bannière `//****` de SVE : une regex de bloc y verrait une
        // ouverture `/*` et mangerait le fichier (mesure D0).
        try f.write("content.json", """
        //**************************
        // [CP] Pack
        {
            "ConfigSchema": {
                "Style": { "Default": "Red" }
            },
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "A_Fig": { "Name": "Fig", "Texture": "Mods/A/{{Style}}", "SpriteIndex": 0 } }
                }
            ]
        }
        """)
        #expect(f.read(modId: "A").objects["A_Fig"]?.texture == "Mods/A/Red")
    }

    @Test func aPathOutsideThePackIsIgnored() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Changes": [
                { "Action": "Include", "FromFile": "../other/content.json" },
                { "Action": "Load", "Target": "Mods/A/X", "FromFile": "../x.png" }
            ]
        }
        """#)
        // Les deux fichiers existent, hors du pack : jamais lus.
        try f.writeOutside("other/content.json", #"{"Changes": [{"Action": "EditData", "Target": "Data/Objects", "Entries": {"A_Sneaky": {"Name": "Sneaky", "SpriteIndex": 0}}}]}"#)
        try f.writeOutside("x.png", "png")
        let result = f.read(modId: "A")
        #expect(result.objects.isEmpty)
        #expect(result.bigCraftables.isEmpty)
        #expect(result.textures.isEmpty)
    }

    @Test func displayNameFromI18n() throws {
        let content = #"""
        {
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "A_Fig": { "Name": "Fig", "DisplayName": "{{i18n:fig.name}}", "SpriteIndex": 0 } }
                }
            ]
        }
        """#
        do {
            let f = try PackFixture(); defer { f.remove() }
            try f.write("content.json", content)
            try f.write("i18n/fr.json", #"{"fig.name": "Figue"}"#)
            #expect(f.read(modId: "A").objects["A_Fig"]?.displayName == "Figue")
        }
        do { // sans fr.json : default.json
            let f = try PackFixture(); defer { f.remove() }
            try f.write("content.json", content)
            try f.write("i18n/default.json", #"{"fig.name": "Fig default"}"#)
            #expect(f.read(modId: "A").objects["A_Fig"]?.displayName == "Fig default")
        }
        do { // sans i18n : Name
            let f = try PackFixture(); defer { f.remove() }
            try f.write("content.json", content)
            #expect(f.read(modId: "A").objects["A_Fig"]?.displayName == "Fig")
        }
    }

    @Test func bigCraftablesHaveTheirCategory() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/BigCraftables",
                    "Entries": { "A_Chest": { "Name": "Chest", "Texture": "Mods/A/BC", "SpriteIndex": 5 } }
                },
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "A_Fig": { "Name": "Fig", "Category": -8, "SpriteIndex": 0 } }
                }
            ]
        }
        """#)
        let result = f.read(modId: "A")
        #expect(result.bigCraftables["A_Chest"]?.category == GameCatalog.bigCraftableCategory)
        #expect(result.bigCraftables["A_Chest"]?.spriteIndex == 5)
        #expect(result.objects["A_Chest"] == nil) // un gros objet n'est pas un objet
        #expect(result.objects["A_Fig"]?.category == -8)
    }

    @Test func absorbKeepsTheFirst() throws {
        let first = try PackFixture()
        let second = try PackFixture()
        defer { first.remove() }
        defer { second.remove() }
        try first.write("content.json", #"""
        {
            "Changes": [
                { "Action": "Load", "Target": "Mods/A/Objects", "FromFile": "assets/sheet.png" },
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "A_Fig": { "Name": "Fig", "Texture": "Mods/A/Objects", "SpriteIndex": 1 } }
                }
            ]
        }
        """#)
        let a = try first.write("assets/sheet.png", "a")
        try second.write("content.json", #"""
        {
            "Changes": [
                { "Action": "Load", "Target": "Mods/A/Objects", "FromFile": "assets/sheet.png" },
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": {
                        "A_Fig": { "Name": "Fig", "Texture": "Mods/A/Objects", "SpriteIndex": 2 },
                        "B_Plum": { "Name": "Plum", "Texture": "Mods/A/Objects", "SpriteIndex": 7 }
                    }
                }
            ]
        }
        """#)
        try second.write("assets/sheet.png", "b")
        var result = first.read(modId: "A")
        result.absorb(second.read(modId: "A"))
        // Seule la clé absente entre : A_Fig et la texture du premier restent.
        #expect(result.objects["A_Fig"]?.spriteIndex == 1)
        #expect(result.objects["B_Plum"]?.spriteIndex == 7)
        #expect(result.textures[ContentPatcherObjects.assetKey("Mods/A/Objects")] == Self.location(a))
    }

    /// Le plan D1 : clés de `Changes` et de leurs champs sans casse (mesuré
    /// sur le parc : 193 `action` minuscules).
    @Test func actionAndFieldKeysAreCaseInsensitive() throws {
        let f = try PackFixture()
        defer { f.remove() }
        try f.write("content.json", #"""
        {
            "changes": [
                {
                    "action": "editdata",
                    "target": "Data/Objects",
                    "entries": { "A_Fig": { "name": "Fig", "texture": "Mods/A/T", "spriteindex": 4 } }
                }
            ]
        }
        """#)
        let result = f.read(modId: "A")
        #expect(result.objects["A_Fig"]?.texture == "Mods/A/T")
        #expect(result.objects["A_Fig"]?.spriteIndex == 4)
    }

    // MARK: - Lecture depuis la liste de mods (B6-D2, suites 2)

    /// Suites 2 — la lecture suit la liste de mods de l'app, pas le disque :
    /// un pack posé mais absent de la liste (le scanner de l'app ne descend
    /// pas sous un mod C#, SMAPI non plus) ne se lit pas.
    @Test func readFollowsTheModList() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writePack("[CP] A", uniqueID: "Author.A", id: "A_Fig", spriteIndex: 1)
        try f.writePack("[CP] B", uniqueID: "Author.B", id: "B_Plum", spriteIndex: 2)
        let result = ContentPatcherObjects.read(mods: [Self.modItem("[CP] A", uniqueId: "Author.A")],
                                                modsRoot: f.mods.path, language: "fr")
        #expect(result.objects["A_Fig"]?.spriteIndex == 1)
        #expect(result.objects["B_Plum"] == nil)
    }

    /// Le contrôle du manifeste reste (B6-D2) : un pack d'un autre framework
    /// (Json Assets) — manifeste présent, `ContentPackFor` ≠ Content Patcher —
    /// est ignoré, comme au balayage disque d'avant.
    @Test func aPackOfAnotherFrameworkIsIgnored() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.write("[JA] Beta/manifest.json", #"{"Name": "Beta", "UniqueID": "Author.Beta", "ContentPackFor": {"UniqueID": "spacechase0.JsonAssets"}}"#)
        try f.write("[JA] Beta/content.json", #"{"Changes": [{"Action": "EditData", "Target": "Data/Objects", "Entries": {"B_Plum": {"Name": "Plum", "SpriteIndex": 0}}}]}"#)
        let result = ContentPatcherObjects.read(mods: [Self.modItem("[JA] Beta", uniqueId: "Author.Beta")],
                                                modsRoot: f.mods.path, language: "fr")
        #expect(result.objects["B_Plum"] == nil)
        #expect(result.isEmpty)
    }

    /// B6-D2 — racines actives d'abord, désactivées ensuite (§4.1 : une
    /// partie garde les objets d'un mod désactivé), à `folderName` croissant
    /// dans chaque groupe : l'actif et le désactivé définissent le même
    /// objet, l'actif gagne (`absorb`) — et le désactivé reste lu, son objet
    /// propre est là. L'ordre du tableau en entrée ne décide de rien.
    @Test func theEnabledCopyWins() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writePack("[CP] X", uniqueID: "Author.X", id: "A_Fig", spriteIndex: 1)
        // Le désactivé (dossier pointé, §4.1) précède l'actif à l'ordre
        // lexicographique : l'ordre actifs-puis-désactivés doit l'emporter.
        try f.write(".[CP] X old/manifest.json", """
        {
            "Name": ".[CP] X old",
            "UniqueID": "Author.Old",
            "ContentPackFor": { "UniqueID": "Pathoschild.ContentPatcher" }
        }
        """)
        try f.write(".[CP] X old/content.json", """
        {
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": {
                        "A_Fig": { "Name": "Fig", "SpriteIndex": 2 },
                        "D_Only": { "Name": "Only", "SpriteIndex": 2 }
                    }
                }
            ]
        }
        """)
        let mods = [Self.modItem("[CP] X old", uniqueId: "Author.Old", enabled: false),
                    Self.modItem("[CP] X", uniqueId: "Author.X")]
        let result = ContentPatcherObjects.read(mods: mods, modsRoot: f.mods.path, language: "fr")
        #expect(result.objects["A_Fig"]?.spriteIndex == 1)
        #expect(result.objects["D_Only"]?.spriteIndex == 2)  // le désactivé est lu aussi
    }

    /// Suites 2 — un groupe SVE : la racine n'a pas de manifeste propre, son
    /// composant `[CP]` en porte un ; le pack du composant se lit avec
    /// **son** `UniqueID` — le jeton `{{ModId}}` de ses patches vaut celui
    /// du composant, pas celui d'un voisin.
    @Test func aComponentPackUsesItsOwnUniqueId() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.write("SVE/[CP] Comp/manifest.json", """
        {
            "Name": "[CP] Comp",
            "UniqueID": "FlashShifter.Comp",
            "ContentPackFor": { "UniqueID": "Pathoschild.ContentPatcher" }
        }
        """)
        try f.write("SVE/[CP] Comp/content.json", """
        {
            "Changes": [
                {
                    "Action": "EditData",
                    "Target": "Data/Objects",
                    "Entries": { "{{ModId}}_Fig": { "Name": "Fig", "SpriteIndex": 1 } }
                }
            ]
        }
        """)
        let comp = Self.modItem("SVE/[CP] Comp", uniqueId: "FlashShifter.Comp")
        let group = Self.modItem("SVE", uniqueId: "", children: [comp])
        let result = ContentPatcherObjects.read(mods: [group], modsRoot: f.mods.path, language: "fr")
        #expect(result.objects["FlashShifter.Comp_Fig"]?.spriteIndex == 1)
    }

    /// Dossier `Mods` absent ou illisible : aucun objet, aucune erreur — la
    /// liste peut mentionner des mods que le disque n'a plus.
    @Test func aMissingModsRootIsEmpty() {
        let nowhere = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).path
        let result = ContentPatcherObjects.read(mods: [Self.modItem("[CP] X", uniqueId: "Author.X")],
                                                modsRoot: nowhere, language: "fr")
        #expect(result.objects.isEmpty)
        #expect(result.bigCraftables.isEmpty)
        #expect(result.textures.isEmpty)
    }

    /// Revue B6-D — le contrôle de confinement extrait de `readPack` : la
    /// racine se donne avec ou sans barre finale, la racine elle-même n'est
    /// pas « dans » la racine, et `/a/bc` n'est pas dans `/a/b`.
    @Test func insideAcceptsARootWithATrailingSlash() {
        #expect(ContentPatcherObjects.isInside("/a/b/c.json", root: "/a/b/"))
        #expect(!ContentPatcherObjects.isInside("/a/bc/d.json", root: "/a/b"))
        #expect(!ContentPatcherObjects.isInside("/a/b", root: "/a/b"))
    }

    // MARK: - Mémoire du processus (B6-D2b, suites 2)

    /// B6-D2b — un second `cachedRead` de la même liste ne relit pas : le
    /// fichier inclus changé **dans** le pack ne touche ni sa liste ni son
    /// `content.json` — la signature ne bouge pas, le résultat gardé revient,
    /// preuve qu'on n'a pas relu.
    @Test func cachedReadReusesAnUnchangedList() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writeIncludePack("[CP] X", uniqueID: "Author.X", id: "X_Fig", spriteIndex: 1)
        let mods = [Self.modItem("[CP] X", uniqueId: "Author.X")]
        let first = ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
        #expect(first.objects["X_Fig"]?.spriteIndex == 1)
        try f.includedPatch("[CP] X", id: "X_Fig", spriteIndex: 9)
        let second = ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
        #expect(second.objects["X_Fig"]?.spriteIndex == 1)  // gardé, pas relu
    }

    /// B6-D2b — le toggle d'un mod (préfixe point, §4.1) renomme le dossier
    /// physique sans toucher au `content.json` : le `folderName` logique et
    /// la date ne bougent pas, seul `isEnabled` de la racine change — et
    /// suffit à forcer la relecture (le contenu neuf de l'inclusion le
    /// prouve : le toggle seul serait indistinguable, la copie désactivée
    /// se lit aussi).
    @Test func cachedRereadsAfterAToggle() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writeIncludePack("[CP] X", uniqueID: "Author.X", id: "X_Fig", spriteIndex: 1)
        let enabled = Self.modItem("[CP] X", uniqueId: "Author.X")
        #expect(ContentPatcherObjects.cachedRead(mods: [enabled], modsRoot: f.mods.path, language: "fr")
            .objects["X_Fig"]?.spriteIndex == 1)
        try FileManager.default.moveItem(at: f.mods.appendingPathComponent("[CP] X"),
                                         to: f.mods.appendingPathComponent(".[CP] X"))
        try f.includedPatch(".[CP] X", id: "X_Fig", spriteIndex: 9)
        let disabled = Self.modItem("[CP] X", uniqueId: "Author.X", enabled: false)
        #expect(ContentPatcherObjects.cachedRead(mods: [disabled], modsRoot: f.mods.path, language: "fr")
            .objects["X_Fig"]?.spriteIndex == 9)
    }

    /// B6-D2b — la date de modification du `content.json` fait partie de la
    /// signature : le réécrire force la relecture.
    @Test func cachedReadRereadsAfterAContentJsonEdit() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writeIncludePack("[CP] X", uniqueID: "Author.X", id: "X_Fig", spriteIndex: 1)
        let mods = [Self.modItem("[CP] X", uniqueId: "Author.X")]
        #expect(ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
            .objects["X_Fig"]?.spriteIndex == 1)
        try f.writePack("[CP] X", uniqueID: "Author.X", id: "X_Fig", spriteIndex: 9)
        // Date posée à la main : deux écritures rapprochées peuvent garder
        // la même date selon le système de fichiers.
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSinceNow: 120)],
                                              ofItemAtPath: f.mods.appendingPathComponent("[CP] X/content.json").path)
        #expect(ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
            .objects["X_Fig"]?.spriteIndex == 9)
    }

    // MARK: - Cache par pack, gardé sur disque

    /// Un fichier `Include` réécrit (date neuve) relit le pack, même sans changement de
    /// `content.json` ni de version.
    @Test func anEditedIncludedFileIsReread() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writeIncludePack("[CP] X", uniqueID: "Author.X", id: "X_Fig", spriteIndex: 1)
        let mods = [Self.modItem("[CP] X", uniqueId: "Author.X")]
        #expect(ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
            .objects["X_Fig"]?.spriteIndex == 1)
        try f.includedPatch("[CP] X", id: "X_Fig", spriteIndex: 9, touch: true)
        #expect(ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
            .objects["X_Fig"]?.spriteIndex == 9)
    }

    /// Une mise à jour de mod ne relit que ce mod : les deux inclusions changent (invisibles à
    /// l'état des dossiers), seule la version de Y monte — Y est relu, X rendu tel que gardé.
    @Test func onlyTheModWhoseVersionChangedIsReread() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writeIncludePack("[CP] X", uniqueID: "Author.X", id: "X_Fig", spriteIndex: 1)
        try f.writeIncludePack("[CP] Y", uniqueID: "Author.Y", id: "Y_Fig", spriteIndex: 1)
        let x = Self.modItem("[CP] X", uniqueId: "Author.X", version: "1.0.0")
        let first = ContentPatcherObjects.cachedRead(mods: [x, Self.modItem("[CP] Y", uniqueId: "Author.Y", version: "1.0.0")],
                                                     modsRoot: f.mods.path, language: "fr")
        #expect(first.objects["Y_Fig"]?.spriteIndex == 1)
        try f.includedPatch("[CP] X", id: "X_Fig", spriteIndex: 9)
        try f.includedPatch("[CP] Y", id: "Y_Fig", spriteIndex: 9)
        let second = ContentPatcherObjects.cachedRead(mods: [x, Self.modItem("[CP] Y", uniqueId: "Author.Y", version: "1.1.0")],
                                                      modsRoot: f.mods.path, language: "fr")
        #expect(second.objects["X_Fig"]?.spriteIndex == 1)  // gardé
        #expect(second.objects["Y_Fig"]?.spriteIndex == 9)  // relu
    }

    /// Le cache disque se reprend : une entrée posée d'avance avec l'état exact du pack est
    /// rendue telle quelle (le pack dit 1, l'entrée dit 42) — preuve qu'il n'a pas été relu.
    /// Puis la lecture d'un pack changé réécrit le fichier.
    @Test func theDiskCacheIsReadBackAndRewritten() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writeIncludePack("[CP] X", uniqueID: "Author.X", id: "X_Fig", spriteIndex: 1)
        let root = Self.modItem("[CP] X", uniqueId: "Author.X", version: "2.0.0")
        let dir = try #require(ContentPatcherPacks.packDirectories(of: root, modsRoot: f.mods.path).first)
        var planted = ContentPatcherObjects()
        planted.objects["X_Fig"] = GameCatalog.Entry(id: "X_Fig", displayName: "Gardé", texture: nil, spriteIndex: 42, category: 0)
        let disk = ModObjectsDiskCache(file: f.mods.deletingLastPathComponent().appendingPathComponent("cache.plist"))
        let key = f.mods.path + "|" + dir.folderName
        disk.store([key: ModPackEntry(stamp: ModPackStamp.of(dir, in: root, language: "fr", included: ["patches/fig.json"]),
                                      objects: planted, included: ["patches/fig.json"])])
        #expect(ContentPatcherObjects.cachedRead(mods: [root], modsRoot: f.mods.path, language: "fr", disk: disk)
            .objects["X_Fig"]?.spriteIndex == 42)
        let updated = Self.modItem("[CP] X", uniqueId: "Author.X", version: "2.1.0")
        #expect(ContentPatcherObjects.cachedRead(mods: [updated], modsRoot: f.mods.path, language: "fr", disk: disk)
            .objects["X_Fig"]?.spriteIndex == 1)
        #expect(disk.load()[key]?.stamp.version == "2.1.0")
    }

    @Test func aDamagedDiskCacheIsIgnored() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        let file = f.mods.deletingLastPathComponent().appendingPathComponent("cache.plist")
        try Data("pas une plist".utf8).write(to: file)
        #expect(ModObjectsDiskCache(file: file).load().isEmpty)
        #expect(ModObjectsDiskCache(file: file.appendingPathExtension("absent")).load().isEmpty)
    }

    /// Suites 2 — la mémoire ne garde que la **dernière** lecture : lire en
    /// anglais évince l'entrée du français. Le retour au français relit —
    /// l'inclusion réécrite entre-temps (invisible à la signature) le
    /// prouve : une mémoire à deux entrées rendrait l'objet d'avant.
    @Test func onlyTheLastReadIsKept() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writeIncludePack("[CP] X", uniqueID: "Author.X", id: "X_Fig", spriteIndex: 1)
        let mods = [Self.modItem("[CP] X", uniqueId: "Author.X")]
        _ = ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
        _ = ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "en")
        try f.includedPatch("[CP] X", id: "X_Fig", spriteIndex: 9)
        #expect(ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
            .objects["X_Fig"]?.spriteIndex == 9)
    }

    /// Revue B6-D (suites 2) — une liste vide (scan de l'app pas encore
    /// fini, dossier illisible) : aucun objet, aucune erreur — et la
    /// mémoire ne se fige pas sur ce vide : le pack se lit juste après, et
    /// l'entrée d'avant survit au vide (elle seule est gardée, jamais lui).
    @Test func anEmptyModListIsNotKept() throws {
        let f = try ModsFixture()
        defer { f.remove() }
        try f.writeIncludePack("[CP] X", uniqueID: "Author.X", id: "X_Fig", spriteIndex: 1)
        let mods = [Self.modItem("[CP] X", uniqueId: "Author.X")]
        let empty = ContentPatcherObjects.cachedRead(mods: [], modsRoot: f.mods.path, language: "fr")
        #expect(empty.isEmpty)
        #expect(ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
            .objects["X_Fig"]?.spriteIndex == 1)
        let again = ContentPatcherObjects.cachedRead(mods: [], modsRoot: f.mods.path, language: "fr")
        #expect(again.isEmpty)
        try f.includedPatch("[CP] X", id: "X_Fig", spriteIndex: 9)
        #expect(ContentPatcherObjects.cachedRead(mods: mods, modsRoot: f.mods.path, language: "fr")
            .objects["X_Fig"]?.spriteIndex == 1)  // l'entrée d'avant tient toujours
    }

    /// Le parc réel : `STARDEW_MODS_DIR` = dossier `Mods` du jeu installé.
    static let mods = ProcessInfo.processInfo.environment["STARDEW_MODS_DIR"]

    @Test(.enabled(if: mods != nil, "STARDEW_MODS_DIR absent — dossier Mods du jeu"))
    func theInstalledParkHasModObjects() throws {
        guard let mods = Self.mods else { return }
        // La liste vient du scanner de l'app (suites 2 : un seul parcours du
        // dossier `Mods`, celui de la liste des mods — plus de balayage
        // dédié aux objets).
        let gameDir = (mods as NSString).deletingLastPathComponent
        let list = ModScanner().scan(gameDir: gameDir, installedModDate: { _ in nil },
                                     onProgress: { _ in }, log: { _ in }).mods
        let started = Date()
        let result = ContentPatcherObjects.cachedRead(mods: list, modsRoot: mods, language: "fr")
        let seconds = Date().timeIntervalSince(started)
        // B6-D2b — le second passage doit venir de la mémoire du processus :
        // quasi immédiat, là où le premier lit le parc entier.
        let again = Date()
        let kept = ContentPatcherObjects.cachedRead(mods: list, modsRoot: mods, language: "fr")
        let keptSeconds = Date().timeIntervalSince(again)
        let count = result.objects.count + result.bigCraftables.count
        // Le message et la sortie portent les deux durées (attendu : une
        // lecture longue puis la mémoire ; au-delà de 15 s pour la première,
        // le compte rendu le signale sans optimiser dans cette tâche).
        print("parc : \(list.count) mods dans la liste, \(count) objets "
              + "(\(result.objects.count) + \(result.bigCraftables.count)), "
              + "\(result.textures.count) textures, lecture \(seconds) s, mémoire \(keptSeconds) s")
        #expect(!list.isEmpty, "le scanner de l'app n'a trouvé aucun mod")
        #expect(kept == result)
        #expect(keptSeconds < 5, "deuxième lecture \(keptSeconds) s — la mémoire ne sert pas")
        #expect(count >= 7_000, "\(count) objets de mods, lecture en \(seconds) s")
        #expect(!result.textures.isEmpty, "aucune texture de pack lue")
    }
}
