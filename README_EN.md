> [!IMPORTANT]
> This fork adds French language support and a French-touch UX/UI. See the [French README](README.md).
>
> Original project: [StarHubTH](https://github.com/AppleBoiy/StarHubTH) by **AppleBoiy** — which offers a **Thai** version.

<p align="center">
  <img src="assets/nexus_banner_final.png" alt="StarHubFR Banner">
</p>

<p align="center">
  <a href="https://swift.org"><img src="https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white" alt="Swift"></a>
  <a href="https://developer.apple.com/xcode/swiftui/"><img src="https://img.shields.io/badge/SwiftUI-0288D1?logo=swift&logoColor=white" alt="SwiftUI"></a>
  <a href="https://www.python.org"><img src="https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white" alt="Python"></a>
  <a href="#"><img src="https://img.shields.io/badge/Platform-macOS%2014%2B-000000?logo=apple&logoColor=white" alt="macOS"></a>
  <a href="https://github.com/mrbabilo/StarHubFR/releases/latest"><img src="https://img.shields.io/github/v/release/mrbabilo/StarHubFR?label=Version&color=2ea44f" alt="Version"></a>
  <a href="https://www.stardewvalley.net"><img src="https://img.shields.io/badge/Stardew%20Valley-1.6-5BA04E" alt="Stardew Valley 1.6"></a>
  <a href="https://smapi.io"><img src="https://img.shields.io/badge/SMAPI-4.x-6A5ACD" alt="SMAPI 4.x"></a>
  <a href="#"><img src="https://img.shields.io/badge/Languages-FR%20%7C%20EN-0055A4" alt="Languages FR and EN"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-yellow" alt="MIT License"></a>
  <a href="https://github.com/mrbabilo/StarHubFR/actions/workflows/ci.yml"><img src="https://github.com/mrbabilo/StarHubFR/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
</p>

**StarHubFR is a native macOS mod manager for Stardew Valley, in French and English.**
Install, organise and troubleshoot your mods without opening Finder or a terminal, even with several hundred mods.

The **[user guide](GUIDE_EN.md)** walks through first launch and everyday use: installing, pausing, profiles, updates, troubleshooting, shortcuts, performance, translation, recovering replaced files and uninstalling cleanly.

## Why StarHubFR

*   🇫🇷 **French throughout** — interface, errors and diagnostics, with an instant switch to English.
*   🩺 **It tells you what's wrong** — it reads the SMAPI log for you and says what to do, in plain words.
*   ✍️ **Translate mods inside the app** — a key-by-key editor writes the `fr.json` without breaking the game's markers.
*   🍎 **Truly native** — Swift and SwiftUI, no web layer, usable with VoiceOver.
*   🧩 **Built for large collections** — designed and tested on installs of several hundred mods (SVE and friends).
*   🧭 **Find new mods without leaving the app** — trending, recently updated and a French selection, checked against what you already have.

<p align="center">
  <img src="assets/banners/features_banner.png" alt="Key Features" width="300">
</p>

### 🩺 SMAPI diagnostics

When the game crashes or a mod refuses to load, StarHubFR turns the SMAPI log into a readable diagnosis.

*   **Advice, not jargon** — "install this dependency", "this mod is installed twice", "this mod doesn't support your game version". Each tip carries its button: install the dependency, open the mod's page, go to the culprit search.
*   **Health at a glance** — SMAPI and game versions, mods loaded, skipped or failed with their reason, missing dependencies.
*   **Mods to watch** — those that change the game's code or your saves, those that log the most errors, with what it means for you.
*   **False alarms set aside** — GOG Galaxy, an optional integration missing, an absent companion mod: the message is quoted, a button jumps to its lines, and the mod is no longer blamed for nothing.
*   **A log you can read** — repetitive lines folded, grouping by mod (worst first), a badge when the log predates your session.
*   **Errors tracked version by version** — a mod's page tells you whether its new version behaves worse than the previous one.
*   **Every shortcut and its conflicts** — each key of your active mods, searchable by mod, setting or key; when capturing a key, the config editor says if another mod already uses it. Buttons that replay other mods' keys (Taum's Inventory Hotkeys) don't count as conflicts, and the ones that no longer trigger anything are pointed out.
*   **A plan to untangle shortcuts** — conflicts move to free keys, sorted by family: letters for actions, digits for information, F keys for the rest. Each line can be unchecked, the touched config.json files are backed up before writing, and "Undo the plan" restores them.
*   **Conflicts predicted before you play** — two mods loading the same asset exclusively are flagged, and enabling them (one at a time, in bulk or through a profile) warns you and names the asset.
*   **Find the faulty mod** — when nothing points to a culprit, the app pauses your mods by halves and asks one question per step. About ten tries are enough; everything comes back in one click.
*   **Every line leads somewhere** — a conflict, an overlap or an alert opens the mod's page on the tab that holds the fix.

### ⏱️ Performance

The StarHubFR probe, a small SMAPI mod installed at your request, measures the game while you play. The *Performance* tab compares two moments and tells you what changed.

*   **Load times** — game launch and save loading, compared with the previous state of your collection, with the heaviest mods.
*   **Automatic benchmark** — the app runs several launches on its own, alternating both states, then puts your collection back as it was.
*   **One-click guided measurement** — the probe drives the session (location, night, clean exit) before and after a change, and the app shows the A/B comparison; keep the change or go back to the previous collection, even after an interruption.
*   **Smoothness and memory** — frame time, stutters, process memory and per-mod textures, minute by minute, with what separates two sessions (mods, versions, settings, scene).
*   **No verdict by chance** — a difference only counts beyond the noise measured between your own sessions; otherwise it stays grey.
*   **Guided, reversible diagnostics** — for Stardew Loading Optimizer and Stardropium, the app installs them if needed, turns measurements on for one play session, then restores settings and mods, even after an interruption.
*   **"Environment" card** — the settings Stardew Loading Optimizer actually applied, configurable mods, and the weight and conflicts of each Content Patcher pack.

### 📦 Installing and organising

*   **Drag and drop an archive** (`.zip`, `.7z`, `.rar`) onto the window, from any page — structure detected (single mod or pack), format recognised from its bytes, safety limits (500 MB archive, 2 GB unpacked), conflicts and missing dependencies announced.
*   **Content for another mod lands in the right place** — a file meant for a framework (an *ItemBags* bag, say) goes into its host mod, with the path shown and any existing file backed up first.
*   **Enable without moving files** — one mod, a selection (click, ⌘, ⇧, ⌘A, then Space) or all at once. Mods shipped with SMAPI stay enabled.
*   **Trash a selection** — one batch, restorable at once; the confirmation names the active mods that depend on it. Refused while the game is running.
*   **Profiles** — several sets of mods, one click to switch. Profiles appear in a sortable table (mods, issues, configs, translation); see what a profile would change before activating it. A warning triangle flags a profile half-applied or interrupted: its menu names the problem and offers the fix.
*   **Go back to an earlier state** — every bulk toggle, search or benchmark leaves a snapshot; one click puts your mods back as they were.
*   **Your own groups** — "Group by" your groups or by category: collapsible headers, "Put in group" on a row or a selection, a whole group enabled or paused in one go. A profile describes a state, a group an arrangement.
*   **A list that sorts** — categories inferred from the manifest, filters (configurable, "set aside", uncategorised…), sorting by name, author, endorsements or oldest update; All, Enabled, Disabled, **Problems** and **Updates** scopes.
*   **Nexus endorsements** — each mod's thumb shows its endorsement count and endorses in one click.
*   **"Set aside" mark** — take a mod out of circulation without uninstalling it: greyed out, gathered by a filter, importable into a profile.

### 🔄 Updates and downloads

*   **Checks with no account**, through [smapi.io](https://smapi.io/), from the manifests. A "Stop" button interrupts the check at any time.
*   **If smapi.io goes down** — the app says so and offers to check directly on Nexus: a keyless sort only rechecks the pages that changed, a few dozen requests instead of several thousand.
*   **Mods without a verdict, explained** — the ones neither smapi.io nor Nexus could judge, each with its reason (no Nexus ID, page hidden or removed…). A Nexus ID you entered by hand replaces a broken manifest key.
*   **Each mod says it has an update** — an "↑ version" badge on its row and a banner on its page. Matching uses the manifest ID, never the Nexus ID. Paused mods are listed apart, collapsed.
*   **"I already have it"** — for authors who publish without bumping their manifest version: the row records the version you actually have, then goes away.
*   **Download in the app** — directly with a Premium account, or through the `nxm://` link with a free one. The API key stays in the macOS Keychain.
*   **What an update changes** — config options added or removed, new text to translate, author translations dropped; renamed keys are carried over, never overwritten. The preview also warns when active mods read the internal code of the mod being replaced.

### 🧭 Discover

*   **Three Nexus showcases** — trending, recently updated and a French selection, cached for 24 h.
*   **What you already have shows** — an "Installed" badge and a filter to hide them, with the number hidden.
*   **Categories and search** — 26 categories filtered server-side, name search with the real total.
*   **Quick sheet** — description, version, endorsements, then **Install** (Premium) or **Open on Nexus**.
*   **Never silent** — no key, quota reached or network down, each state says what's happening and offers the action that fixes it.

### 📖 Mod page

*   **Six tabs** — Overview, Health, Dependencies, Translation, History, Manage. The page opens on the one you need: Dependencies for a missing dependency, History for an update.
*   **Compatibility first** — smapi.io's verdict and what the author says about it, in one card.
*   **Health** — a verdict and eight checks (SMAPI blocklist, loading, smapi.io, log, incompatibilities, shortcuts, duplicates, Nexus page), with "not checked" when data is missing.
*   **Dependencies** — "To fix" first (one-click "Enable" or "Install"), then the full tree collapsed by level, plus the mods whose internal code this one reads without declaring them.
*   **Description and changelog** rendered as native text (bold, lists, links, images, spoilers).
*   **Nexus ID and category** editable in place.

### 🌐 French translation

Each mod page has a **Translation** tab that shows the real state of its French and doubles as an editor.

*   **English on the left, French on the right**, key by key; a mod without a `fr.json` gets one on the first save.
*   **A local AI drafts the French** — a model running on your Mac (Ollama, LM Studio), key by key or in batches, marked "To review". Nothing leaves the machine.
*   **The glossary comes from the game** — over a thousand item, character and place names, read from your install and imposed on the model.
*   **The game's markers are protected** — shown in colour, inserted in one click; a save that drops one is refused.
*   **The real completion rate** — 100 % only when every key is done; empty, missing and outdated keys listed separately.
*   **"French Translations" page** — translations published on Nexus for your mods, updates to the ones you have, and "To finish" for translations already started. A wrong result is dismissed with a thumbs-down; a sidebar badge counts what is waiting.
*   **Teamwork** — export a ZIP batch for a translator, merge it back key by key.
*   **Focus mode** — banners and sidebar hidden (Esc to leave).

### ⚙️ Configuration and backups

*   **Config editor** — a searchable tree of typed settings, or raw JSON validated live; dropdowns show the mod's own labels, translated. When a mod describes itself to the in-game menu (GMCM or Modern Config Menu), the editor follows that menu: same names, same sections, same order, the help under each setting, and it remembers them while the mod is paused. API keys and passwords stay masked.
*   **Mod backups** — before every overwrite, plus your `config.json` and `fr.json`, and the files an update took away. Backups, quarantine and recoverable files appear in sortable macOS tables with context menus; configs are grouped by mod or by date and compared before restoring; deleting one moves it to the Mac Trash.
*   **Maintenance** — what StarHubFR takes up on disk, and "Free up space" in one step (keep 1, 3 or 5 backups per mod).
*   **Saves** — details, copy, deletion, and editing money or character stats; with PureBinarySave, your edit is the one the game loads.
*   **What your mods leave in your saves** — counted before pausing a mod; "Enable these mods" brings back the ones a save uses, and "Clean up…" removes data from mods that are gone, after a backup.

### 🎮 Everyday use

*   **A home page that gets to the point** — the counters that matter and **Launch Game** (⌘R), vanilla or through SMAPI; an operation left halfway shows up there with "Put everything back"; it also offers the probe update when the app ships a newer one.
*   **Live logs** — SMAPI and StarHubFR output, filterable by source and level.
*   **The mods the app relies on** — listed in Settings, with their role, state and install link.
*   **Accessible and readable** — VoiceOver names every button, everything is reachable by keyboard, and the mod list tightens when the window is narrow.

<p align="center">
  <img src="assets/banners/screenshots_banner.png" alt="Screenshots" width="300">
</p>

|   |   |
| :---: | :---: |
| <img src="screenshots/1.jpg" width="400"> | <img src="screenshots/2.jpg" width="400"> |
| <img src="screenshots/3.jpg" width="400"> | <img src="screenshots/4.jpg" width="400"> |
| <img src="screenshots/5.jpg" width="400"> | <img src="screenshots/6.jpg" width="400"> |
| <img src="screenshots/7.jpg" width="400"> | <img src="screenshots/8.jpg" width="400"> |
| <img src="screenshots/9.jpg" width="400"> | <img src="screenshots/10.jpg" width="400"> |
| <img src="screenshots/11.jpg" width="400"> | <img src="screenshots/12.jpg" width="400"> |
| <img src="screenshots/13.jpg" width="400"> | <img src="screenshots/14.jpg" width="400"> |
| <img src="screenshots/15.jpg" width="400"> | <img src="screenshots/16.jpg" width="400"> |
| <img src="screenshots/17.jpg" width="400"> | <img src="screenshots/18.jpg" width="400"> |
| <img src="screenshots/19.jpg" width="400"> | <img src="screenshots/20.jpg" width="400"> |
| <img src="screenshots/21.jpg" width="400"> | <img src="screenshots/22.jpg" width="400"> |
| <img src="screenshots/23.jpg" width="400"> | <img src="screenshots/24.jpg" width="400"> |
| <img src="screenshots/25.jpg" width="400"> | <img src="screenshots/26.jpg" width="400"> |
| <img src="screenshots/27.jpg" width="400"> | <img src="screenshots/28.jpg" width="400"> |
| <img src="screenshots/29.jpg" width="400"> | <img src="screenshots/30.jpg" width="400"> |
| <img src="screenshots/31.jpg" width="400"> |  |

<p align="center">
  <img src="assets/banners/install_banner.png" alt="Installation" width="300">
</p>

### Requirements

*   macOS 14 (Sonoma) or later.
*   Stardew Valley installed on macOS (Steam or GOG).
*   [SMAPI](https://smapi.io/) to play with mods; the app can install it.

### Install

1. Download the latest version from the [Releases](../../releases) page.
2. Unzip it and drag `StarHubFR.app` into Applications.
3. On first launch macOS may block the app, which isn't notarised: open **System Settings › Privacy & Security**, then **Open Anyway**. If macOS still refuses, or says the app is "damaged", remove the quarantine with Sentinel (below).
4. The app looks for the game; if it isn't found, point to the game application itself (`Stardew Valley.app`): the `Mods/` folder is found from there.

To move to a new version, quit the app completely (⌘Q) before replacing the bundle.

To check the archive, also download `SHA256SUMS` from the same release, then, in the folder holding both files: `shasum -a 256 -c SHA256SUMS` should answer `OK`.

The app is signed with a certificate of its own ("StarHubFR Signature"). It doesn't replace notarisation and isn't enough for the Keychain: after each update, macOS asks again for access to the Nexus and DeepL keys, once per key — answer "Always Allow" (your login password is required). Only an Apple Developer certificate would remove this prompt.

#### Removing the quarantine with Sentinel

macOS puts every downloaded app in "quarantine" and refuses to open the ones Apple hasn't notarised, which is the case for StarHubFR. [**Sentinel**](https://itsalin.com/appInfo/?id=sentinel) ([GitHub](https://github.com/alienator88/Sentinel)), by Alin Lupascu, removes that flag in one gesture.

1. Install Sentinel (macOS 13 or later):
   - with [Homebrew](https://brew.sh): `brew install --cask alienator88-sentinel`;
   - or from the [Sentinel Releases](https://github.com/alienator88/Sentinel/releases) page, then drag `Sentinel.app` into **Applications** and run it from there.
2. Drag `StarHubFR.app` (already in **Applications**) onto the left zone, **Allow unsigned app to launch**. With Sentinel's Finder extension, right-clicking the app does the same. Leave the right zone (*Sign app with*) and the Gatekeeper switch as they are.
3. Open StarHubFR as usual.

<p align="center">
  <img src="https://github.com/user-attachments/assets/3cc90bd1-7d9d-43ed-8a0f-7105d72d5eab" alt="Sentinel window: on the left, the “Allow unsigned app to launch” zone where StarHubFR.app is dropped" width="420">
  <br><sub>Screenshot: <a href="https://github.com/alienator88/Sentinel">Sentinel repository</a>, Alin Lupascu.</sub>
</p>

Repeat after every new StarHubFR version: the quarantine comes back with each download. Only unquarantine an app that came from this repository's [Releases](../../releases) page. Sentinel can also turn Gatekeeper off for the whole Mac: that is **not** needed here, unquarantining this one app is enough.

<p align="center">
  <img src="assets/banners/developers_banner.png" alt="For Developers" width="300">
</p>

The app is written in **Swift** and **SwiftUI**. You need macOS 14 and Xcode 16 (the version the CI uses).

```bash
python3 build_app.py   # compiles, checks conventions and produces StarHubFR.app
open StarHubFR.app
./run_tests.sh         # core tests (Swift Testing)
python3 release.py     # release archive in bundles/
```

There is no Xcode project: `build_app.py` compiles every source, and `Package.swift` only describes the tested core.

The code map is in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) (French). Report a bug from the app: **Help › Report a Bug on GitHub**, or the ladybug at the bottom of the sidebar; the form opens with the versions already filled in. To suggest an idea or open a pull request: [CONTRIBUTING.md](CONTRIBUTING.md#contributing-to-starhubfr). Security flaws are reported privately: [SECURITY.md](SECURITY.md#security-policy).

<p align="center">
  <img src="assets/banners/credits_banner.png" alt="Credits & License" width="300">
</p>

StarHubFR is released under the [MIT License](LICENSE): fork it, change it, improve it. It derives from [StarHubTH](https://github.com/AppleBoiy/StarHubTH) by **AppleBoiy**, who offers a **Thai** version.

### Acknowledgements

StarHubFR builds on the work of many projects. The full list — APIs queried, files read, code reused, and the state of each — is kept up to date in [`docs/SOURCES.md`](docs/SOURCES.md).

**Contributions**

*   [**JordanQD**](https://github.com/JordanQD) — the move to native macOS controls: sortable tables for profiles, backups, quarantine and recoverable files (#10), grouped forms for the config editor and the save editor (#11), drawn from the [StarHub](https://github.com/JordanQD/StarHub) fork (MIT).

**The game**

*   [**Stardew Valley**](https://www.stardewvalley.net) by **ConcernedApe** — the game, whose official translations (the editor's glossary) and your controls (shortcut conflicts) the app reads from your install.

**SMAPI and diagnostics**

*   [**SMAPI**](https://github.com/pathoschild/SMAPI), [**Content Patcher**](https://github.com/Pathoschild/StardewMods/tree/develop/ContentPatcher), [**StardewXnbHack**](https://github.com/Pathoschild/StardewXnbHack) and the [**compatibility list**](https://github.com/Pathoschild/SmapiCompatibilityList) by **Pathoschild** (MIT) — log and manifest formats checked against the sources, load-time measuring points, pack config schema, reading the game's files, offline verdicts. The built-in installer downloads SMAPI's releases.
*   [**smapi.io**](https://smapi.io/) — the update API that answers for Nexus, CurseForge, ModDrop and GitHub with no key or account, its [log parser](https://smapi.io/log/) and its [blocklist](https://smapi.io/SMAPI.blacklist.json).
*   [**SMAPILogDoctor.py**](https://github.com/ZeroXPatch/Projects-for-Nexus-Mod/blob/main/SMAPILogDoctor.py) by **ZeroXPatch** — the idea of a log diagnosis written for players.

**Nexus Mods**

*   [**Nexus Mods**](https://www.nexusmods.com/stardewvalley) — API v1 for mod pages and downloads, GraphQL API v2 (undocumented, mapped by introspection) for discovery, search and keyless sorting. Thank you for keeping it open.
*   [**Nexus Mods App**](https://nexus-mods.github.io/NexusMods.App/developers/), [**node-nexus-api**](https://github.com/Nexus-Mods/node-nexus-api) and [**Vortex**](https://github.com/Nexus-Mods/Vortex) — the `nxm://` protocol, response shapes, mod manager conventions.

**Translation**

*   [**lzxd**](https://codeberg.org/Lonami/lzxd) by **Lonami** (MIT / Apache-2.0) — ported to Swift to read the game's official translations; [**libmspack**](https://github.com/kyz/libmspack) by **Stuart Caie** (LGPL-2.1) as a reference, with no code reused.
*   [**stardew-i18n-translator**](https://github.com/Nana1873/stardew-i18n-translator) by **Nana1873** (GPL-3.0) — the design model for our editor, down to marker protection. No code reused.
*   [**Transtar**](https://github.com/wanniwa/transtar) by **wanniwa**, [**Internationalization**](https://www.nexusmods.com/stardewvalley/mods/21317) by **bcmpinc** and [**ModTRANS**](https://www.nexusmods.com/stardewvalley/mods/53388) — other approaches to translating mods, studied for ours.
*   [**Ollama**](https://ollama.com) (MIT) and [**LM Studio**](https://lmstudio.ai) — the local AI servers the app detects, without bundling them; [**Qwen2.5**](https://ollama.com/library/qwen2.5) by the **Qwen team** (Apache-2.0), the recommended model; [**DeepL**](https://www.deepl.com/pro-api), an optional fallback with your own key.

**Configuration and saves**

*   [**Generic Mod Config Menu**](https://www.nexusmods.com/stardewvalley/mods/5098) by **spacechase0** and [**Modern Config Menu**](https://www.nexusmods.com/stardewvalley/mods/49437) by **palmhacker13** — what mods declare about their settings, and the probe's in-game menu.
*   [**stardew-save-editor**](https://github.com/colecrouter/stardew-save-editor) by **colecrouter** — the reference for reading and editing saves.
*   **Newtonsoft.Json** (MIT), as shipped with the game and run under Mono — the oracle for what SMAPI really accepts as JSON.

**Performance**

*   [**Profiler**](https://github.com/SinZ163/StardewMods/tree/main/Profiler) by **SinZ** (MIT) — frame timers and garbage-collector pause reading reused by the probe; its viewer [Stardew Utilities](https://stardew.361zn.is) guided how we read load times.
*   [**FastLoads**](https://www.nexusmods.com/stardewvalley/mods/19454) by **spajus**, [**Stardew Loading Optimizer**](https://www.nexusmods.com/stardewvalley/mods/50153) by **neoiw**, [**Stardropium**](https://www.nexusmods.com/stardewvalley/mods/52803) by **Arshia1381**, [**UltraSmooth**](https://www.nexusmods.com/stardewvalley/mods/50971) by **palmhacker13**, [**SDV-Radiance**](https://www.nexusmods.com/stardewvalley/mods/49397) by **PHUICMT** and [**StardewOptimizer**](https://www.nexusmods.com/stardewvalley/mods/53663) by **baiyu** — decompiled and studied to learn what they change in the game, and so what our measurements must see.

**Tools**

*   [**ILSpy**](https://github.com/icsharpcode/ILSpy) (MIT) — decompiling mods to audit their changes.
*   [**dnfile**](https://github.com/malwarefrank/dnfile) (MIT) — the Python oracle for our .NET metadata reader.
*   [**7-Zip**](https://www.7-zip.org), [**The Unarchiver**](https://theunarchiver.com) (`unar`) and **unrar** — used, when installed, to open `.7z` and `.rar` archives.
*   [**Sentinel**](https://github.com/alienator88/Sentinel) by **Alin Lupascu** (Apache-2.0 with Commons Clause) — the quarantine removal we recommend to install the app, which isn't notarised; the screenshot in the install procedure comes from its repository.

**Inspiration**

*   [**Stardrop**](https://github.com/Floogen/Stardrop) by **Floogen** and its macOS port [**Stardrop – Native MacOS**](https://www.nexusmods.com/stardewvalley/mods/53356) by **kautsaralbaa** — live update checks, notes, per-profile configs.
*   [**JuniGrid**](https://www.nexusmods.com/stardewvalley/mods/53227) by **MLD210** and [**StarModsManager**](https://github.com/Arborsm/StarModsManager) by **Arborsm** and [**Morning Dew**](https://www.nexusmods.com/stardewvalley/mods/53612) by **Nesryn Rose Juincy** — other managers, read for their ideas as much as their pitfalls.
*   [**Keybind Radar**](https://www.nexusmods.com/stardewvalley/mods/52710) by **Wooa** and [**hotkey hub**](https://www.nexusmods.com/stardewvalley/mods/53820) by **tangsuanz** — two in-game takes on mod shortcuts, which shaped the conflict signal at key capture and the shortcut plan; [**Keybind Sheet**](https://www.nexusmods.com/stardewvalley/mods/54867) by **bao7221**, [**MLD's Keybind**](https://www.nexusmods.com/stardewvalley/mods/54946) by **MLD210** and [**Taum's Inventory Hotkeys**](https://www.nexusmods.com/stardewvalley/mods/54533) by **Taum**, read for replayed keys and masked API keys.
*   [**SaveSaver**](https://www.nexusmods.com/stardewvalley/mods/52709) by **Sky** — it guided the cleanup of data mods leave in your saves.
