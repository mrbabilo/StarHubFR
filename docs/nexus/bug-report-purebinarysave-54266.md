# Draft — bug report for PureBinarySave (Nexus 54266)

Not posted, and no longer needed: PureBinarySave 1.0.8 (changelog read on 2026-11-03) fixes bedtime saves "on some setups (such as profiles without SpaceCore installed or on macOS)".

---

**Title:** Without SpaceCore, the .bin is never rewritten at bedtime — every load goes back to the day of the first migration

**Version:** PureBinarySave 1.0.7 · SMAPI 4.x · Stardew Valley 1.6.15 · macOS on Apple Silicon · SpaceCore **not** installed in that profile (about 25–35 mods)

**What happens**

1. Load an existing XML save. PureBinarySave logs `[Auto-Migrate SUCCESS] Successfully migrated '<save>' to PureBinarySave!` and writes `<save>.bin`.
2. Play a day and sleep. The game writes a normal, complete vanilla XML (the main file grows), but `<save>.bin` is not updated.
3. Quit and load the save again: the game loads the state of step 1. This repeats on every load, so a new farm always comes back to day 1.
4. Running `pbs_revert_all` (or the "Revert All Saves" option) then rebuilds the XML from that old `.bin` and deletes the `.bin`, so the progress made since the migration is lost for good.

Measured on two saves (loaded three times each): the loaded date stayed on the migration day while the XML file kept growing (5.88 MB → 6.30 MB).

**What I think is going on** (read from the mod's behaviour, not certain)

- At bedtime the `.bin` is only written by the hook on SpaceCore's serialization proxy, or, when SpaceCore is absent, by the hook on `StardewValley.SaveSerialization.SaveSerializer.Serialize`.
- That method is generic (`Serialize<T>(XmlWriter, T)`). Patching the `Serialize<SaveGame>` instantiation does not seem to be enough: with reference-type arguments the runtime runs the shared generic code, and the hook never fires. Over five bedtime saves, the hook was never reached.
- The loader then always prefers `<save>.bin` when it exists, and the auto-heal only rebuilds the XML when the `.bin` is *newer*. A `.bin` that is *older* than the XML is used silently.

I could not test the same thing with SpaceCore installed, nor on Windows, so I don't know whether the platform plays a part.

**Suggestions**

- Hook the save through something that is not a generic instantiation, for example a transpiler on the `getSaveEnumerator` state machine, the way SpaceCore does.
- When the XML is newer than the `.bin` (by more than a few seconds), load the XML, or at least log a warning, instead of loading the `.bin`.
- In `pbs_revert` / `pbs_revert_all`, don't rebuild the XML from a `.bin` that is older than the XML.

Thanks for the mod and for the A/B mode, it made this easy to narrow down.
