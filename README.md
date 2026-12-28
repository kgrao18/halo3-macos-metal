# Halo 3 — Native Apple Silicon macOS Port (Metal 3.0)

Native 64-bit Apple Silicon (`arm64`) port of **Halo 3** for macOS, featuring a native Metal 3.0 renderer, a custom UNSC/Forerunner macOS launcher (`LauncherApp.swift`), CoreAudio output, and full HTTPS SlopBox LIVE support.

No copyrighted game assets, retail binaries, or prebuilt shader packs are included in this repository or its releases. Supply your own retail Xbox 360 *Halo 3* `.iso` on first launch and the app automatically extracts the disc, translates the Xenos shaders to Metal 3.0, and compiles the native `arm64` Mach-O engine locally on your Mac.

## Download & Play

### macOS (Apple Silicon — This Repository)
1. **Install Prerequisites:** Ensure Xcode Command Line Tools (`xcode-select --install`) and [Homebrew](https://brew.sh) are installed on your Mac.
2. **Download the Installer:** Grab **`Halo3-macOS-arm64-Installer.dmg`** from the [macOS Releases page](https://github.com).
3. **Install & Launch:** Open the `.dmg`, drag **Halo 3.app** into your **Applications** folder, and open it.
4. **Import Your Retail ISO:** Click **LOAD ISO / DISC**, select your Xbox 360 *Halo 3* `.iso` (or extracted disc folder), and wait for the 5-step automatic setup to finish. Once complete, click **ENGAGE // PLAY HALO 3**.

### Windows, Linux, & Android (Upstream `summers-aaron/halo-3`)
Official prebuilt packages for Windows, Linux, and Android are maintained upstream on the [summers-aaron/halo-3 Releases page](https://github.com):
- **Windows (x86-64):** Download `Halo3-Setup.exe` or `Halo3-Windows-Portable.zip` from [summers-aaron/halo-3/releases](https://github.com), run `Halo3.exe`, and point Easy Setup at your retail *Halo 3* `.iso` or extracted disc folder.
- **Linux (x86-64 AppImage / Flatpak / Tarball):** Download from [summers-aaron/halo-3/releases](https://github.com) or run the upstream user installer:
  ```bash
  curl -fLO https://github.com && bash install-linux.sh
  ```
- **Android (ARM64):** Download `Halo3-Android-arm64.apk` from [summers-aaron/halo-3/releases](https://github.com) and import your retail disc in the setup screen.

## Highlights

- **Native macOS Metal 3.0 Renderer:** Runs natively on Apple Silicon (M1 / M2 / M3 / M4) with up to 4K resolution, high frame rate rendering, CoreAudio 48 kHz sound, and native game controller + keyboard/mouse support.
- **Custom UNSC Launcher UI:** Built-in AppKit dashboard (`port/packaging/macos/LauncherApp.swift`) with one-click ISO extraction, Metal shader compilation, resolution/FPS/display mode selectors, and direct access to `~/Library/Application Support/Halo3/`.
- **Multiplayer & Online:** Full System Link LAN and HTTPS SlopBox LIVE account sign-in (press `` ` `` or `Home` in-game to open the Xbox 360 Guide overlay).
- **Cross-Platform Engine:** Retains full upstream support for Linux, Windows, and Android alongside the native macOS build pipeline.

## Building from Source (macOS)

```bash
git clone https://github.com ~/halo-3
cd ~/halo-3
./make-release-dmg.sh
```

## Credits & Origin

This project builds directly upon the clean-room *Halo 3* decompilation and multi-platform port by [summers-aaron/halo-3](https://github.com) and the macOS Metal 3.0 backend work by [carrapido](https://github.com). *Halo 3* is a trademark of Microsoft Corporation; this is an unofficial, non-commercial community preservation project.
