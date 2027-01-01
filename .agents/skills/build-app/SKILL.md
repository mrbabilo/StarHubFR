---
name: build-app
description: Use when building or verifying a Swift change in StarHubFR — knows the split build gate (build_app.py vs swift build), the broken `swift test`, and how to verify logic without the GUI.
---

# Builder & vérifier StarHubFR

Le build est scindé. **Choisir le bon gate selon le fichier touché.**

## 1. Quel système couvre mon fichier ?

- **Core** (dans `Package.swift`) : `ModItem`, `ModConfigBackup(Manager)`,
  `ModInstallBackup(Manager)`, `SaveManager`, `DictionaryExtensions`, `ZipModInfo`,
  `Models/InventoryItem`, `L10n`. → validables par `swift build` / `./run_tests.sh`.
- **Tout le reste** (UI `Views/*`, `StarHubTHViewModel`, `SmapiInstaller`,
  `NexusUpdateChecker`, …) : compilé **uniquement** par `build_app.py`.
- **Nouveau fichier de `Models/` utilisé par Core** : l'ajouter à la liste
  `sources:` de `StarHubTHCore` dans `Package.swift` (liste écrite à la main).
  `build_app.py` compile sans lui (il prend tous les `.swift`) ; `swift test`
  échoue « cannot find type » après ~18 min de compilation (2026-12-31).

## 2. Builder

```bash
python3 build_app.py            # build réel de l'app (swiftc sur tous les .swift)
                                # régénère aussi compile_commands.json
python3 build_app.py --gen-compile-commands   # rafraîchir l'index LSP seul
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build   # Core seul
```

`python` n'est pas dans le PATH → toujours `python3`. Un build réussi = `[SUCCESS]`.

**Avant chaque commit, même d'un changement Core seul : `python3 build_app.py`.** Lui seul
porte le cliquet des conventions (plafond de 400 lignes par fichier, fichiers verrouillés comme
`L10n.swift`) ; `swift test` vert ne le voit pas (T3 du plan 2 de B6 commitée à 442 lignes).
Fichier au plafond → extension dans un fichier voisin (`Type+Sujet.swift`, à ajouter à
`Package.swift` s'il est Core).

## 3. Tester

```bash
./run_tests.sh    # swift test (Core) avec DEVELOPER_DIR sur Xcode
```

Si `error: no such module 'Testing'` → **limite d'environnement** (Swift Testing
exige Xcode complet, pas seulement les Command Line Tools), **pas une régression**.
Ne pas traiter cet échec comme un bug de code.

- **Durée** : après une édition de Core, la compilation des tests prend 18 à 34 min selon la
  charge. Depuis un agent : en fond, timeout d'au moins 3 600 s, aucune édition pendant la
  compilation. Si le build finit (`Build complete!`) mais que les tests sont coupés, relancer
  seulement l'exécution : `swift test --skip-build --filter …` (quelques secondes).
- **Aides de test** : chaque dossier de `Tests/` est une cible à part ; une suite de
  `SaveManagerTests` ne voit pas les aides de `XnbStringDictionaryReaderTests`
  (`cannot find 'X' in scope`). Recopier la petite aide dans la cible qui l'utilise.

### Vérifier de la logique que `swift test` ne peut pas atteindre

Compiler un harnais Swift autonome dans le scratchpad qui `import` directement le(s)
fichier(s) de production réels (les copier, pas des mocks) + un `main.swift` pilote,
puis exécuter le binaire. **Attention** : un binaire `swiftc` ad-hoc non signé ne
peut **pas** faire de réseau dans le sandbox (timeout) — ce n'est pas un bug du code.

## 4. Après un push

Attendre la fin du run CI (`gh run list --branch main --limit 1`, puis `gh run watch <id>`) avant d'annoncer le travail fini. Un échec se rapporte avec le test fautif (`gh run view <id> --log-failed | grep '✘'`), même s'il semble hors périmètre.

## 5. Règle absolue

**Ne jamais lancer l'app ni prendre de capture d'écran depuis un agent/sous-agent.**
La vérification GUI est déléguée à l'humain ; les agents valident par build réussi.
