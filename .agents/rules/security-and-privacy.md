# Security & Privacy Rules

Any change under this file's scope is **high-risk**: it needs explicit approval, review and tests.

## Authentication

- Current design: 4-digit PIN, SHA-256 hash stored in `flutter_secure_storage`; biometrics through `local_auth`. No salt, KDF, throttling or lockout was found (KI-05).
- Do not weaken, bypass or "simplify" PIN, lock or biometric behavior.
- Any strengthening must keep existing users able to unlock. Verify with the legacy scheme, then upgrade the stored value only after a successful unlock.
- Never log, display, persist outside secure storage, or include in backups: PINs, hashes, secrets.

## Data and files

- All data stays on the device. Do not add network calls, analytics, crash reporters or remote services.
- The main manifest requests `INTERNET` (KI-13), although the app is meant to be offline. Do not rely on it for new features. Removing it, or bundling fonts so it is unnecessary, is a separate approved task.
- Backup and export files hold financial data and receipts. Create them in app-private or temporary locations, share only through the user's explicit action (`share_plus`), and avoid leaving extra copies. Whether temporary export files are cleaned up today is unverified.
- Do not copy user data into logs, debug prints, error messages or test fixtures.
- Sample or seed data is debug-only and must stay unreachable in release builds (KI-18).

## Errors and messages

User-facing messages are generic and actionable. They never include raw exception text, file paths or record contents.

## Permissions and release

- Current Android permissions: `INTERNET`, `CAMERA`, `READ_MEDIA_IMAGES`, `USE_BIOMETRIC`, `USE_FINGERPRINT`, `READ_EXTERNAL_STORAGE` (max SDK 32). Do not add, change or remove any without approval.
- Debug and release identities differ (`.debug` application ID suffix, "Finora (Debug)" label). Do not merge them.
- The release build is currently signed with the debug key (KI-19). Never change signing config, key files or release build settings without approval, and never commit keystores or passwords.
- Camera and gallery access go through `image_picker`. Biometrics through `local_auth`.

## Dependencies

Security-related packages (`local_auth`, `flutter_secure_storage`, `crypto`) are not upgraded or replaced without approval.
