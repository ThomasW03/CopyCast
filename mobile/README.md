# CopyCast remote app

Flutter app for Android and iOS. It finds the media center on the local network, pairs with it, and drives it: play, pause, seek, volume, and play a media of the library. It talks to the daemon in [`core/`](../core/README.md) through the contracts in [`contracts/`](../contracts/README.md).

## Requirements

- Flutter 3.50.1 (stable), with Dart included. The version is pinned in `pubspec.yaml` (`environment.flutter`), the same as the living-room app, and CI uses it.
- Android: Android Studio or the Android SDK command-line tools, and a phone or an emulator.
- iOS: a Mac with Xcode, and an iPhone or a simulator.
- A daemon that phones can reach: start it with `--host 0.0.0.0` (see [Control API](../docs/technical/control-api.md#start-the-daemon)). By default it only accepts connections from its own machine, and a phone cannot see it.

## Run

```bash
cd mobile
flutter pub get
flutter run
```

On an Android emulator, the computer that runs the emulator is `10.0.2.2`: type that address on the first screen, since the network search does not cross the emulator.

## Install on an Android phone

Every CI run builds the APK: open the run of the pull request on GitHub, download the `copycast-remote-apk` artifact, unzip it and install `app-release.apk` on the phone (allow installs from unknown sources). It is signed with the debug key, so it is for testing only. To build it locally:

```bash
cd mobile
flutter build apk --release
```

## Test

```bash
cd mobile
flutter analyze
flutter test
```

The tests need no phone and no daemon: a fake daemon answers from `contracts/fixtures/`.

## How it works

1. **Find.** The first screen searches the network for `_copycast._tcp` for five seconds, with NSD on Android and Bonjour on iOS. The address can also be typed. Before going on, the app calls `GET /health` to check that a CopyCast daemon answers.
2. **Pair.** The phone sends its name, the living-room screen shows a code, and the user types it. The token received is kept in the Android Keystore or the iOS Keychain, with the address of the daemon. The next launch opens the remote directly.
3. **Control.** The remote reads `GET /playback` and follows the `playback.state` events of the WebSocket. Each button sends one command of `POST /playback/commands`, then reads the state again, so the screen shows what the daemon really does. The volume slider sends one command when the finger lifts. While playing, the position bar moves on between two states.
4. **Library.** The library tab lists `GET /library/items`, filtered by kind, and reads it again on a `library.updated` event. A tap plays the media and shows the remote.

"Forget this media center", in the top bar, removes the token and goes back to the first screen.

## Layout

| Path | Contains |
| --- | --- |
| `lib/main.dart` | Entry point only |
| `lib/app.dart` | Root widget: theme, languages, first screen (pairing or remote) |
| `lib/remote_dependencies.dart` | Gives every screen the daemon client, the discovery and the storage, so tests can swap them |
| `lib/api/` | Client of the daemon: HTTP calls, WebSocket events, models |
| `lib/discovery/` | Search of the daemon on the network (mDNS) |
| `lib/pairing/` | Saved pairing: address and token, in secure storage |
| `lib/session/` | `RemoteSession`: playback state, library and commands for the screens |
| `lib/features/<name>/` | One folder per screen: `connect`, `pairing`, `home`, `remote`, `library` |
| `lib/widgets/` | Shared widgets and formatting |
| `lib/l10n/` | Texts in French and English (`.arb` files, source of truth) |
| `test/support/` | Fake daemon, fake discovery, in-memory storage |

Generated files are committed: `lib/l10n/app_localizations*.dart`. Regenerate them after changing an `.arb` file:

```bash
flutter gen-l10n
```

## Platform settings

| Platform | Setting | Why |
| --- | --- | --- |
| Android | `INTERNET`, `CHANGE_WIFI_MULTICAST_STATE` | Reach the daemon and search the network |
| Android | `usesCleartextTraffic="true"` | The daemon serves plain HTTP on the local network |
| iOS | `NSBonjourServices`: `_copycast._tcp` | Search the network with Bonjour |
| iOS | `NSLocalNetworkUsageDescription` | iOS asks the user before the app uses the local network |
| iOS | `NSAllowsLocalNetworking` | Plain HTTP to local addresses |

## Current limitations

- The daemon routes are stubs: every command is accepted but nothing plays, and the state stays the example one. The relay between the remote and the living-room app is issue #13.
- The token is sent on every HTTP request, but the daemon does not check it yet (issue #9). The WebSocket is opened without the token: the contract does not say yet how it is authenticated (issue #10).
- The pairing stub accepts any code. The "wrong code" message is shown on a `403`, as the contract says.
- Network discovery and a build on a real phone are not verified yet (see issue #15 for the daemon side).
- The API client follows the same contracts as the one of the living-room app, but is a copy: both apps could share a Dart package once the two are merged.

## Conventions

The same as the living-room app:

- Files have at most 300 lines and one responsibility each.
- Code and comments are in English. Texts shown to the user come from `lib/l10n/`, never written inline.
- Use `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`, which Flutter 3.50 deprecates.
- Every control has an accessible name (a label or a tooltip), works with a screen reader, and keeps a touch target of at least 48 × 48.
