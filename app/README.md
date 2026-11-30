# CopyCast living-room app

Flutter desktop app for Windows and Linux. It shows the library and plays the media, and it talks to the daemon in [`core/`](../core/README.md) through the contracts in [`contracts/`](../contracts/README.md).

## Requirements

- Flutter stable (3.50 or later), with Dart included.
- Windows: Visual Studio 2022 with the "Desktop development with C++" workload, and Developer Mode turned on (`start ms-settings:developers`). Developer Mode is needed because Flutter plugins use symbolic links.
- Linux: the packages listed in the Flutter documentation for Linux desktop, plus `libmpv` through `media_kit_libs_linux`.

## Run

```powershell
cd app
flutter pub get
flutter run -d windows
```

## Test

```powershell
cd app
flutter analyze
flutter test
```

## Layout

| Path | Contains |
| --- | --- |
| `lib/main.dart` | Entry point only |
| `lib/app.dart` | Root widget: theme, languages, first screen |
| `lib/theme/` | Theme made for a television (large text, high contrast) |
| `lib/l10n/` | Texts in French and English (`.arb` files, source of truth) |
| `lib/features/<name>/` | One folder per screen or feature |
| `test/` | Widget tests |

Generated files are committed: `lib/l10n/app_localizations*.dart`. Regenerate them after changing an `.arb` file:

```powershell
flutter gen-l10n
```

## Conventions

- Files have at most 300 lines and one responsibility each.
- Functions do one clear thing.
- Code and comments are in English. Texts shown to the user come from `lib/l10n/`, never written inline.
- Use `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`, which Flutter 3.50 deprecates.
- Any text or control must be usable with a remote, a keyboard or a gamepad, with a visible focus.
