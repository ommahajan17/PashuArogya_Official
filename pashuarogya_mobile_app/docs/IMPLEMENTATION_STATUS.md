# PashuArogya Mobile — implementation status for this ZIP

## Present in the mobile starter
- Requested feature-first MVC separation using `lib/Model/<feature>`, `lib/Controller/<feature>`, `lib/View/<feature>`, plus `lib/Services`.
- Supplied PashuArogya logo, three onboarding illustrations, dashboard/reference boards, profile-verification reference image and splash video are bundled in `assets/`.
- Splash video playback is attempted at launch and the splash route continues after 2 seconds, with a static brand fallback if the video fails.
- Onboarding, language selection (English/Hindi/Marathi), role selection (Farmer/Veterinarian/Goshala), email/password Firebase sign-in/registration/password reset, debug-only demo entry, local preferences, consent acknowledgement and starter privacy/terms pages.
- Dashboard, in-memory animal list/add flow, health-observation form/photo selection, sample reminders, profile settings and local identity-image selection.
- Firebase App Check and FCM background handler setup are attempted with graceful Firebase-unavailable fallback to the demo experience.
- Android manifest includes internet, camera, microphone and notification permission declarations. Permissions should be requested contextually; notification permission can be requested from Profile.

## Demo access
- Debug build only: `demo@pashuarogya.app` / `PashuDemo@123`.
- Alternatively tap **Development Demo — enter app**.
- Demo access is local sample mode, not Firebase authentication. The password shortcut is protected by `kDebugMode`.

## Not yet integrated / not safe to claim production-ready
- Spring Boot API and persistent backend/database integration.
- Real AI model inference, calibrated risk score, veterinarian triage, medical recommendation or prescription workflows.
- Durable animal/health records, offline queue/conflict-safe sync, FCM token registration and server-triggered notifications.
- Live maps, veterinarian discovery, consultation/video calling, pharmacy, Goshala operations and full vet case queues.
- Secure ID upload/verification. The selected images remain local.
- Full DPDP Act/rules compliance. Current privacy/terms screens are starter copy, and consent is logged with a starter version/timestamp. Legal review, final data inventory, purpose-specific consent/withdrawal, data-principal requests, grievance contact, retention/deletion, processor agreements, security controls and child-data obligations must be implemented as applicable before public launch.
- Lottie animations: only filename guidance is included in `assets/lottie/README.md`; no empty/fake animation JSON is shipped.

## Firebase configuration
- Firebase options correspond to project `pashuarogya-6f424` and Android package `com.example.pashuarogya_mobile_app`.
- Enable Email/Password sign-in in Firebase Console. If App Check enforcement is enabled, register the debug token for development and configure Play Integrity for release.
- Never embed service-account credentials, database passwords or private backend secrets in the Flutter client.

## Verification
- ZIP integrity and relative Dart imports were checked in the preparation environment.
- Flutter/Dart SDK was unavailable here; `flutter pub get`, `dart format`, `flutter analyze`, tests and APK build have **not** been run. This delivery must not be represented as a verified error-free production build.
