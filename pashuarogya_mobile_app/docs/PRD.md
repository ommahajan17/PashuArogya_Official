# PashuArogya Mobile — Product Requirements Document (PRD)

**Product:** PashuArogya — AI-Powered Preventive Animal Healthcare Platform  
**Scope:** Flutter mobile applications for Farmer, Veterinarian, and Goshala roles  
**Status:** Authoritative mobile development baseline  
**Audience:** Human developers, AI coding agents, QA engineers, designers, and reviewers

## 1. Purpose and authority

This document defines what the PashuArogya mobile applications must do. Read `Architecture.md`, `Rules.md`, `Phases.md`, `Design.md`, and `Memory.md` alongside it before implementation.

When documents appear inconsistent:
1. Preserve the latest explicitly finalized PashuArogya mobile decision recorded here.
2. Keep the product scope and safety requirements in this PRD.
3. Keep technical boundaries in `Architecture.md`.
4. Never silently invent an endpoint, backend capability, AI capability, data field, or clinical rule.
5. Record unresolved conflicts in `Memory.md` and stop only the affected implementation until the contract is verified.

## 2. Product definition

PashuArogya helps farmers identify possible animal-health concerns earlier, understand urgency, receive safe preliminary guidance, maintain a digital animal health passport, monitor changes, follow preventive care, and connect with qualified veterinarians. It also supports veterinarian case workflows and Goshala/shelter animal management.

The mobile product is a connected care lifecycle:

**Observe → Report → Analyze → Assess Risk → Explain → Guide Safely → Connect Veterinarian → Treat → Follow Up → Monitor Recovery → Prevent → Check Herd Risk → Community Intelligence → Verified Alert → Continuous Health Record**

AI is a decision-support system, not a veterinarian replacement.

## 3. Mobile applications and roles

### 3.1 Farmer app
Primary user experience. Farmers may have limited technical familiarity, variable connectivity, and preference for local-language or voice-assisted interaction.

Core capabilities:
- Register, sign in, verify identity/contact as configured by the backend, and manage profile.
- Choose supported language (initially English, Hindi, Marathi where translations and voice services are actually available).
- Add, edit, view, and manage multiple animals.
- Store species, breed, age/date of birth or estimated age, sex, identification, ownership, and other fields defined by the backend.
- View animal profile and digital health passport.
- Start health checks using photo, short video, selected symptoms, voice description, and available animal/history data.
- Review input quality and missing information before submission.
- View preliminary AI observations, confidence/limitations, risk level, reasons, next safest action, and veterinary escalation guidance.
- Create/share a structured case with an authorized veterinarian.
- Find veterinarians and view distance, availability, specialization, consultation modes, and service area where supported by real data.
- Request/manage consultations, chat, audio/video calls where configured, and view status.
- View veterinarian-authored diagnosis, prescription, treatment plan, and follow-up. The farmer app must not convert AI suggestions into prescriptions.
- Manage vaccination, deworming, routine check, treatment, and follow-up reminders.
- Submit recovery check-ins and compare current observations with prior records.
- View “What Changed?” summaries based only on available comparable evidence.
- View herd-level observations, community alerts, and maps only when authorized and privacy-protected.
- Record milk/nutrition information where defined in the current mobile specification.
- Discover pharmacies and manure marketplace features only as backed by the finalized scope and real backend contracts.
- View notifications, pending offline actions, sync state, help, privacy controls, and settings.

### 3.2 Veterinarian app
Professional workflow; all clinical actions must be attributable to the authenticated veterinarian and auditable.

Core capabilities:
- Professional registration/profile and verification status.
- Login and secure session management.
- Availability, service area, animal species supported, specialization, and consultation modes.
- New case inbox and prioritized emergency queue.
- Filter/sort cases by status, urgency, assignment, date, and other supported fields.
- Review authorized animal profile, health passport, history, symptoms, media, voice transcript, AI observations, confidence, risk rationale, missing information, and prior treatments/consultations.
- Accept, reject with reason, assign, escalate, and update case status according to backend workflow.
- Communicate with farmer by supported chat/audio/video/call flows.
- Enter professional assessment, diagnosis, notes, treatment plan, prescription, follow-up, and case outcome.
- Mark AI output as useful, incorrect, incomplete, or requiring review where the backend supports structured feedback.
- Track recovery and case closure.
- View own notifications and audit-relevant actions.

The mobile client must not independently authorize professional actions; the backend verifies role, credential/verification status, case access, and permissions.

### 3.3 Goshala app
Shelter/cow-shelter operational experience. It is not an Admin or Pharmacy interface.

Core capabilities:
- Goshala onboarding/profile and authorized staff access.
- Manage shelter, animal records, intake/transfer, animal identification, and animal location/group.
- Monitor animal health, preventive care, treatment, nutrition, and care activities.
- Record care tasks, feeding/nutrition observations, vaccination/deworming, treatment, and follow-up as supported.
- View health alerts, urgent cases, reminders, and reports.
- Request veterinary support and share an authorized animal case.
- Manage resource/support requests and volunteers where supported.
- View shelter-level counts and operational summaries from backend data.
- Preserve history for transferred animals and prevent duplicate records where identity matching is supported.

### 3.4 Out-of-scope mobile roles
- Pharmacy management and inventory administration remain in the React web application.
- Admin and disease-surveillance administration remain in the React web application.
- Public website and content/blog pages are web scope.
- Do not place privileged Admin/Pharmacy web-only workflows into mobile unless a later approved requirement explicitly changes scope.

## 4. Product outcomes

The mobile apps should:
- Reduce friction in reporting animal-health concerns.
- Keep animal records organized and retrievable.
- Help users recognize urgency without implying a guaranteed diagnosis.
- Reduce repeated explanation by providing a structured AI-to-veterinarian handoff.
- Keep cases moving through consultation, treatment, follow-up, and recovery.
- Work reliably under intermittent rural connectivity.
- Give users clear feedback about upload, analysis, synchronization, and case status.
- Preserve trust through privacy, consent, transparent limitations, and traceable clinical decisions.

Do not claim measured outcomes until they have been evaluated.

## 5. User journeys

### 5.1 First launch and onboarding
Splash/brand screen → onboarding slides → language selection → role selection → role-specific authentication → profile completion → required verification/consent → role dashboard.

Rules:
- Keep startup lightweight; do not hold the first usable screen for nonessential work.
- Do not request all permissions at launch.
- Explain a permission at the moment its feature needs it.
- Preserve onboarding progress safely when practical.
- Never allow role selection on the client to grant server permissions.

### 5.2 Farmer creates an animal
Dashboard → My Animals → Add Animal → details and optional image/ID → validation → save → animal profile → health passport.

Rules:
- Show field-level errors and retain user-entered data on recoverable failure.
- Avoid duplicate submission.
- Use server-issued identifiers as canonical IDs.
- Clearly distinguish required, optional, unknown, and estimated values.

### 5.3 Farmer completes AI health check
Select animal → select available inputs (photo/video/voice/symptoms) → capture/upload → quality checks → symptom and history review → missing-information questions if returned by AI/backend → consent and submit → processing state → preliminary report → risk/urgency and explanation → safe guidance → monitor or connect veterinarian → save to health passport.

Rules:
- Inputs may be used individually or together when supported.
- Display only capabilities actually available from the deployed AI service.
- If analysis is unsupported, low confidence, or input quality is poor, explain the limitation and offer a safe next action.
- Emergency indicators must not be hidden behind a normal loading flow.
- AI reports are preliminary, never a definitive diagnosis or an autonomous prescription.

### 5.4 AI-to-veterinarian handoff
AI report → choose contact/consultation → consent to share relevant records/media → structured case created → matching/assignment → vet receives animal details, symptoms, media, transcript, AI observations, risk, confidence, history, prior treatment, missing information, and farmer concern as permitted → case status updates → consultation → professional plan → follow-up.

Rules:
- Show what information will be shared.
- Share only authorized data.
- A submitted case must have a visible status and retry/recovery path.
- Do not report that a veterinarian has accepted until confirmed by the backend.

### 5.5 Treatment and recovery
Vet-authored plan → treatment schedule → reminders → farmer check-in and optional media/symptoms → comparison with baseline → escalation if worsening or follow-up missed → vet confirmation/outcome → health passport updated.

Rules:
- Only authorized professional instructions are represented as prescriptions.
- A reminder is not proof that medicine was administered.
- Distinguish farmer-reported progress from vet-confirmed recovery.

### 5.6 Preventive care
Animal profile → preventive calendar → vaccination/deworming/routine check due → notification → record completion or reschedule → update passport.

Rules:
- Schedule details must come from approved configuration, veterinarian advice, or backend rules.
- Do not invent vaccine schedules or dosing.

### 5.7 Veterinarian case workflow
Login → verification/role check → case queue → case detail → review evidence/history → contact farmer → record assessment/diagnosis/plan → set follow-up → monitor status → close with outcome.

### 5.8 Goshala workflow
Login → shelter dashboard → intake/manage animal → health monitoring and care tasks → alerts/reminders → request veterinary support → record treatment/follow-up → reports.

## 6. Screen inventory and feature mapping

Screen names may be refined during implementation, but every implemented route must map to a requirement and an acceptance test.

### Shared
- Splash/launch, onboarding, language selection, role selection.
- Login, OTP/verification if backend supports it, profile completion, session expired.
- Notification inbox/detail, settings, language, privacy/consent, help/about.
- Loading, empty, offline, error, access denied, not found, maintenance/update states.

### Farmer
- Home dashboard.
- My Animals list, add/edit animal, animal details, animal ID/QR, health passport.
- AI Health Check start, photo capture/gallery, video capture/gallery, voice recording/transcript review, symptom checklist, review inputs, processing, report, missing questions, unsupported/low-confidence result.
- What Changed? comparison and health risk timeline.
- Preventive calendar, reminders, vaccination/deworming records.
- Find veterinarian, vet profile, availability, consultation request/status.
- Chat and audio/video consultation if enabled.
- Treatment plan, medicine schedule (vet-authored only), recovery check-in, follow-up.
- Community alerts/map and herd risk if enabled and authorized.
- Milk/nutrition records, pharmacy discovery, manure marketplace only when included in the finalized feature scope and supported by APIs.
- Profile, offline queue/sync status, notification settings.

### Veterinarian
- Vet dashboard, case inbox, emergency queue, filters.
- Case detail, animal passport/history, AI report, media viewer.
- Farmer contact/chat/call.
- Professional assessment, diagnosis, prescription, treatment plan, follow-up, outcome and closure.
- Availability, profile, credentials/verification status, notifications, settings.

### Goshala
- Goshala dashboard, shelter profile, animal list/details, add/intake/transfer.
- Animal health passport, health alerts, preventive care, nutrition/care tasks.
- Veterinary request and case status.
- Volunteer/resource request where enabled.
- Reports, notifications, profile/settings.

## 7. Priorities

### P0 — first production vertical slice
- Authentication and server-enforced role handling.
- Farmer animal CRUD and animal profile.
- Health passport foundation.
- AI health check with photo + symptoms, submission state, report and safe result handling.
- Risk/urgency display and AI limitations.
- Veterinarian discovery/connection and structured case handoff.
- Veterinarian case inbox and authorized case review.
- Professional assessment and treatment/follow-up record.
- Notifications for essential case updates.
- Secure API/media access.
- Local persistence, failed submission recovery, and sync visibility.
- Automated tests and release build verification.

### P1 — core completeness
- Video input and analysis where deployed.
- Voice input, transcript correction, and supported-language handling.
- “What Changed?” and health risk timeline.
- Preventive care calendar and reminders.
- Consultation chat/audio/video where configured.
- Goshala operations.
- Milk/nutrition records.
- Maps, community alerts, QR passport, and pharmacy discovery where backed by approved APIs.

### P2 — advanced intelligence
- Animal-to-herd risk propagation.
- Preventive risk forecasting.
- Advanced community health map and privacy-controlled clustering.
- Veterinarian feedback and AI performance insights.
- Advanced analytics and marketplace enhancements.

Priority is not permission to omit safety, privacy, testing, or architectural requirements from lower-priority features.

## 8. Functional requirements

Every requirement must be implemented through real state and real service contracts, not decorative UI.

- **FR-AUTH:** Users can authenticate and end sessions; tokens are stored securely and server permissions are authoritative.
- **FR-ROLE:** Farmer, Veterinarian, and Goshala experiences are role-specific. Unauthorized routes and records are inaccessible.
- **FR-ANIMAL:** Authorized users can create/read/update permitted animal records; ownership and transfer rules are server-validated.
- **FR-PASSPORT:** Health events appear in a chronological, traceable record with source and timestamp.
- **FR-MEDIA:** Capture, preview, validate, compress where safe, upload, retry, cancel where possible, and report upload state.
- **FR-AI:** Submit supported evidence, show processing state, parse a versioned response, handle unsupported/low-confidence output, and retain report provenance.
- **FR-RISK:** Present risk category, urgency, supporting evidence, confidence/limitations and next action when supplied by the service.
- **FR-EMERGENCY:** Critical signs or backend emergency classification surface a clear urgent action and do not imply that an alert has been delivered unless confirmed.
- **FR-VET-HANDOFF:** Authorized sharing creates a traceable case and displays confirmed assignment/status.
- **FR-CONSULT:** Consultation lifecycle and communication states are visible and consistent with server state.
- **FR-TREATMENT:** Treatment/prescription content is attributable to a veterinarian; changes are auditable.
- **FR-FOLLOWUP:** Follow-ups, recovery check-ins, and missed follow-ups are recorded and surfaced.
- **FR-PREVENTION:** Reminders support due/overdue/completed/rescheduled states and avoid duplicate notifications.
- **FR-TREND:** Comparisons use comparable observations and show unavailable data rather than fabricate a trend.
- **FR-GOSH:** Goshala users manage only authorized shelter records and operations.
- **FR-NOTIFY:** Notifications deep-link to an authorized screen, tolerate expired sessions, and deduplicate where required.
- **FR-OFFLINE:** Supported reads and drafts remain accessible offline; pending writes have explicit sync state and conflict handling.
- **FR-ACCESSIBILITY:** Support scalable text, screen readers, adequate touch targets, contrast, and understandable error messages.
- **FR-LOCALIZATION:** No user-facing strings are hardcoded outside the localization system; missing translations have a documented fallback.
- **FR-AUDIT:** Sensitive actions and clinical decisions are recorded by the backend; the mobile app must not fabricate audit events.

## 9. Non-functional requirements

- **Performance:** Lightweight startup; first usable screen as early as possible; no artificial waits; smooth scrolling and animations; avoid blocking UI isolate.
- **Reliability:** No silent loss of submitted data; bounded timeouts; controlled retry; idempotency for retried writes where supported.
- **Security:** TLS, secure token storage, least privilege, server-side authorization, secure media access, safe logging.
- **Privacy:** Clear consent and purpose; minimum necessary data; revocable sharing where supported; privacy-preserving community views.
- **Maintainability:** Feature modules, typed models, repository/service boundaries, consistent error model, tests, documented decisions.
- **Compatibility:** Use the repository's actual Flutter/Dart SDK, Android/iOS toolchains, lockfiles, and package constraints. Never upgrade the toolchain casually.
- **Connectivity:** Handle offline, slow, intermittent, and restored network conditions.
- **Observability:** Safe diagnostic logs, crash reporting only if approved, no tokens or sensitive health data in logs.
- **Scalability:** Paginated lists, bounded media, efficient local caches, backend-driven filtering, and independent AI-service latency handling.

Targets must be measured on representative devices and recorded in release evidence; do not invent successful benchmark results.

## 10. Acceptance criteria for a feature

A feature is complete only when:
1. It matches this PRD and the approved design.
2. It uses the real service/repository contract or is explicitly marked as a temporary mock in development.
3. Loading, success, empty, validation, failure, offline, and retry states are handled as applicable.
4. Authorization and privacy have been considered.
5. Unit/widget/integration tests appropriate to the feature pass.
6. Formatting, static analysis, and relevant builds have been run.
7. No existing feature regresses.
8. Accessibility and localization are checked.
9. `Memory.md` is updated with evidence and remaining gaps.

## 11. Product safety boundaries

- No autonomous veterinary diagnosis claims.
- No AI-generated medicine/antibiotic prescription.
- No treatment/dose recommendation unless it is an authorized, veterinarian-authored record or approved veterinarian-reviewed content.
- Do not suppress urgent professional referral because the model confidence is low.
- Low confidence or unsupported conditions must produce an honest limitation and safe next step.
- A possible community cluster is not a confirmed outbreak. Community warnings require the documented veterinarian/admin verification workflow.
- AI predictions and veterinarian-confirmed decisions must remain visibly distinct.

## 12. Definition of Done

The mobile app is not “production ready” because the screens look complete. Production readiness requires tested end-to-end workflows, secured backend contracts, verified role access, privacy and consent behavior, resilient offline/sync handling, crash-free representative test runs, build/signing configuration, release checklist, monitoring strategy, and documented unresolved risks. Never claim any of these without evidence.
