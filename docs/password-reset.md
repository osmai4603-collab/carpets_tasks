# Local app password reset

This procedure resets only the application's local lock. It does not reset,
delete, migrate, or restore any SQLite application data.

## Reset

1. Stop the app.
2. Open the app's platform data/files settings and clear only the
   **shared preferences / app settings** storage.
3. Start the app. It will enter first-run setup again.
4. Set a new password.

On Android, App info -> Storage & cache -> Clear storage performs this reset.
The app's database remains untouched unless Android storage reset semantics
remove the app sandbox entirely. Prefer clearing shared preferences in a
device-supported app settings/debug path rather than reinstalling or clearing
all app data.

No plaintext password or plaintext verifier is stored. The shared-preferences
`app_password` value is a JSON PBKDF2-SHA256 verifier record containing:

- `version`: 1
- `iterations`: 100000
- `salt`: random 16-byte Base64 value
- `verifier`: 32-byte Base64 derived key

Changing the password verifies the old password, derives a new verifier with
a fresh random 16-byte salt, and replaces the previous record. Reset clears
only `app_password` and restores `is_first_run` to true.
