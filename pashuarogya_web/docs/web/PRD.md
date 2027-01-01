# PashuArogya Web — Product Requirements Document

**Status:** Master web development baseline  
**Scope:** Public Website + Veterinary Pharmacy Web App + Admin Web App  
**Frontend:** React + TypeScript + Vite  
**Shared platform:** Spring Boot/Java, Firebase Authentication for client identity, Firebase Admin SDK + Spring Security for ID-token verification, server-side RBAC, PostgreSQL/PostGIS via Supabase, Supabase Storage, Python/FastAPI AI, WebSocket, Google Maps API, FCM/browser notifications where configured.

## 1. Authority and scope

This document follows the supplied `PashuArogya_Website_Developement_Full_Details` and the finalized project architecture.

The web ecosystem contains three React surfaces:
1. **Public Website** — public product education, trust, help and legal information.
2. **Veterinary Pharmacy Web App** — pharmacy profile, medicine catalogue and availability management.
3. **Admin Web App** — platform operations, verification, moderation, community health intelligence, AI monitoring, content, analytics, security and audit.

The following roles are **mobile Flutter applications**, not web dashboards: Farmer, Veterinarian and Goshala. Preserve the source documents' functional requirements, but place veterinarian and Goshala operational workflows in their approved mobile surfaces. Pharmacy and Admin remain authenticated web applications.

When a detail is not defined in an available API contract, do not invent it. Document the gap in `Memory.md`.

## 2. Product goals

- Explain PashuArogya clearly and responsibly to public visitors.
- Help visitors understand the end-to-end animal health workflow and access the appropriate mobile experience.
- Let verified veterinary pharmacies keep their medicine availability accurate for discovery from the Farmer mobile app.
- Give administrators a controlled operational view of accounts, verifications, cases, community warnings, AI performance, content, analytics and audits.
- Connect web and mobile experiences through shared backend contracts and identity/authorization.
- Maintain trust through privacy, explicit AI limitations, traceability and safe operational workflows.

## 3. Final system boundary

```text
WEB (React + TypeScript + Vite)
├── Public Website (public)
├── Pharmacy Web App (authenticated pharmacy role)
└── Admin Web App (privileged, authenticated admin role)

MOBILE (Flutter)
├── Farmer
├── Veterinarian
└── Goshala

All clients → Spring Boot REST API / documented WebSocket
                 ├── Firebase ID-token verification + Spring Security/RBAC
                 ├── PostgreSQL + PostGIS via approved Supabase architecture
                 ├── Supabase Storage for controlled media
                 ├── Python + FastAPI AI service integration
                 ├── FCM/browser notifications where configured
                 └── Google Maps/geo integrations where enabled
```

React clients must not access privileged tables or AI services directly using secrets. Spring Boot is the authoritative business API and access-control layer.

## 4. Public Website

### 4.1 Purpose
- Explain the product and its value.
- Educate farmers, veterinarians, Goshalas and pharmacies about their relevant experience.
- Explain AI health assistance, safety and limitations.
- Explain veterinary services, prevention, health records and community health intelligence.
- Provide app access/download links only when the actual release URLs exist.
- Provide help, FAQ, contact and legal information.

It is not an operational dashboard and must not expose private animal, farmer, case, pharmacy, or AI data.

### 4.2 Navigation
- Home
- About
- How It Works
- AI Health
- For Farmers
- For Veterinarians
- For Goshalas
- For Pharmacies
- Safety & Trust
- Community Health
- Help / FAQ
- Contact

Footer:
- Privacy Policy
- Terms & Conditions
- Cookie Policy
- AI Disclaimer
- Data Policy
- Contact

### 4.3 Home page
Hero copy defined in the source specification:
- Heading: **“Smarter Animal Health. Earlier Care. Better Outcomes.”**
- Supporting message: PashuArogya combines animal photos, videos, symptoms, voice and health history to provide preliminary AI health assistance and connect farmers with veterinary professionals.
- Primary CTA: Get Started.
- Secondary CTA: Learn How It Works.

Do not make unsupported claims such as guaranteed diagnosis, guaranteed recovery, “first in India,” or “only platform.” Use only verified download/access destinations.

### 4.4 Product story
Explain the complete lifecycle:
Report → Analyze → Understand Risk → Get Guidance → Connect Vet → Treat → Follow Up → Prevent.

### 4.5 AI explanation and safety
Explain:
- Inputs may include photo, video, voice, symptoms and animal health history, depending on service support.
- AI may identify possible observations, estimate risk, highlight changes and organize evidence.
- Results are preliminary decision support.
- AI does not guarantee a diagnosis, independently prescribe medicines, replace a professional examination, authorize antibiotics or independently confirm outbreaks.
- Serious cases require professional veterinary help.
- Community health patterns remain possible clusters until veterinarian/administrator verification.
- Voice support/languages are described only if the deployed service actually supports them.

### 4.6 Stakeholder pages
- **Farmers:** AI health checks, animal health passport, veterinary access, preventive care, milk/nutrition, Goshala/pharmacy discovery and community alerts as available.
- **Veterinarians:** structured cases, AI-to-vet handoff, animal history, consultations, professional treatment and follow-up through the mobile app.
- **Goshalas:** animal intake, shelter requests, health passports and transfers through the mobile app.
- **Pharmacies:** medicine availability, store profile and farmer discovery.

### 4.7 FAQ topics
- Is PashuArogya a veterinarian? No.
- Can AI prescribe medicine? No.
- Can farmers upload video? Yes, where the deployed workflow supports it.
- Can farmers speak instead of typing? Yes, where voice services and the selected language are supported.
- Can users maintain animal history? Yes, according to permissions and service availability.
- Can a Health Passport move with an animal? Only through authorized transfer and permissions.
- Can the system identify local health patterns? It may identify possible patterns that require veterinary/administrative verification before community alerts.

### 4.8 Contact and legal
- Contact/help form with validation, consent/privacy disclosure, submission state and spam/rate-limit handling as supported.
- Privacy, Terms, Cookie Policy, Data Policy and AI Disclaimer pages.
- Legal content must be approved for actual deployment; do not invent legal guarantees or imply formal legal review.

## 5. Veterinary Pharmacy Web App

### 5.1 Purpose
Allow verified veterinary pharmacies/medical stores to maintain their profile and current medicine availability so farmers can discover availability through the Farmer mobile app.

**Important boundary:** medicine availability is not a prescription and does not authorize treatment. The app must not diagnose, prescribe or recommend medicine independently.

### 5.2 Registration and verification
Workflow:
Pharmacy registration → organization details → owner/authorized contact → mobile/email verification according to backend → business details → documents → location → admin review → pharmacy dashboard when approved.

Statuses from the source specification:
- `PENDING`
- `UNDER_REVIEW`
- `VERIFIED`
- `REJECTED`
- `SUSPENDED`

The exact state transition rules and permitted actions must match backend contracts.

### 5.3 Pharmacy navigation
- Dashboard
- Medicines
- Inventory
- Farmer Requests
- Profile
- Location
- Notifications
- Settings
- Help
- Logout

### 5.4 Dashboard
Show real backend-derived values:
- Medicines listed.
- In stock / low stock / out of stock counts.
- Availability updates today.
- Farmer inquiries/requests, if the feature is enabled.

Numbers in specification examples (such as 142 medicines) are illustrative only and must never be shipped as live data.

### 5.5 Pharmacy profile
Fields supported by the source specification:
- Pharmacy name.
- Owner/contact person.
- Phone and email.
- Address and location.
- Operating hours.
- Emergency availability.
- Veterinary pharmacy type.
- Verification status.
- Documents.

Use server validation and preserve fields after recoverable errors.

### 5.6 Medicine management
Authorized pharmacy users can:
- Add and edit medicine records.
- Search/filter medicines.
- Update stock status and availability.
- Set last-updated information from authoritative system time.
- Remove/deactivate listings according to the backend's audit/retention rules.

Medicine record concepts:
- Medicine name.
- Generic name.
- Category.
- Form.
- Strength.
- Availability/stock status.
- Last updated.
- Pharmacy reference.

Availability values defined in the source:
- `IN_STOCK`
- `LOW_STOCK`
- `OUT_OF_STOCK`
- `UNKNOWN`

Do not add dosing, treatment recommendations, prescription creation or unrestricted controlled-medicine workflows unless a separate approved requirement and compliant backend contract explicitly define them.

### 5.7 Inventory and availability integrity
- Make stock/availability changes easy to understand and fast to update.
- Display when availability was last updated.
- Make stale/unknown information visible.
- Prevent duplicate submits and accidental bulk changes.
- Ask for confirmation before destructive actions.
- Distinguish an inquiry/request from a confirmed order or transaction; do not invent an e-commerce checkout workflow.
- Farmer mobile search must consume the same canonical pharmacy/medicine data via backend APIs.

### 5.8 Location
- Use PostGIS/backend queries for nearby pharmacies, radius and location filtering when implemented.
- Google Maps can display results and directions where configured.
- Request browser location only after explaining its purpose.
- Provide manual area/address search when location permission is denied.
- Do not expose private pharmacy contact/location details until the business's visibility policy allows them.

### 5.9 Notifications
Show profile verification, admin messages, medicine availability reminders, farmer inquiries and account-status changes where supported. Notification receipt is not proof that an action succeeded.

## 6. Admin Web App

### 6.1 Purpose
Central platform control for verification, moderation, health surveillance, AI monitoring, content management, security and operational analytics.

Admin screens are privileged. The backend must authorize every action. Hiding a menu item is not security.

### 6.2 Admin navigation
- Dashboard
- Users
  - Farmers
  - Veterinarians
  - Goshalas
  - Pharmacies
- Animals
  - Animal Records
  - Health Passports
  - Transfers
- Health Cases
  - All Cases
  - High Risk
  - Emergency
  - AI Processing
  - Closed
- Veterinary
  - Verification
  - Availability
  - Performance
  - Complaints
- Goshala
  - Verification
  - Requests
  - Capacity
  - Transfers
- Pharmacy
  - Verification
  - Pharmacies
  - Medicine Availability
- Community Intelligence
  - Health Clusters
  - Map
  - Verification
  - Alerts
- AI
  - Models
  - Predictions
  - Performance
  - Errors
  - Feedback
- Content
  - Diseases
  - Symptoms
  - First Aid
  - Preventive Care
  - Languages
- Notifications
- Analytics
- Audit Logs
- System Settings
- Profile
- Logout

Only expose modules enabled by the backend and deployment. If a feature is not implemented, show it as unavailable to authorized administrators rather than using fake content.

### 6.3 Admin dashboard
Answer: “What is happening across PashuArogya right now?”

Possible real-data metrics:
- Users, animals, active cases.
- High-risk and emergency cases.
- Verified veterinarians.
- Goshalas and pharmacies.
- Possible health clusters.
- Pending verifications.

All counts in source examples are mock illustrations, not expected production values. Metrics must show timeframe, source and last-updated state where relevant. Charts must support loading, empty, stale and error states.

### 6.4 User management
- Search users and filter by role/status.
- View authorized profile and account activity.
- Review submitted documents.
- Verify, activate, suspend or reject where authorized.
- Manage permissions only through approved backend capabilities.
- Record reason for consequential actions when required.
- Never casually delete clinical history; retention and deactivation rules must be backend-controlled and auditable.

### 6.5 Veterinarian verification
Workflow:
Registration → documents → qualification/registration review → approve/reject with reason → backend status update → access to authorized professional functions.

Do not let an unverified veterinarian access cases or clinical actions merely because they can log in.

### 6.6 Goshala verification
Review organization details, documents, location and capacity; approve/reject according to the backend workflow. Retain a traceable decision history.

### 6.7 Pharmacy verification
Review business details, documents and location; approve/reject/suspend according to policy. Verification changes must be reflected in pharmacy access and public/mobile discoverability through backend state.

### 6.8 Health case administration
Display only authorized fields such as case ID, animal reference, species, privacy-controlled locality, risk, AI confidence, assigned veterinarian, status, created time and last update.

Filters from source:
- Risk: Low, Moderate, High, Emergency.
- Lifecycle: Open, Assigned, Consultation, Treatment, Follow-up, Closed.

Admin monitoring must not replace the veterinarian's professional judgment. Access to case details should be restricted and audited.

### 6.9 Emergency monitoring
Provide a dedicated priority queue. Make unassigned/escalated cases visible. Cases must not silently disappear from operational monitoring. Any escalation timer/threshold must be configured and owned by the backend; do not invent timing rules in the frontend.

### 6.10 Community Health Intelligence
Workflow:
Individual cases → time/location/symptom/species analysis → possible cluster → administrator/veterinarian review → verified alert → target area → farmer notification.

Admin map may show aggregated case counts, symptoms, possible clusters, species patterns, trends and alerts. It must not expose unnecessary personal data or precise individual farmer/animal locations.

Cluster review should support:
- Cluster ID.
- Case count.
- Species.
- Aggregated locality.
- Time window.
- Common pattern.
- Review status.
- Verify, reject, or request veterinary review actions where the API supports them.

Only verified alerts may be published through the documented workflow. Use careful wording such as “verified livestock health warning in your area”; do not state that a disease outbreak is confirmed unless an authorized authority has established that status.

### 6.11 Animal-to-herd intelligence
Where supported, show animal → household/herd → similar animals → herd risk, with actions such as review herd, contact farmer, recommend veterinary inspection and monitor other animals. Use authorized access and avoid exposing records across unrelated households.

### 6.12 AI monitoring
Admin AI dashboard should monitor, where the AI service exposes these data:
- Model and version.
- Prediction counts/status.
- Performance metrics.
- Errors and failure categories.
- Feedback and vet-confirmed outcomes.
- False-positive/false-negative analysis.
- Model drift/performance trends.
- Evaluation and retraining status.

Do not label an AI model “working” merely because an endpoint responds. Display metric definitions, sample sizes, evaluation windows and model versions. Do not retrain/deploy models directly from unreviewed mobile feedback; require the approved ML release pipeline and evaluation gates.

### 6.13 Content management
Manage approved disease/condition descriptions, symptoms, veterinarian-reviewed first-aid content, preventive-care content and language/localization resources.

- Draft/review/publish/archive states should follow backend workflow.
- Content affecting animal health must have author/reviewer, version, timestamps and audit history where supported.
- Never allow unreviewed user text to become official veterinary guidance.
- Avoid editing content in ways that rewrite historical clinical records.

### 6.14 Notifications
Admin can manage or review platform notifications and approved community alerts only as allowed by the backend. Targeting, delivery and escalation rules must not be invented in the client.

### 6.15 Analytics
Separate platform, health, AI, veterinarian and community analytics. Use privacy-preserving aggregation, time-range filters, clear definitions and export controls where approved. Analytics are operational support, not proof of clinical effectiveness unless formally evaluated.

### 6.16 Audit logs
Search/filter by time, actor, role, action, entity and outcome where the backend exposes them. Protect logs against unauthorized modification. The client must not fabricate audit records or expose secrets.

### 6.17 System settings
Expose only documented settings. High-impact settings require appropriate permissions, validation, confirmation and audit. Keep environment secrets and deployment credentials out of the UI and database records visible to general admins.

## 7. Authentication, roles and route protection

- Public website pages are public unless a specific endpoint requires protection.
- Pharmacy app requires an authenticated pharmacy account and approved capabilities.
- Admin app requires the backend-admin role and appropriate granular permissions.
- Verification status gates professional/business capabilities according to backend policy.
- Server-side Spring Security/RBAC is authoritative. Firebase Authentication verifies identity; the backend database remains authoritative for roles, account status, verification and resource permissions.
- Client route guards are a usability layer only.
- Expired/invalid Firebase ID tokens, disabled accounts, revoked access where detected, 401, 403 and unverified states must be handled clearly; Firebase SDK manages normal token refresh.
- Deep links and resource IDs must be validated; the backend must authorize resource access.

## 8. Functional requirements

- **WEB-PUBLIC:** Public pages explain product, workflows, AI limitations, help, contact and legal policies without exposing private data.
- **WEB-PHARMACY-AUTH:** Pharmacy registration/login and verification status follow the documented auth contract.
- **WEB-PHARMACY-PROFILE:** Authorized pharmacy users manage profile, documents and location.
- **WEB-MEDICINE:** Pharmacy users maintain medicine catalogue and availability with accurate timestamps.
- **WEB-AVAILABILITY:** Farmer mobile app consumes the same backend availability records.
- **WEB-ADMIN-USER:** Authorized admins search and manage accounts with auditable state transitions.
- **WEB-VERIFY:** Veterinarian, Goshala and pharmacy verification workflows are traceable.
- **WEB-CASES:** Admin monitors cases and emergencies without overriding veterinary clinical decisions.
- **WEB-COMMUNITY:** Possible clusters require human review before publishing alerts.
- **WEB-AI-OPS:** AI model/prediction/performance/error/feedback views use real metrics and versioned provenance.
- **WEB-CONTENT:** Health guidance content is reviewed and versioned.
- **WEB-ANALYTICS:** Metrics use clear definitions, filters, privacy controls and truthful empty/error states.
- **WEB-AUDIT:** Sensitive administrative actions are auditable through backend records.
- **WEB-SECURITY:** Role, ownership and action permissions are enforced by the backend.
- **WEB-RESILIENCE:** Forms, tables, uploads and maps handle network errors, stale state, empty state and retry.
- **WEB-ACCESSIBILITY:** Keyboard, screen-reader, contrast, zoom and responsive behavior are supported.

## 9. Non-functional requirements

- Responsive desktop-first operational dashboards that remain usable on tablet and smaller screens; public site fully responsive.
- Accessible keyboard navigation, focus indicators, labels, semantic structure and adequate contrast.
- Typed API contracts and consistent error handling.
- Paginated/searchable tables for large collections.
- No fabricated dashboard data in production.
- Secure media/document access.
- Clear auditability for privileged operations.
- Environment separation: development, staging and production.
- Safe observability without sensitive data leakage.
- Maintainable shared UI/API/type packages.
- Production deployment must be backed by build, test, configuration and security evidence.

## 10. Definition of Done

A web feature is complete only when:
1. It matches this PRD and `Design.md`.
2. It uses real APIs or is explicitly marked as a development-only mock.
3. Authorization, privacy and audit implications are addressed.
4. Loading, empty, validation, failure, permission and retry states are implemented as applicable.
5. Relevant tests, formatting, linting and build checks are run.
6. No related workflow regresses.
7. The feature is keyboard-accessible and responsive.
8. `Memory.md` records verified status and remaining gaps.
