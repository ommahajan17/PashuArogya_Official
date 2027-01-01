# PashuArogya Mobile — Architecture and Integration Specification

## 1. Architectural authority

Use this document to implement Flutter mobile architecture for Farmer, Veterinarian, and Goshala. Backend business logic remains in Spring Boot/Java. AI inference and model orchestration remain in Python/FastAPI. PostgreSQL/PostGIS is the system of record, accessed through the approved backend/data architecture. Supabase Storage holds media. Do not move clinical/business rules into Flutter or let the mobile client bypass backend authorization.

## 2. System boundary

```text
Farmer Flutter ─────┐
Veterinarian Flutter ├── HTTPS REST API ── Spring Boot / Java
Goshala Flutter ────┘                         │
                    WebSocket (when enabled)  ├── Firebase ID-token verification + Spring Security/RBAC
                                              ├── Business services
                                              ├── PostgreSQL / PostGIS
                                              ├── Supabase Storage integration
                                              ├── FCM notifications
                                              ├── Maps / vet matching
                                              └── Authenticated AI orchestration
                                                       │
                                                 Python / FastAPI
                                                 ├── Image AI
                                                 ├── Video / movement AI
                                                 ├── Speech-to-text
                                                 ├── Symptom NLP
                                                 ├── Multimodal fusion
                                                 ├── Risk engine
                                                 ├── Health trend analysis
                                                 └── Community intelligence
```

Mobile clients call Spring Boot for product operations. They must not call private AI services directly unless an explicitly approved deployment contract requires it. Do not put service secrets in the app.

## 3. Repository inspection before implementation

Before changing code, inspect:
- `pubspec.yaml`, `pubspec.lock`, Flutter/Dart versions, Android/iOS configuration.
- Existing `lib/` structure, routes, state management, theme, localization and dependency injection.
- Existing API clients, auth/token refresh behavior, interceptors, repositories, models and error types.
- Existing Firebase, notifications, media picker/camera, maps, WebSocket and call integrations.
- Tests, build flavors, environment configuration, CI, signing setup and README.
- Current git status and uncommitted changes.

Do not replace the state-management or navigation framework solely because another option is popular. Reuse the existing choice if sound. If starting from a new repository, choose a consistent, well-supported solution and document the decision.

## 4. Recommended feature-first folder structure

Adapt to the actual repository; do not force a full rewrite if an existing structure already meets these boundaries.

```text
lib/
  main.dart
  bootstrap/
    app_bootstrap.dart
    app_config.dart
    dependency_injection.dart
  app/
    app.dart
    router/
    lifecycle/
  core/
    config/
    constants/
    errors/
    network/
      api_client.dart
      auth_interceptor.dart
      connectivity_service.dart
    security/
      secure_token_store.dart
    storage/
      local_database.dart
      media_cache.dart
    sync/
      sync_coordinator.dart
      pending_operation.dart
    notifications/
    localization/
    accessibility/
    logging/
    utils/
    widgets/
  design_system/
    theme/
    tokens/
    components/
  features/
    onboarding/
    authentication/
    profile/
    animals/
    health_passport/
    ai_health_check/
    ai_report/
    health_trends/
    preventive_care/
    veterinarians/
    cases/
    consultation/
    treatment/
    recovery/
    goshala/
    community_health/
    milk_nutrition/
    pharmacy_discovery/
    marketplace/
    notifications/
    settings/
  l10n/
test/
  unit/
  widget/
  integration/
```

Each feature may contain:
```text
feature_name/
  data/
    datasources/
    dto/
    mappers/
    repositories/
  domain/
    entities/
    repositories/
    usecases/
  presentation/
    controllers_or_notifiers/
    pages/
    widgets/
```

Do not create empty abstraction layers for every trivial screen. Introduce domain/use-case layers when they improve testability, reuse, or business-rule separation.

## 5. Layer responsibilities

- **Presentation:** widgets, layout, accessibility, navigation events, display-state rendering. No raw HTTP or database code.
- **State/controller:** coordinates UI state and use cases; handles loading, success, validation, empty, failure, and cancellation states.
- **Domain:** business concepts and use cases that can be tested without Flutter UI.
- **Repository:** stable feature-facing contract; coordinates remote/local data and maps DTOs to domain models.
- **Remote data source:** API calls and transport DTOs.
- **Local data source:** only approved cached data, drafts, and pending operations.
- **Core platform services:** connectivity, secure storage, permissions, notifications, media, clock, logging.
- **Backend:** authoritative permissions, validation, workflows, timestamps, clinical records, risk/case transitions and audit trail.
- **AI service:** versioned model outputs and evidence; never assumed to be infallible.

## 6. Startup and lifecycle

- Keep `main()` small.
- Initialize only dependencies required to render the first screen.
- Defer nonessential analytics, optional prefetch, large caches and feature-specific SDK setup until needed.
- Never ask for camera, microphone, location or notification permission without context.
- Restore session asynchronously with a clear non-blocking splash/loading state; route safely if expired.
- Do not add artificial delays to make splash animation last longer.
- Avoid blocking I/O, model processing, image compression, or large JSON parsing on the UI isolate.
- Cancel subscriptions, timers, streams and requests when their owner is disposed or no longer relevant.
- Respect app lifecycle for calls, recording, upload, WebSocket and sensitive screens.

## 7. Navigation and role isolation

Use the repository's router if one exists. The router must:
- Define explicit routes and typed path/query parameters where possible.
- Handle unauthenticated, authenticated, expired-session, unverified-vet and unauthorized states.
- Deep-link notifications only after authentication and resource authorization.
- Prevent accidental cross-role navigation.
- Never rely on hidden buttons as security.
- Route an unknown or removed destination to a safe not-found/fallback screen.
- Preserve unsaved forms where safe.

Server-side authorization is always decisive.

## 8. Authentication and session model

- Use the official Firebase Authentication Flutter SDK for the sign-in methods enabled for the project (such as phone OTP and/or email/password).
- After sign-in, obtain the current Firebase ID token from the SDK and send it as `Authorization: Bearer <Firebase-ID-token>` on protected Spring Boot API requests.
- Let the Firebase SDK manage ordinary ID-token refresh. Do not build a duplicate custom refresh-token endpoint/storage flow unless the backend team approves a separate requirement.
- On sign-out, use the Firebase SDK sign-out flow, clear local user/profile state and remove sensitive cached content; preserve safe drafts where appropriate. Handle disabled accounts, expired/invalid tokens, 401 and 403 responses clearly.
- Read application role and verification status from trusted backend profile/API data. Never grant privileges from a role selected on the client or treat token claims as a replacement for backend authorization.
- Use platform-secure storage for separate app secrets or sensitive local data; never log tokens or store them manually in plain preferences. Prefer SDK-managed token storage.
- Follow Firebase phone-auth restrictions, consent, quotas, resend/abuse protection and platform setup requirements. Phone verification does not replace veterinarian, pharmacy or Goshala verification.
- Avoid automatic retry of non-idempotent requests unless an idempotency contract exists.
- Never hardcode credentials, Firebase Admin credentials, private keys, service-role keys or production secrets.

## 9. API contract and networking

- Use HTTPS in production.
- Centralize base URL and environment configuration; fail safely if required config is missing.
- Use typed request/response DTOs and explicit mappers.
- Define connect/read/write timeouts appropriate to operation type.
- Normalize transport errors into a typed error model: network, timeout, unauthorized, forbidden, validation, conflict, not found, rate limited, server error, cancelled, malformed response, and unknown.
- Do not expose stack traces or internal server details to users.
- Do not retry every error. Retry only transient failures and safe/idempotent operations with bounded exponential backoff and jitter.
- Support cancellation for obsolete search/filter requests and screen-owned operations.
- Debounce search inputs; paginate long lists.
- Prevent duplicate taps/submissions while a request is in flight, while keeping a recovery path if the request outcome is uncertain.
- Use idempotency keys for important creates/uploads only when supported by the backend.
- Keep API schema/OpenAPI as the contract source. If a route or field is missing, document the contract gap; do not invent it.

## 10. Domain model boundaries

Models should be typed and include stable server IDs. Exact field names must match the actual API schema.

Core conceptual entities:
- User, Role, FarmerProfile, VeterinarianProfile, GoshalaProfile.
- Animal, AnimalIdentifier, Herd/Group, Ownership/Transfer.
- HealthCase, Symptom, MediaAttachment, AIAnalysisRequest, AIReport, RiskAssessment.
- HealthEvent, HealthPassportEntry, VeterinaryAssessment, Prescription, TreatmentPlan, FollowUp, RecoveryCheckIn.
- VaccinationRecord, DewormingRecord, PreventiveTask, Reminder.
- Consultation, Message, CallSession, CaseAssignment.
- Notification, CommunityHealthAlert, HerdRiskSummary.
- MilkRecord, NutritionRecord, GoshalaCareTask, ResourceRequest when confirmed in API.
- PendingOperation, SyncConflict, ConsentRecord.

Do not use one oversized model for all features. Distinguish farmer-reported, AI-generated, veterinarian-authored, and system-generated information.

## 11. Media and AI workflow

### 11.1 Media capture
- Explain camera/microphone access before requesting it.
- Validate file type, size, duration, orientation and minimum quality against server/model constraints.
- Preview and allow replacement/removal before submission.
- Compress/rescale copies for upload only if doing so preserves relevant evidence; retain originals only when policy and storage permit.
- Do not load full video or full-resolution image into memory unnecessarily.
- Use upload progress and cancellation where supported.
- Use private storage and short-lived/signed access URLs as supplied by the backend.
- Do not put public permanent media URLs into logs or analytics.

### 11.2 Analysis request
1. Select authorized animal.
2. Collect supported inputs and consent.
3. Run local format/quality checks.
4. Upload media securely and obtain server references.
5. Submit a typed analysis request through Spring Boot.
6. Display processing state without blocking unrelated navigation.
7. Receive/poll result or consume the documented real-time event.
8. Validate response schema/version.
9. Render evidence, confidence, risk, limitations, missing information and next action.
10. Save/link report to the health passport according to backend workflow.
11. Offer authorized vet handoff and show confirmed case status.

Do not assume the AI service is synchronous. Use the actual backend contract: synchronous response, job ID + polling, or WebSocket event. Do not invent one.

### 11.3 AI response handling
- Unknown fields should not crash decoding where forward compatibility is appropriate.
- Missing critical fields should result in a safe incomplete-result state.
- Distinguish model confidence from clinical certainty.
- Do not display a model score as a probability unless calibrated and defined as such.
- Unsupported/low-confidence outputs must not be coerced into a disease label.
- Emergency rules and safe escalation must remain visible even if the model service fails.

## 12. Offline-first behavior and synchronization

Offline support must be explicit by feature, not a blanket claim that everything works offline.

- Cache only data needed for supported offline journeys.
- Mark stale cached data and its last-sync time.
- Persist drafts and pending operations transactionally.
- Each pending write should record operation ID, entity reference, creation time, retry state, and safe error metadata.
- Use idempotency or deduplication to prevent duplicate animal/case/record creation.
- Use server versions/ETags/timestamps or documented conflict tokens where available.
- Do not silently overwrite newer server data.
- For conflicts, provide a safe resolution or preserve both versions for review; clinical records must not be silently merged.
- Upload large media only when connectivity and policy allow; resume only if supported.
- Retry with bounded backoff; stop retrying permanent validation/auth failures until corrected.
- Show pending, syncing, synced, failed, and conflict states.
- Never claim a health case reached a veterinarian until server acknowledgement confirms it.
- Do not promise offline AI inference unless an approved on-device model is actually included.

## 13. Real-time events and consultations

- WebSocket is for authenticated real-time updates when the backend contract enables it; REST remains available for authoritative reads and recovery.
- Handle disconnect/reconnect, token expiry, duplicate/out-of-order events, missed events and resubscription.
- Treat events as hints to refresh canonical server state, unless the event contract explicitly carries authoritative versioned state.
- Agora/WebRTC integration must follow the chosen provider's supported plan and current SDK capabilities. Do not claim a free plan supports a feature without checking its current terms and technical limits.
- Request microphone/camera permissions at call initiation.
- Handle ringing, accepted, rejected, busy, cancelled, failed, reconnecting, ended and missed-call states as applicable.
- Release audio/video resources and subscriptions on call end, failure, app backgrounding, and disposal.
- Never expose a call as connected before provider/backend confirmation.

## 14. Notifications

- FCM is the push channel defined by the project.
- A notification is not proof that the underlying action succeeded.
- Deep links must be validated, authenticated, and resource-authorized.
- Deduplicate by stable notification/event ID where provided.
- Handle foreground, background and terminated app states.
- Keep sensitive medical details out of lock-screen text by default.
- Notification permission denial must not break core app use; provide an in-app alternative where possible.
- Reminder schedules and escalation policies are server-owned unless explicitly designed otherwise.

## 15. Maps and location

- Request location only when needed for nearby vet or map functionality.
- Support manual location/area selection when permission is denied.
- Explain why location is needed and whether it is stored/shared.
- Do not continuously track location without a documented requirement and explicit permission.
- Use PostGIS/backend matching as the source of truth for distance/service-area logic when defined.
- Do not expose individual farmer locations in community-health views.
- Handle maps API quota, missing location, stale location, denied permission and network errors.

## 16. Observability and diagnostics

- Use structured, privacy-safe logs with correlation/request IDs where available.
- Never log passwords, tokens, OTPs, raw voice transcripts, signed media URLs, full health payloads or unnecessary precise location.
- Record app version, platform, operation category, request ID and sanitized failure category where allowed.
- Add crash/performance monitoring only through approved configuration and consent/privacy policy.
- Diagnostics must be removable/configurable for tests and must not crash startup.

## 17. Testing architecture

- Unit tests: validation, use cases, state transitions, mappers, retry decisions, sync conflict logic.
- Widget tests: states, forms, accessibility labels, localization, loading/error/empty behavior.
- Integration tests: login, add animal, health check, report, vet handoff, vet response, treatment/follow-up, offline retry.
- Contract tests: API DTOs and OpenAPI fixtures.
- Security tests: role/ownership assumptions, token expiry, sensitive logging, unauthorized deep links.
- Performance checks: startup, list scrolling, media memory, repeated navigation, upload and analysis states.
- Use deterministic fake clock/network/repository implementations where possible.
- No production API or real patient/animal data in routine automated tests.

## 18. Architecture decisions that must be documented

Update `Memory.md` when deciding:
- State management and navigation library.
- Local database/cache and secure-storage packages.
- API client and serialization strategy.
- Error model and retry policy.
- Upload strategy and file constraints.
- Offline data scope and conflict strategy.
- AI request/response and real-time job protocol.
- WebSocket event schema.
- Call provider and actual plan/limits.
- Localization source of truth.
- CI, build flavors, secrets and release configuration.

Each decision should include rationale, alternatives considered when material, compatibility constraints, and migration impact.
