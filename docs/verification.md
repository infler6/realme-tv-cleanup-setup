# Verification record

Device: realme TechLife REA75P, Android TV 14. Session date: 23 December 2026 (IST).

| Check | Evidence | Status |
| --- | --- | --- |
| ADB connection | get-state returned device | Observed |
| Initial backup | Earlier setup reported completion; raw records not published | Reported |
| SonyLIV, YouTube Music, Play Games disabled | Earlier setup reported completion; exact package IDs unavailable | Reported |
| Cloud APK build | [GitHub Actions run](https://github.com/infler6/cleanyourtv/actions/runs/51393132945), success and artifact | Verified |
| APK installation | Performing Streamed Install / Success | Observed |
| CleanYourTV launch | Owner confirmed opening; later am start -W returned Status: ok | Observed |
| First Home transition | Google recovery activity intercepted Home; remote Home stopped working | Observed failure |
| Stock recovery | launcherx enabled and original Home resolution returned; owner confirmed Home worked | Observed |
| Physical Home signal | KEY_HOMEPAGE DOWN/UP | Observed |
| Wi-Fi creator check | Shown entries had Android system owner, not setupwraith | Observed |
| Final Home resolution | com.gathin.tvhome/.MainActivity | Observed |
| Remote Home works | Owner confirmed | Reported |
| Four streaming apps and dock | Owner confirmed everything worked and subsequent Home test passed | Reported |
| Port 5555 closed | TcpTestSucceeded: False after ADB settings changed | Observed at time of test |
| Reboot persistence, additional wireless ports | No decisive terminal evidence | Not verified |
| HDMI, Live TV, casting, voice, OTA updates | Intended to preserve; no separate recorded tests | Not verified |
| Performance / free RAM / boot speed | No benchmark captured | Not measured |

Raw terminal screenshots and private network configuration are not included. The outputs above are sanitized summaries of the actual session. The new PowerShell helpers have not been executed on this TV or independently validated on another model.
