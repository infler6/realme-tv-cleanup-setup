# Installation

This is a reconstruction of the successful Windows-based deployment on 23 December 2026. Replace the address placeholder with the TV's own LAN address. Keep the network private.

## 1. Prepare and connect

The original session had Android Platform-Tools already available under the user's TV-Tools folder. On the TV, enable developer options by pressing OK seven times on the Android build entry in Settings > About. Enable the applicable ADB debugging toggle, briefly, on a trusted local network. Accept the TV's authorization prompt if requested.

In PowerShell, set variables for your own machine. These are examples.

```powershell
$adb = Join-Path $env:USERPROFILE 'TV-Tools\platform-tools\adb.exe'
$tvIp = Read-Host 'TV LAN address'
$target = "${tvIp}:5555"
& $adb connect $target
& $adb -s $target get-state
& $adb -s $target shell getprop ro.build.version.release
& $adb -s $target shell getprop ro.product.model
```

The original connection returned device. ADB alone cannot build Android APKs.

## 2. Back up and inspect

The original session reported taking an ADB backup of settings and package inventory. Raw backups are private and are not included. The backup helper in this repo is a new implementation that captures read-only inventory, not app data or a full device image.

```powershell
.\scripts\Backup-TV.ps1 -AdbPath $adb -Target $target
```

Keep the backup outside Git. Record existing disabled packages and the original Home component before modifying anything. Consult [debloating](debloating.md).

## 3. Source and cloud build

The original source was obtained from [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv). A local Gradle wrapper build was attempted from the launcher directory. Gradle 8.9 downloaded correctly but compilation failed because Android SDK was missing. To avoid installing the SDK on the Windows PC, a fork was created at [infler6/cleanyourtv](https://github.com/infler6/cleanyourtv).

The working [GitHub Actions workflow](https://github.com/infler6/cleanyourtv/blob/50869340b0ac04e78d5702dabd0b268236ceef17/.github/workflows/build-launcher-apk.yml) uses:
- Linux GitHub-hosted runner, JDK 17, bundled Android SDK location.
- Platform 34 and build-tools 34.0.0.
- Gradle command from launcher: ./gradlew :app:assembleDebug.
- Uploaded artifact: cleanyourtv-launcher-apk, containing app-debug.apk.

The first online attempt failed because an Android setup action requested the obsolete SDK package called tools. Switching to the hosted runner's SDK path corrected it. The [second run](https://github.com/infler6/cleanyourtv/actions/runs/51393132945) passed.

To reproduce on your own fork, add the linked workflow, enable Actions if needed, then run Build launcher APK. Download the artifact after the job succeeds. The historical artifact expired after seven days. New debug builds may use different signing keys, so a future APK may not update the installed one in place. Do not uninstall the current launcher to bypass a signature conflict until the original Home has been restored and tested.

## 4. Install and test

Extract the downloaded artifact, then install and launch it. This is the command sequence used successfully (paths generalized).

```powershell
Expand-Archive -Path "$env:USERPROFILE\Downloads\cleanyourtv-launcher-apk.zip" -DestinationPath "$env:USERPROFILE\Downloads\cleanyourtv-apk" -Force
& $adb -s $target install -r "$env:USERPROFILE\Downloads\cleanyourtv-apk\app-debug.apk"
& $adb -s $target shell am start -W -n com.gathin.tvhome/.MainActivity
```

Expected install result: Success. The launcher must visibly open. Keep stock Home enabled while testing remote navigation and streaming apps.

An optional helper combining installation and launch is [Install-Launcher.ps1](../scripts/Install-Launcher.ps1).

## 5. Set Home and configure the dock

A simple Home preference change was attempted first.

```powershell
& $adb -s $target shell cmd package set-home-activity --user 0 com.gathin.tvhome/.MainActivity
& $adb -s $target shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
```

In the original session, Success alone was misleading. Resolution still pointed to Google's launcher. Read [troubleshooting](troubleshooting.md) before any further change. The actual successful handover is recorded there with device-specific caveats.

On CleanYourTV, hold OK on an app to find Add to dock or Move. Arrange YouTube, Netflix, Prime Video and JioHotstar in your preferred order. Configuration can be changed with the remote; no new launcher source modifications were necessary for the four-app dock.

Finally perform the [verification and security closure](security.md). Keep ADB connected until Home and recovery paths have been checked.
