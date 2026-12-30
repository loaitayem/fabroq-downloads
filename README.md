# Fabroq Downloads

Download the official [Fabroq](https://fabroq.com) app for your device. The Android and macOS builds below use only Fabroq's own servers for AI. They replace the builds from August 2026. The Windows installer below is an older version, from June 2026.

| Platform | Download |
|----------|----------|
| Android | [APK 2026.12.227.0](https://github.com/loaitayem/fabroq-downloads/releases/download/android-latest/Fabroq-android-2026.12.227.0.apk) (Android 12+) |
| Mac with Apple silicon ([Which Mac do I have?](#which-mac-do-i-have)) | [DMG arm64 0.1.125](https://github.com/loaitayem/fabroq-downloads/releases/download/v0.1.125/Fabroq-0.1.125-arm64.dmg) |
| Mac with an Intel processor ([Which Mac do I have?](#which-mac-do-i-have)) | [DMG x64 0.1.125](https://github.com/loaitayem/fabroq-downloads/releases/download/v0.1.125/Fabroq-0.1.125.dmg) |
| Windows | [Installer (v0.1.2)](https://github.com/loaitayem/fabroq-downloads/releases/download/v0.1.2/Fabroq.Setup.0.1.2.exe) |
| Fabroq for the terminal ([Does it work on my computer?](#does-the-terminal-version-work-on-my-computer)) | To install the newest version, run this command in your terminal: `curl -fsSL https://raw.githubusercontent.com/loaitayem/fabroq-downloads/main/install/cli.sh \| sh` |
| iOS | Coming soon (TestFlight / App Store) |

The Android APK is signed with the same Fabroq key as earlier builds, so it installs over them. The macOS app is signed with Fabroq's Developer ID and notarized by Apple. The first time you open it, macOS asks you to confirm that you want to open an app from the internet. If Windows SmartScreen shows a warning, click **More info**. Click **Run anyway** only if you downloaded the installer from this page.

The command line version of Fabroq helps you write and change code in your terminal. It doesn't include an AI model, so you connect it to a server that runs one, either on your own computer or online. [How to set it up](https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md)

> You can also use Fabroq in your browser at https://fabroq.com, even on an iPhone. There is nothing to install.

## Which Mac do I have?

Click the Apple logo at the top left of your screen, then choose **About This Mac**. If the window shows a line called Chip, download the Mac app for Apple silicon. If it shows a line called Processor, download the Mac app for Intel. On a Mac, the terminal version works only with Apple silicon. If you use Homebrew, you can install the Mac app with `brew install --cask fabroq/tap/fabroq-app`. Homebrew picks the right file for your Mac.

## Does the terminal version work on my computer?

- **Mac:** It works on every Mac with Apple silicon. [Which Mac do I have?](#which-mac-do-i-have) If you use Homebrew, you can install it with `brew install --cask fabroq/tap/fabroq`.
- **Linux:** Open a terminal and run `uname -m`. If it shows `x86_64` or `aarch64`, your processor is supported. If you use Homebrew, you can install it with `brew install --cask fabroq/tap/fabroq`. [What else you need](https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md#what-you-need)

## Before you install

- **Invitation:** You need an invitation to use Fabroq in your browser and in the Android, Mac and Windows apps. [How to ask for an invitation](https://fabroq.com/#invitation). For the command line, you don't need an invitation or a Fabroq account.
- **Price:** With the free plan, you can send 50 messages a day. With Fabroq Pro, you can send up to 1,000 messages a day for $20 a month. Our website calls each message a chat. Prices are in US dollars, and taxes may apply.
- **In your browser:** Fabroq runs on our own servers. Your conversations are never used to train Fabroq. You can read more in our [privacy policy](https://fabroq.com/legal/privacy).
- **On a Mac:** Don't use the Terminal inside the Fabroq app to enter or display passwords, API keys or other secrets. Fabroq gets the command and what it printed, with nothing hidden, when you ask for help there or when a step fails in a task that Fabroq is doing for you. We're working on a version that hides passwords and keys.
- **On Android:** The version on this page is from December 15, 2026. We're working on a newer one.
- **On Windows:** We recommend using Fabroq in your browser, because we haven't checked where the Windows app on this page sends your conversations.
- **On the command line:** Your conversations go to the AI service you choose when you set up Fabroq. That stays the same if you sign in with a Fabroq account.

## Update Fabroq

- **Android:** Download the newest Android file from this page and open it. It installs over the version you have.
- **Mac:** If Fabroq is open, quit it first. Download the newest Mac file from this page and open it. In the window that opens, drag Fabroq to the Applications folder. If your Mac asks whether to replace the old version, choose Replace.
- **Windows:** There is no newer version here yet.
- **Command line:** To get the newest version, run `fabroq update`. If you have version 0.13.24 or an earlier one, or if that command doesn't work, run this one instead: `curl -fsSL https://raw.githubusercontent.com/loaitayem/fabroq-downloads/main/install/cli.sh | sh`. Updating doesn't delete your command line conversations or settings.

## Remove Fabroq

- **Android:** On a Pixel phone, open Settings, tap Apps, then All apps. Find Fabroq in the list, open it and tap Uninstall. On a Samsung phone, open Settings, tap Apps, choose Fabroq and tap Uninstall. On any other Android phone, look for the list of apps in Settings, open Fabroq there and tap Uninstall.
- **Mac:** Quit Fabroq, then move it from your Applications folder to the Trash. If you installed it with Homebrew, run `brew uninstall --cask fabroq-app` instead.
- **Windows:** Open Settings, then Apps, then Installed apps. Click the three dots next to Fabroq, then Uninstall.
- **Command line:** Open a terminal. If you installed Fabroq with Homebrew, run `brew uninstall --cask fabroq`. If you used the install script, run `sh ~/.local/share/fabroq-cli/install.sh --uninstall`. Both commands remove the app but keep its conversations and settings. If you use the default location, delete `~/.config/fabroq-cli` to remove your conversations and settings too.

Removing the app doesn't cancel Fabroq Pro. You can cancel at any time in your account, under Billing.

## Get help

Did an installation fail? Email contact@fabroq.com. Tell us which device you have, which file you downloaded and what the message says.

## Fabroq launcher (not ready to use yet)

The Android and Mac apps above connect to Fabroq on our servers. The launcher is a separate program that will run Fabroq on your own computer instead. You can install the launcher now, but you won't be able to use it until we make sign-in available for it. For now, if you have a Fabroq account, you can use Fabroq in your browser at https://fabroq.com. To get an account, you need an invitation. [How to ask for an invitation](https://fabroq.com/#invitation)

These commands install only the launcher. You can read the [install scripts](install/) before you run them.

- On a Mac or Linux, open a terminal and run `curl -fsSL https://get.fabroq.com | sh`.
- On Windows, open PowerShell and run `irm https://get.fabroq.com/install.ps1 | iex`.

See [`install/README.md`](install/README.md) for what gets installed and which settings you can change.
