# PashuArogya Mobile — Refurbished MVC Starter

## Brand and assets
- Official brand text: **PashuArogya**.
- Short descriptor is used sparingly: “AI-Powered Preventive Animal Healthcare”.
- Supplied logo, three onboarding illustrations, dashboard reference, UI showcase board, profile-verification reference and splash MP4 are in `assets/`.
- Splash clip is attempted immediately and the splash route advances after 2 seconds. If video initialisation fails, the branded static fallback appears.

## MVC structure
`lib/Model/<feature>/` holds feature data/state models; `lib/Controller/<feature>/` holds feature logic; `lib/View/<feature>/` holds feature screens; `lib/Services/` holds external service wrappers. Feature folders use their actual feature names.

## Run
1. Open this folder in VS Code.
2. Check Flutter/Dart SDK matches `environment.sdk` in `pubspec.yaml` (Dart `^3.13.5`). Android Studio/Flutter will generate machine-specific `android/local.properties` for your computer.
3. Run `flutter pub get`.
4. Verify `android/app/google-services.json` belongs to Firebase project `pashuarogya-6f424`.
5. In Firebase Console, enable Email/Password authentication. Register your Android app package exactly as configured in `android/app/build.gradle.kts`.
6. For App Check debug builds, run once and register the printed debug token in Firebase Console if App Check enforcement is enabled.
7. Run `flutter analyze`, `flutter test`, then `flutter run`.

## Development access
On a debug/development build, use **demo@pashuarogya.app** / **PashuDemo@123**, or tap **Development Demo — enter app**. It opens the local sample experience without a Firebase account or backend. The credential shortcut is guarded by `kDebugMode`; it is not real authentication. Do not enable a similar bypass in release builds.

## What is working in this starter
- Branded 2-second video splash with graceful fallback.
- Three supplied image-based onboarding slides.
- Language selection (English/Hindi/Marathi) and role selection (Farmer/Veterinarian/Goshala).
- Firebase email/password registration, sign-in, reset password, and local demo entry.
- Consent acknowledgement before sign-in/registration, privacy/terms starter pages.
- Profile verification image capture UI (local selection only).
- Dashboard, add-animal form (in-memory), health observation form/photo selection (in-memory), reminders/alerts and profile settings.
- Local preference persistence for onboarding, language, role and demo session.

## Explicitly not production-complete
- AI model inference, Spring Boot APIs, persistent animal/health records, offline sync, maps/veterinarian search, consultations, prescriptions, pharmacy, Goshala/Vet operational queues and push-notification delivery are not connected by these screens.
- Profile ID images are not uploaded. Do not collect real identity documents until secure storage, access controls, retention/deletion and review are implemented.
- Privacy text is a starter, not a legal compliance certification. Before release, obtain legal review and implement applicable DPDP Act/rules requirements: detailed notice, purpose-specific consent and withdrawal, data-principal requests, grievance contact/process, retention/deletion, security controls and child-data obligations where relevant.
- Firebase Auth needs the matching Firebase Console setup and registered Android app. Client-side Firebase config is not a secret; never put service-account keys or backend database credentials in Flutter.
- The Lottie folder contains an asset-name guide only. Actual Lottie JSON files must be sourced/licensed and added before those animations can be used.

## Verification status
This environment did not have the Flutter/Dart SDK available, so no truthful claim of successful `flutter analyze`, widget tests or Android APK build can be made here. The ZIP archive itself is checked for integrity. Run the commands above locally and address any SDK/plugin-resolution output before release.

## Lottie animation filenames to add later
Place real, licensed JSON files under `assets/lottie/` with these names:
- `splash_pulse.json` — Splash (optional; MP4 remains the first choice)
- `onboarding_cow_care.json` — Onboarding slide 1
- `health_scan.json` — AI Health Check processing state
- `success_check.json` — successful save/verification feedback
- `offline_sync.json` — offline state
- `empty_animals.json` — empty animal list
- `error_retry.json` — recoverable error state

No dummy JSON is bundled because a blank or fabricated Lottie file would not animate correctly.
