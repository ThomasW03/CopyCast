# CopyCast living-room app

Flutter desktop app for Windows and Linux. It shows the library and plays the media, and it talks to the daemon in [`core/`](../core/README.md) through the contracts in [`contracts/`](../contracts/README.md).

## Requirements

- Flutter 3.50.1 (stable), with Dart included. The version is pinned in `pubspec.yaml` (`environment.flutter`), and CI uses the same one: change it there to upgrade.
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
| `lib/api/` | Client of the daemon: HTTP calls, WebSocket events, models |
| `lib/theme/` | Theme made for a television (large text, high contrast) |
| `lib/l10n/` | Texts in French and English (`.arb` files, source of truth) |
| `lib/features/<name>/` | One folder per screen or feature |
| `lib/focus/` | Remote, keyboard and gamepad navigation (`TvFocusable`) |
| `lib/widgets/` | Shared widgets: buttons, loading, error and empty states (`LoadView`) |
| `lib/daemon_scope.dart` | Gives every screen the daemon client |
| `test/` | Widget tests |

Generated files are committed: `lib/l10n/app_localizations*.dart`. Regenerate them after changing an `.arb` file:

```powershell
flutter gen-l10n
```

## Talking to the daemon

`lib/api/` follows [`contracts/openapi.yaml`](../contracts/openapi.yaml) and [`contracts/events.schema.json`](../contracts/events.schema.json). Import `package:copycast_app/api/api.dart`.

```dart
const address = DaemonAddress(); // 127.0.0.1:7878, as the daemon starts by default
final client = DaemonClient(baseUrl: address.apiUri);

final movies = await client.listLibraryItems(kind: MediaKind.movie);
await client.sendPlaybackCommand(const SeekCommand(60000));

final events = EventStream(url: address.eventsUri)..start();
events.events.listen((event) {
  if (event is PlaybackStateEvent) print(event.state.status);
});
```

- Every call throws a `DaemonException`: `ConnectionException` (the daemon does not answer), `ApiException` (it answers with an error, with `statusCode` and `code`) or `MalformedResponseException` (the answer breaks the contract). Screens catch `DaemonException` and show a message.
- `EventStream` reconnects by itself, waiting 1 s, 2 s, 4 s... up to 30 s. `status` tells a screen when to show "reconnecting".
- Set `client.token` once the device is paired: it is sent as `Authorization: Bearer ...`. The daemon does not check it yet (issue #9).
- An event of an unknown type becomes an `UnknownEvent`, so a newer daemon does not break this app. An unknown media kind or status is refused.
- The daemon routes are stubs for now: `getLibraryItem` returns the same item whatever the id, where the contract says `404`. The client handles the `404`, but it cannot be seen against the current daemon.
- Tests parse every file of `contracts/fixtures/`. When the contract changes, change the fixture first and the tests show what to update here.

## Conventions

- Files have at most 300 lines and one responsibility each.
- Functions do one clear thing.
- Code and comments are in English. Texts shown to the user come from `lib/l10n/`, never written inline.
- Use `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`, which Flutter 3.50 deprecates.
- Any text or control must be usable with a remote, a keyboard or a gamepad, with a visible focus.
