# Debloating

## Original result

The initial setup reported disabling three unwanted apps: SonyLIV, YouTube Music and Google Play Games. The exact package identifiers and original inventory from that phase are not available in the verified record. They are intentionally omitted instead of guessed.

Two additional packages were disabled during the final Home handover and their states were confirmed in terminal output:

| Package | Final observed state | Reason |
| --- | --- | --- |
| com.google.android.apps.tv.launcherx | disabled-user | Stock Google TV Home retained priority |
| com.google.android.tungsten.setupwraith | disabled-user | RecoveryActivity intercepted Home after stock launcher was disabled |

The second change is firmware-specific and carries additional risk. See [troubleshooting](troubleshooting.md) before considering it.

## Inspection and selective changes

The following are general reproduction commands. Use them on your own device after a backup. Identify packages by inspecting actual inventory and app details.

```powershell
& $adb -s $target shell pm list packages --user 0
& $adb -s $target shell pm list packages -d --user 0
& $adb -s $target shell dumpsys package PACKAGE_NAME
```

Replace PACKAGE_NAME only after verifying it is the intended app and recording the previous state.

```powershell
& $adb -s $target shell pm disable-user --user 0 PACKAGE_NAME
& $adb -s $target shell pm enable --user 0 PACKAGE_NAME
```

Do not disable core Android services, package installation/permission management, Google Play Services or Play Store, media/DRM, input or tuner services, Bluetooth/remote handling, system UI, or network services just because their names are unfamiliar. Keep Chromecast and firmware updates if you rely on them. No blanket telemetry removal or ad-blocking result was verified in this deployment.

For a broader debloat, consult the [upstream project](https://github.com/Gathin23/cleanyourtv) and its model-specific lists. Firmware and package names vary. Avoid uninstalling packages or clearing app data.
