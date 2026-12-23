# realme TV Cleanup & Launcher Setup

> A documented real-world deployment of CleanYourTV on a realme TechLife REA75P.

[![Platform](https://img.shields.io/badge/Android_TV-14-3DDC84)](https://github.com/Gathin23/cleanyourtv)
[![Build](https://img.shields.io/badge/APK-GitHub_Actions-2088FF)](https://github.com/infler6/cleanyourtv/actions/runs/51393132945)
![Scope](https://img.shields.io/badge/scope-device_setup-blue)

This repository records how I configured my TV, reduced unwanted preinstalled apps, built an Apple TV-inspired launcher in the cloud, resolved a Home-button failure and closed network debugging. It is an independent setup journal and reproduction guide.

**Original launcher:** [CleanYourTV by Gathin (@Gathin23) and its contributors](https://github.com/Gathin23/cleanyourtv).  
**Device setup, testing and documentation:** [Flerin (@infler6)](https://github.com/infler6).

## Tested environment

| Component | Configuration |
| --- | --- |
| TV | realme TechLife REA75P |
| Operating system | Android TV 14 / Google TV Home |
| Host | Windows PowerShell with Android Platform-Tools |
| Connection | Local network ADB, TCP 5555 (closed at the end) |
| Launcher | CleanYourTV 3.8, package com.gathin.tvhome |
| Build | Gradle 8.9, JDK 17, Android SDK 34, debug APK from GitHub Actions |
| Dock | YouTube, Netflix, Prime Video, JioHotstar |
| Tested on | 23 December 2026 (IST) |

## Result

- Cloud APK build succeeded, avoiding installation of the Android SDK on the Windows PC.
- ADB installation returned Success and the launcher opened.
- The stock Home initially retained priority. Disabling it alone exposed Google's recovery activity, and the physical Home button stopped functioning. The stock launcher was restored before further diagnosis.
- Following a Wi-Fi ownership check, a second handover made CleanYourTV resolve as Home. The owner confirmed the physical Home button worked and previously confirmed the apps were working.
- The final TCP test returned False for port 5555.

No root, firmware flashing or system package uninstallation was performed. Disabled packages remain installed for possible recovery. Performance improvements, persistence after a cold reboot, individual HDMI/Live TV/casting/voice tests and firmware-update behavior were not independently measured or verified.

## Documentation

| Guide | Purpose |
| --- | --- |
| [01 — Installation](docs/installation.md) | ADB connection, backup, APK compilation and installation |
| [02 — Debloating](docs/debloating.md) | Packages reported disabled and safety boundaries |
| [03 — Troubleshooting](docs/troubleshooting.md) | Actual build and Home-button failures |
| [04 — Recovery](docs/recovery.md) | Restore the original Home and re-enable selected apps |
| [05 — Security](docs/security.md) | Close debugging and verify the listener |
| [06 — Verification](docs/verification.md) | Evidence and limitations |
| [Scripts](scripts/README.md) | Optional PowerShell helpers and usage |
| [Credits](CREDITS.md) | Upstream attribution, source and licenses |

## Before trying this

Use the guide only on a TV you own or administer. Start with a backup and a working recovery route. Google TV firmware differs between models. Do not blindly disable a setup wizard or stock launcher. On some models this disrupts Wi-Fi, casting or the system itself. See the [upstream troubleshooting guide](https://github.com/Gathin23/cleanyourtv/blob/main/docs/TROUBLESHOOTING.md).

The original setup was performed using individual commands. The packaged scripts are newly written convenience helpers and have **not been executed against another TV**. Read them before running them.

Private LAN addresses, Wi-Fi details, authorization keys, raw screenshots and full dumps are deliberately excluded.

## Upstream and build

- Original project: https://github.com/Gathin23/cleanyourtv
- My build fork: https://github.com/infler6/cleanyourtv
- [Successful cloud build](https://github.com/infler6/cleanyourtv/actions/runs/51393132945)
- [Build workflow](https://github.com/infler6/cleanyourtv/blob/main/.github/workflows/build-launcher-apk.yml)

The launcher source and APKs belong to the upstream project and its contributors. This repository contains the device-specific documentation and helper scripts, not a separate launcher implementation. See [CREDITS.md](CREDITS.md).
