# Fabroq Downloads

Official installable builds of the [Fabroq](https://fabroq.com) app. The Android and macOS builds below use only Fabroq's own servers for AI. They replace the builds from August 2026. The Windows installer below is an older version, from June 2026.

| Platform | Download |
|----------|----------|
| Android | [APK 2026.12.227.0](https://github.com/loaitayem/fabroq-downloads/releases/download/android-latest/Fabroq-android-2026.12.227.0.apk) (Android 12+) |
| macOS (Apple silicon) | [DMG arm64 0.1.122](https://github.com/loaitayem/fabroq-downloads/releases/download/v0.1.122/Fabroq-0.1.122-arm64.dmg) |
| macOS (Intel) | [DMG x64 0.1.122](https://github.com/loaitayem/fabroq-downloads/releases/download/v0.1.122/Fabroq-0.1.122.dmg) |
| Windows | [Installer (v0.1.2)](https://github.com/loaitayem/fabroq-downloads/releases/download/v0.1.2/Fabroq.Setup.0.1.2.exe) |
| Command line (Mac with Apple silicon, Linux x86_64 and ARM64) | Newest version: `curl -fsSL https://raw.githubusercontent.com/loaitayem/fabroq-downloads/main/install/cli.sh \| sh` |
| iOS | Coming soon (TestFlight / App Store) |

The Android APK is signed with the same Fabroq key as earlier builds, so it installs over them. The macOS app is signed with Fabroq's Developer ID and notarized by Apple. The first time you open it, macOS asks you to confirm that you want to open an app from the internet. On Windows, click **More info, Run anyway** if SmartScreen warns.

The command line is a coding agent for your terminal. It works with a model server you choose, on your own computer or elsewhere. It does not include a model. [How to set it up](https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md)

> The web app is always available at https://fabroq.com — no install required.

## Run it yourself (self-host the engine)

The `curl | sh` / `irm | iex` install scripts served at **https://get.fabroq.com** live in [`install/`](install/) (consolidated here from the former `fabroq-install` repo):

```sh
# macOS / Linux
curl -fsSL https://get.fabroq.com | sh
# Windows (PowerShell)
irm https://get.fabroq.com/install.ps1 | iex
```

See [`install/README.md`](install/README.md) for what gets installed and which settings you can change.
