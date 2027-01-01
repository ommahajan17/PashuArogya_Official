# PashuArogya Mobile — Phased Development and Verification Plan

## Rules for phase execution

- Work in small, reviewable vertical slices.
- Inspect the current repository before selecting the next task.
- Complete each phase's exit criteria before declaring it done.
- Do not build all screens with fake data and connect them at the end.
- Keep Farmer, Veterinarian and Goshala role flows integrated with real backend contracts as each slice is built.
- A dependency or backend contract gap must be recorded, not hidden by mock success.
- Update `Memory.md` after each meaningful work session.

## Phase 0 — Repository and contract audit

**Work**
- Inspect repository, SDK/toolchain, dependencies, routes, state management, API client, auth, storage, theme, localization, tests and CI.
- Compare existing code against all six specification files.
- Identify existing functionality to preserve.
- Obtain/inspect OpenAPI/API contracts and backend environment configuration.
- Inventory available AI endpoints, job protocol, media requirements, WebSocket events and notification payloads.

**Exit criteria**
- Baseline architecture and SDK versions recorded.
- Working build/test commands known or blockers documented.
- Screen/feature inventory mapped to current routes/files.
- API gaps and security risks recorded.
- No application code rewritten merely for stylistic preference.

## Phase 1 — Foundation and design system

**Work**
- Establish app bootstrap, environment configuration, routing, dependency registration and error handling consistent with existing project choices.
- Implement design tokens, typography, spacing, buttons, fields, cards, status badges, dialogs, loading/empty/error/offline components.
- Add localization and accessibility conventions.
- Configure linting and test structure.

**Exit criteria**
- App launches without unnecessary initialization blocking first screen.
- Shared components match `Design.md`.
- Unit/widget tests and static analysis pass for foundation.
- No secrets committed.

## Phase 2 — Onboarding, authentication and role routing

**Work**
- Splash/onboarding, language selection, role selection, login/OTP/profile as defined by backend.
- Secure token handling, refresh, expiry, logout and session recovery.
- Route Farmer, Veterinarian and Goshala to the correct experience.
- Implement permission prompts only at point of use.

**Exit criteria**
- Authentication works against real backend or limitations are explicitly documented.
- Role selection never grants server access.
- Expired/invalid sessions recover safely.
- Tests cover valid/invalid inputs, loading, server/network failure and logout.

## Phase 3 — Farmer core: animals and health passport

**Work**
- Farmer dashboard and animal list.
- Add/edit animal, details, identifiers/QR where supported.
- Health passport timeline with pagination, loading/empty/offline/error states.
- Local draft persistence and duplicate-submit protection.

**Exit criteria**
- Create/read/update follows backend permissions and contract.
- Health events retain source and timestamp.
- Network failure does not erase user input.
- Integration tests cover add animal → profile → passport.

## Phase 4 — First complete AI health-check vertical slice

**Work**
- Select animal.
- Photo capture/picker and symptom selection.
- Media quality validation, preview, upload and progress.
- Submit analysis through Spring Boot.
- Process result, display AI observations, risk/urgency, confidence/limitations, explanation and next action.
- Persist/link report to case/passport according to API.
- Handle unsupported/low-confidence/service unavailable results.

**Exit criteria**
- End-to-end path is real, not mocked.
- No definitive-diagnosis wording or unauthorized prescription.
- Emergency guidance remains visible on service failure.
- Tests cover success, poor input, timeout, malformed/incomplete response and retry.
- Media is private and authorization is verified.

## Phase 5 — Vet handoff and veterinarian case workflow

**Work**
- Vet discovery/matching using supported backend filters.
- Case creation and explicit consent to share data.
- Farmer sees confirmed status.
- Vet login/verification, case inbox, prioritization, case detail and authorized evidence viewer.
- Vet-authored assessment, diagnosis, treatment plan, follow-up and closure.
- Audit attribution and outcome capture.

**Exit criteria**
- Farmer → case → vet → professional action → passport is traceable.
- Access boundaries tested for unrelated farmer/case IDs.
- No fabricated assignment or delivery state.
- Critical/emergency cases have the documented escalation path.

## Phase 6 — Treatment, follow-up and preventive care

**Work**
- Treatment schedule from vet-authored plan.
- Reminder states, follow-up dates, recovery check-ins, post-treatment symptoms/media and outcomes.
- Vaccination/deworming/routine care calendar.
- Notification deep links and missed follow-up workflow.

**Exit criteria**
- Reminder state is distinct from completed treatment.
- Changes are synchronized and auditable.
- Duplicate notifications/writes are controlled.
- Reminder schedule sources are approved and never invented by client.

## Phase 7 — Voice, video and advanced AI input

**Work**
- Voice recording/transcript review in supported languages.
- Video capture/selection, duration/size validation, upload, processing job and result.
- Missing-information questions, multimodal evidence display and supported analysis states.

**Exit criteria**
- Actual deployed service capabilities and limits are reflected in UI.
- Permission denial and unsupported language/media are handled.
- Large media does not block UI or exhaust memory.
- AI failure never loses the reportable case.

## Phase 8 — “What Changed?”, trends and risk timeline

**Work**
- Compare current and previous observations.
- Show new/worsened/improved/unchanged/unavailable states.
- Explain risk change using available evidence.
- Support health timeline and trend visualizations.

**Exit criteria**
- Comparisons use comparable records.
- Missing baseline is shown honestly.
- No fabricated trend, probability or clinical conclusion.
- Unit tests cover missing, mismatched and conflicting history.

## Phase 9 — Goshala application

**Work**
- Goshala onboarding/profile, dashboard, shelter animal management, intake/transfer, health records, care/nutrition tasks, preventive care, vet requests and alerts.
- Staff permissions and shelter scope.

**Exit criteria**
- Shelter users access only authorized records.
- Transfers preserve history and identity rules.
- Critical care tasks and failed sync are visible.
- End-to-end shelter workflow tested.

## Phase 10 — Communications, maps, notifications and secondary features

**Work**
- WebSocket events and reconnect/recovery.
- Agora/WebRTC calls only with confirmed configuration/plan.
- FCM notification lifecycle.
- Nearby vets/maps and permission-denied fallback.
- Community alerts, herd-risk UI, milk/nutrition, pharmacy discovery and marketplace capabilities as supported by current scope and APIs.

**Exit criteria**
- Every integration has timeout/failure/reconnect handling.
- No claim of delivery/connection without provider/server confirmation.
- Community alerts are verified before dissemination.
- Community maps protect individual location privacy.
- Disabled/unconfigured integrations degrade clearly.

## Phase 11 — Offline reliability and synchronization hardening

**Work**
- Audit supported offline screens and data.
- Pending-operation queue, idempotency/deduplication, conflict handling, retry/backoff and account-switch safety.
- Upload retry/resume if supported.
- Stale-data timestamps and sync indicators.

**Exit criteria**
- Test airplane mode, connection loss during writes, app termination, restore network, expired token, duplicate retry and conflict.
- No silent data loss or duplicate critical cases.
- Offline capability is documented feature by feature.

## Phase 12 — Security, accessibility and performance hardening

**Work**
- Review tokens, logs, storage, permissions, deep links, role access, media access, consent and local cache.
- Accessibility pass: text scaling, screen reader, contrast, focus, labels and touch targets.
- Profile startup, scroll performance, memory, image/video handling, API call volume and repeated navigation.
- Resolve or document regressions.

**Exit criteria**
- Static analysis and relevant automated tests pass.
- Critical flows run on representative physical devices.
- Performance measurements include device/build mode/method and baseline.
- No known critical security/privacy issue left undocumented.

## Phase 13 — Release readiness

**Work**
- Verify production environments, endpoints, secrets, signing, permissions, versioning, crash reporting and privacy disclosures.
- Run release build, smoke tests and critical end-to-end tests.
- Document known limitations, deployment dependencies, rollback and support process.

**Exit criteria**
- Release build succeeds in the intended environment.
- Production config is verified without exposing secrets.
- Critical workflows and authorization are tested.
- Release evidence and unresolved risks are recorded.
- Only then may the release be labelled ready, and only within the scope actually verified.

## Recommended first vertical slice

Start with the smallest complete cross-role workflow:

**Farmer login → add animal → photo + symptoms → AI analysis → report/risk → connect vet → vet reviews case → vet records plan → farmer sees follow-up → health passport updated.**

This validates the core product loop before adding every advanced feature.
