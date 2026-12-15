# Fabroq Downloads

Official installable builds of the [Fabroq](https://fabroq.com) app. The Android and macOS builds below (December 15, 2026) use only Fabroq's own servers for AI and replace the August builds. Windows has no December build yet.

| Platform | Download |
|----------|----------|
| Android | [APK 2026.12.227.0](https://github.com/loaitayem/fabroq-downloads/releases/download/android-latest/Fabroq-android-2026.12.227.0.apk) (Android 12+) |
| macOS (Apple silicon) | [DMG arm64 0.1.120](https://github.com/loaitayem/fabroq-downloads/releases/download/v0.1.120/Fabroq-0.1.120-arm64.dmg) |
| macOS (Intel) | [DMG x64 0.1.120](https://github.com/loaitayem/fabroq-downloads/releases/download/v0.1.120/Fabroq-0.1.120.dmg) |
| Windows | [Installer (v0.1.2)](https://github.com/loaitayem/fabroq-downloads/releases/download/v0.1.2/Fabroq.Setup.0.1.2.exe) |
| Command line, beta (Mac, Apple silicon) | [0.9.11](https://github.com/loaitayem/fabroq-downloads/releases/tag/cli-v0.9.11): `curl -fsSL https://raw.githubusercontent.com/loaitayem/fabroq-downloads/main/install/cli.sh \| sh` |
| iOS | Coming soon (TestFlight / App Store) |

The Android APK is signed with the same Fabroq key as earlier builds, so it installs over them. The macOS app is signed with Fabroq's Developer ID but not yet notarized: the first time, right-click the app and choose **Open** (or System Settings, Privacy & Security, **Open Anyway**). On Windows, click **More info, Run anyway** if SmartScreen warns.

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

See [`install/README.md`](install/README.md) for what gets installed and the engine-source override.
