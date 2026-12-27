# P5-03 — Android device checklist

Run this checklist on a supported Android device or emulator after installing a successful debug build. Do not mark an item passed based on a widget/unit test.

## Run identity

| Field | Value |
| --- | --- |
| Tester | |
| Date/time and timezone | |
| Device model | |
| Android version / API level | |
| Build revision | |
| APK SHA-256 | |
| Install type (fresh/upgrade) | |
| Run log | |

Do not include real passwords, personal data, or unredacted database contents in screenshots or logs.

## Preflight

- [ ] Android device/emulator appears in `adb devices -l` and `flutter devices`.
- [ ] Record device model, Android version/API level, and build revision in the run log.
- [ ] Install the APK and launch the app.
- [ ] Set up or unlock the app password; use non-sensitive test data only.
- [ ] Create a recognizable test record and note a non-sensitive identifier for restore verification.

## Language and lock

- [ ] In Settings, change the interface language from Arabic to English; verify visible labels and layout update immediately.
- [ ] Force-stop/relaunch the app; verify English remains selected.
- [ ] Change the language back to Arabic; verify Arabic labels and layout update immediately and remain selected after relaunch.
- [ ] With automatic lock disabled, leave the app idle and background/resume it; verify behavior matches the disabled setting.
- [ ] Enable automatic lock and select the configured duration; verify the selected value persists after leaving/reopening Settings.
- [ ] Leave the app untouched for the configured duration; verify the password gate appears and the app contents are inaccessible until unlock.
- [ ] Background/resume the app and cold-launch it; verify the configured lock-on-resume/launch behavior.
- [ ] Record each observed duration and outcome. Do not shorten a production timeout through an undocumented test-only setting.

## Backup, sharing, and restore

- [ ] In Settings > Data and backup, tap the backup action; verify success and a timestamped `.db` file.
- [ ] Open the Android share sheet; verify the backup file is attached and can be handed to an available save/share target.
- [ ] Save/export the file to a user-accessible location and verify it exists there.
- [ ] Open Restore data; verify the Android system file picker appears and permits supported SQLite extensions.
- [ ] Select the exported backup; verify the confirmation dialog names the destructive action and offers cancel/restore.
- [ ] Cancel once; verify the current test record remains unchanged.
- [ ] Select the backup again and confirm; verify restore success and the recognizable test record is present.
- [ ] Verify a safety backup was retained before replacement, where observable through the app's supported access path.
- [ ] Record any permission prompt, unavailable share target, picker error, restore error, or unexpected data change.

## Evidence and sign-off

- [ ] Save redacted screenshots or screen recordings for the share sheet, picker, language switch, and lock gate.
- [ ] Link evidence files from the run log and record each step as PASS, FAIL, or BLOCKED.
- [ ] Attach relevant redacted runtime/logcat output for failures.
- [ ] QA reviewer confirms AC-106 and AC-110 results.

Do not change P5-03 to `DONE` until AC-106 and AC-110 have passed on a recorded Android device/emulator and the run log has been reviewed.
