# Tios80 iOS Subproject

`tic80-ios` is the active Tios80 iOS shell. It combines a Vue/Capacitor app for
library management with a native TIC-80 iOS runtime built from `_tic80_src`.

The app imports `.tic` cartridges into `Documents/Tios80`, lists them in a
mobile library UI, and sends selected cartridges to the native TIC-80 launcher.

## Architecture

- `src/`: Vue 3 + Vite frontend for the library, settings, launch screen, and
  touch controls.
- `ios/App`: Capacitor iOS host project, including the Swift document importer
  and `TIC80NativePlugin` bridge.
- `native/`: CMake and Objective-C wrapper that builds TIC-80's SDL runtime as
  a standalone iOS app target.
- `_tic80_src`: TIC-80 source checkout from `https://github.com/cannin/TIC-80`,
  patched for iOS integration. The current checkout is TIC-80 `1.2.0-dev`
  from commit `8b22714d`.
- `src/services/TicLibraryManager.js`: `.tic` import, metadata, favorites, and
  Files app storage handling.
- `src/services/TicNative.js`: Capacitor plugin wrapper for launching a selected
  cartridge in native TIC-80.

This directory replaces the older `tic80_ios` wrapper. Keep new iOS work under
`tic80-ios`: Capacitor app files at the project root, Xcode shell under
`ios/App`, and the standalone native TIC-80 runtime under `native`.

## GUI Project

```sh
cd tic80-ios
npm install
npm run build
npx cap sync ios
open ios/App/App.xcodeproj
```

Open the `Tios80` target in Xcode, set your signing team, then build to a
device. The app registers `.tic` files, enables Files document sharing, and
uses `tios80://` as its URL scheme.

The library link button opens:

```text
https://github.com/nesbox/TIC-80
```

## Icons

The source app icon is:

```text
tic80-ios/assets/icon.png
```

iOS expects a square `1024x1024` PNG in an `AppIcon.appiconset`. The native
runtime uses the same image at:

```text
tic80-ios/native/src/Assets.xcassets/AppIcon.appiconset/icon.png
```

## Native TIC-80 Runtime

The native TIC-80 build wrapper is under:

```text
tic80-ios/native
```

The native build expects a patched TIC-80 source checkout. Use the `cannin`
fork because it contains the iOS support commits needed by this wrapper:

```sh
git clone https://github.com/cannin/TIC-80.git _tic80_src
git -C _tic80_src submodule update --init --recursive
```

By default, `tic80-ios/native/scripts/build_ipa.sh` looks for TIC-80 source in
`_tic80_src` at the workspace root. If the checkout lives elsewhere, set
`TIC80_SRC_DIR` when running the build.

Build the standalone native TIC-80 app from the workspace root with:

```sh
TEAM_ID=ABCDE12345 BUNDLE_ID=com.example.tios80 tic80-ios/native/scripts/build_ipa.sh
```

Or with an explicit TIC-80 source path:

```sh
TIC80_SRC_DIR=/path/to/TIC-80 TEAM_ID=ABCDE12345 BUNDLE_ID=com.example.tios80 tic80-ios/native/scripts/build_ipa.sh
```

Omit `TEAM_ID` to create an unsigned IPA for AltStore or Sideloadly re-signing.

The Capacitor target includes `TIC80NativePlugin.swift`, which sends selected
`.tic` paths through the `Tios80OpenCart` notification. The native SDL TIC-80
host should consume that notification when the two targets are merged into a
single app target.

## Credits

The mobile shell started from the Pocket8/pico-ios project by Jevon Lipsey:

```text
https://github.com/jevonlipsey/pico-ios
```

Tios80 keeps the Vue/Capacitor mobile shell approach and visual direction while
replacing the PICO-8 web runtime path with TIC-80 cartridge import and native
TIC-80 iOS build integration.
