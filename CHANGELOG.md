# Changelog

## Unreleased

- The license is now GPL-3.0-or-later instead of MIT. Versions up to 1.2.1 stay under MIT.

## 1.2.1

- Desktop and setup follow @uwusuite/design 2.9.1.
- A pairing request now shows Nyu with a heart, UwUPulse's own Nyu pose.

## 1.2.0

New look

- The current UwUSuite design on desktop and in the setup, with painted Nyu scenes and a new accent colour setting (pink, violet, blue, teal, graphite). Overlays keep their own colours.
- iPhone and Apple Watch: suite colours of 2.7, better contrast in dark mode, animations respect "Reduce Motion".

iPhone and Apple Watch

- Getting started tells you what you need and links to the free desktop app. About links to the privacy policy, help and the source code.
- Missing permission for camera, Bluetooth, local network or Health? The app now says so and opens the right settings. Scanning a QR code asks for the camera right away.
- Stopping a workout no longer hangs when the watch doesn't answer, and a stopped start doesn't come back to life.
- A workout keeps running on the iPhone while the watch still sends, and ends when it goes quiet.
- Chest straps deliver values again after iOS relaunched the app in the background.
- A computer that is switched off is no longer called every second.

Desktop and OBS plugin

- Chest straps connected to the computer reconnect after the connection drops.
- Watch and strap at the same time: the heart rate stays with one source instead of jumping between both.
- Values from a strap without skin contact are ignored.
- Port already in use: the OBS dock opens anyway and other settings can be saved.
- Leaving the beta channel also drops a beta that was already downloaded.
- A short Wi-Fi dropout no longer costs the connection to the iPhone.
- A damaged session database is set aside instead of keeping UwUPulse from starting.
- Sessions end when the computer goes to sleep. A pairing request also shows up in a window that is opened later.
- Overlay page: the preview and addresses no longer run out of the window.

## 1.1.0

- OBS Studio plugin (OBS 31+): UwUPulse runs directly inside OBS, no desktop app needed. Your iPhone or a BLE chest strap connects straight to OBS; the dock brings the full UwUPulse interface (pairing, overlay editor with custom CSS, recording, local API) and the new UwUPulse overlay source drops your heart rate into any scene. Runs alongside the desktop app with its own port, pairing and data. Windows x64/ARM64, macOS (universal), Linux x64.
- OBS plugin in the setup: choose Desktop app and/or OBS plugin (preselected when OBS Studio is found). Updates keep the plugin current, uninstalling removes it. OBS is never closed; the setup asks for a restart instead.
- Releases carry the OBS plugin on its own: .zip for Windows x64/ARM64 and macOS, .tar.gz and a `uwupulse-obs` .deb for Linux x64.
- The dock inside OBS points to the setup for updates.
- Security hardening for the plugin installation: on Windows the setup creates its folders in ProgramData protected from the start and stops at folders owned by other users; the system-browser fallback of the dock uses a one-time ticket instead of the secret.

## 1.0.0

First release.

- Apple Watch heart rate via a workout session mirrored to the iPhone, relayed to the desktop over an end-to-end encrypted local link.
- Pairing by QR code or six-digit code comparison.
- BLE chest straps on the iPhone or directly on the desktop.
- OBS overlays with five presets, a live editor, colour zones and custom CSS.
- Session recording (SQLite) with graphs and CSV/JSON export.
- Local REST and WebSocket API with token.
- UwUSuite design on desktop, iPhone and Apple Watch: UwU Sans, suite colours, Nyu, new app icon.
- Desktop appearance settings (font, contrast, motion, text size), macOS menu and close-to-hide.
- UwUPulse Setup for Windows, macOS and Linux with signed in-app updates; .deb, .rpm, portable and AUR packages.
