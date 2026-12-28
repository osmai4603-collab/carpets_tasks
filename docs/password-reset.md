# Local app password reset

This is a reset of the local app-lock password, not an account or server
password. There is no in-app "forgot password" flow.

## Reset the password while preserving the database

The app has no user-facing password-reset control. On a supported
maintenance/debug path, an authorized operator can stop the app, remove only
the shared-preferences key `app_password`, and set `is_first_run` to `true`.
Starting the app then opens first-run password setup. Do not clear all shared
preferences or edit the SQLite database as part of this procedure.

Before attempting a maintenance reset, export a database backup to a
destination outside the app sandbox and verify that the exported file exists.
Use this procedure only where the device provides a supported way to change
those specific preferences without clearing app data.

## Android app-data reset warning

Android's standard **App info → Storage → Clear storage** action clears the
app's private data, including the SQLite database, preferences, and
app-private backup files. It is not a password-only reset and can permanently
remove the only copy of operational data. Do not use it unless data loss is
intended or an external backup has been verified. Uninstalling the app can
also remove the app sandbox.

To recover after a full app-data reset, launch the app, set a new password,
then restore an externally saved database backup through Settings. Restore
requires a valid SQLite file with the currently supported schema version.
Refer to the [operator runbook](runbook.md) for the restore and recovery
procedure.

No plaintext password or plaintext verifier is stored. The shared-preferences
`app_password` value is a JSON PBKDF2-SHA256 verifier record containing:

- `version`: 1
- `iterations`: 100000
- `salt`: random 16-byte Base64 value
- `verifier`: 32-byte Base64 derived key

Changing the password verifies the old password, derives a new verifier with
a fresh random 16-byte salt, and replaces the previous record. Reset clears
only `app_password` and restores `is_first_run` to true.
