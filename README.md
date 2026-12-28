# Notilingo

Community notice translation and neighbourhood class registration mobile application built with Flutter.

- **Package ID:** `com.notilingo.notilingo`
- **Version:** `1.0.0+1`
- **Prompts Spec:** [NOTILINGO_PROMPTS.md](NOTILINGO_PROMPTS.md)
- **Flutter Source:** `Source-Code/`

## Features (Prompts 1–25)
- Blue, white & green branding with custom vector logo and adaptive Android launcher icon
- Material 3 light & dark themes with animated Splash and Welcome screens
- Salted stretched SHA-256 authentication, signup with preferred language, and forgot-password reset flow
- Regional language support (English, Tamil, Hindi, Malayalam, Telugu, Kannada, Bengali, Marathi)
- Offline notice translation engine + native Android Text-to-Speech and speech recognition
- Admin notice uploads for text, images, and PDF documents via Android `ACTION_OPEN_DOCUMENT`
- 6 notice categories and 7 class categories with search & multi-facet filtering
- Class details, online booking, waitlist handling, registration history & seat restoration
- Notifications, community discussion forum (likes & replies), and 5-tab Admin Dashboard
- Native Android SQLite database (`notilingo.db`, 9 tables) with in-memory fallback for web/tests

## Demo Accounts
- **Admin:** `admin@notilingo.org` / `Admin@123`
- **Resident:** `karthik@notilingo.org` / `Demo@123`

## Build & Verification
- `flutter analyze`: `No issues found!`
- `flutter test`: `7/7 tests passed`
- Release APK: built with `flutter build apk --release --target-platform android-arm64 --no-tree-shake-icons`
- Signed with local RSA-2048 release keystore (`key.properties` and `*.jks` are gitignored)
- `apksigner verify`: APK Signature Scheme v2 verified
- Local APK output: `apk/Notilingo.apk` (19.65 MB, SHA-256: `B151A9B41B5905216219BA93722977FC9643638618611B1D7A8A5C03F1DA25F8`)
