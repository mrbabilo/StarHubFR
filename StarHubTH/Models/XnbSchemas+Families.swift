import Foundation

/// Schémas de `Data/Tools`, `Data/Weapons`, `Data/Shirts` et `Data/Pants` (jeu 1.6),
/// relevés sur `StardewValley.GameData.dll` : membres dans l'ordre du
/// `ReflectiveReader` (ici des champs seulement : ordre de déclaration), les
/// membres `Optional` écrits quand même — voir `schemas.md` de l'analyse.
/// `Data/hats`, `Data/Boots` et `Data/Furniture` sont des textes `a/b/c` lus
/// comme `Dictionary<string, string>`.
extension XnbSchema {
    /// `Data/Tools` : `Dictionary<string, ToolData>`.
    public static let tools = XnbSchema.dictionary(key: .string, value: toolData)
    /// `Data/Weapons` : `Dictionary<string, WeaponData>`.
    public static let weapons = XnbSchema.dictionary(key: .string, value: weaponData)
    /// `Data/Shirts` : `Dictionary<string, ShirtData>`.
    public static let shirts = XnbSchema.dictionary(key: .string, value: shirtData)
    /// `Data/Pants` : `Dictionary<string, PantsData>`.
    public static let pants = XnbSchema.dictionary(key: .string, value: pantsData)

    static let toolData = XnbSchema.object(name: "StardewValley.GameData.Tools.ToolData", members: [
        ("ClassName", .string),
        ("Name", .string),
        ("AttachmentSlots", .int),
        ("SalePrice", .int),
        ("DisplayName", .string),
        ("Description", .string),
        ("Texture", .string),
        ("SpriteIndex", .int),
        ("MenuSpriteIndex", .int),
        ("UpgradeLevel", .int),
        ("ConventionalUpgradeFrom", .string),
        ("UpgradeFrom", .list(toolUpgradeData)),
        ("CanBeLostOnDeath", .bool),
        ("SetProperties", stringMap),
        ("ModData", stringMap),
        ("CustomFields", stringMap),
    ])

    static let toolUpgradeData = XnbSchema.object(name: "StardewValley.GameData.Tools.ToolUpgradeData", members: [
        ("Condition", .string),
        ("Price", .int),
        ("RequireToolId", .string),
        ("TradeItemId", .string),
        ("TradeItemAmount", .int),
    ])

    static let weaponData = XnbSchema.object(name: "StardewValley.GameData.Weapons.WeaponData", members: [
        ("Name", .string),
        ("DisplayName", .string),
        ("Description", .string),
        ("MinDamage", .int),
        ("MaxDamage", .int),
        ("Knockback", .float),
        ("Speed", .int),
        ("Precision", .int),
        ("Defense", .int),
        ("Type", .int),
        ("MineBaseLevel", .int),
        ("MineMinLevel", .int),
        ("AreaOfEffect", .int),
        ("CritChance", .float),
        ("CritMultiplier", .float),
        ("CanBeLostOnDeath", .bool),
        ("Texture", .string),
        ("SpriteIndex", .int),
        ("Projectiles", .list(weaponProjectile)),
        ("CustomFields", stringMap),
    ])

    static let weaponProjectile = XnbSchema.object(name: "StardewValley.GameData.Weapons.WeaponProjectile", members: [
        ("Id", .string),
        ("Damage", .int),
        ("Explodes", .bool),
        ("Bounces", .int),
        ("MaxDistance", .int),
        ("Velocity", .int),
        ("RotationVelocity", .int),
        ("TailLength", .int),
        ("FireSound", .string),
        ("BounceSound", .string),
        ("CollisionSound", .string),
        ("MinAngleOffset", .float),
        ("MaxAngleOffset", .float),
        ("SpriteIndex", .int),
        ("Item", .object(name: "StardewValley.GameData.GenericSpawnItemData", members: genericSpawnItemDataMembers)),
    ])

    static let shirtData = XnbSchema.object(name: "StardewValley.GameData.Shirts.ShirtData", members: [
        ("Name", .string),
        ("DisplayName", .string),
        ("Description", .string),
        ("Price", .int),
        ("Texture", .string),
        ("SpriteIndex", .int),
        ("DefaultColor", .string),
        ("CanBeDyed", .bool),
        ("IsPrismatic", .bool),
        ("HasSleeves", .bool),
        ("CanChooseDuringCharacterCustomization", .bool),
        ("CustomFields", stringMap),
    ])

    static let pantsData = XnbSchema.object(name: "StardewValley.GameData.Pants.PantsData", members: [
        ("Name", .string),
        ("DisplayName", .string),
        ("Description", .string),
        ("Price", .int),
        ("Texture", .string),
        ("SpriteIndex", .int),
        ("DefaultColor", .string),
        ("CanBeDyed", .bool),
        ("IsPrismatic", .bool),
        ("CanChooseDuringCharacterCustomization", .bool),
        ("CustomFields", stringMap),
    ])
}
