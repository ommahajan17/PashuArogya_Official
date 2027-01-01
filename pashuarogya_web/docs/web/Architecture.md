# PashuArogya Web — Architecture and Integration

## 1. Final architecture

The web system consists of three React + TypeScript + Vite applications sharing UI, API contracts and utility packages:

```text
pashu-arogya-web/
├── apps/
│   ├── public-web/
│   ├── pharmacy-web/
│   └── admin-web/
├── packages/
│   ├── ui/
│   ├── api-client/
│   ├── auth/
│   ├── types/
│   ├── validation/
│   ├── maps/
│   ├── charts/
│   └── utilities/
└── README.md
```

This is a recommended monorepo layout consistent with the supplied web specification. Before creating or migrating repositories, inspect the current repository and preserve a sound existing structure.

## 2. Technology baseline

- Frontend: React + TypeScript.
- Build/dev tooling: Vite.
- UI: Material UI or a single consistent design system.
- Routing: React Router.
- State: use the existing sound choice; Redux Toolkit or Zustand are the documented options. Do not introduce both without a clear need.
- API: REST through the Spring Boot backend.
- Auth: Firebase Authentication SDK for React sign-in; Spring Boot verifies Firebase ID tokens using Firebase Admin SDK + Spring Security/RBAC.
- Backend: Spring Boot + Java, JPA/Hibernate where applicable.
- Database: PostgreSQL with PostGIS through the approved Supabase architecture.
- Media/documents: Supabase Storage through controlled backend-issued access.
- AI: Python + FastAPI, accessed through the backend's approved orchestration.
- Realtime: authenticated WebSocket where defined.
- Maps: Google Maps API and backend/PostGIS geo queries.
- Notifications: FCM/browser notification integration only where configured.
- API contract: Swagger/OpenAPI.
- CI/CD: GitHub Actions is the documented option; inspect existing pipeline first.
- Deployment: cloud-hosted React applications and backend; keep dev/staging/production separate.

Do not expose Supabase service-role credentials or private AI/API secrets in browser code. Browser bundles are public artifacts.

## 3. Application responsibilities

### Public web
Public, SEO-friendly product information, safety education, FAQ, contact and legal pages. No private dashboard data. Avoid loading authenticated admin/pharmacy SDKs on public routes.

### Pharmacy web
Authenticated pharmacy profile, verification status, medicine catalogue, inventory/availability, location and inquiries/notifications as supported by the backend.

### Admin web
Privileged operational console for accounts, verification, animals, cases, emergencies, community intelligence, AI monitoring, content, notifications, analytics, audit and settings.

### Shared packages
- `ui`: accessible design-system components and tokens.
- `api-client`: typed HTTP client, interceptors and normalized errors.
- `auth`: session lifecycle and route/permission helpers; never a substitute for server authorization.
- `types`: API DTOs and shared domain types generated/maintained from actual contracts.
- `validation`: shared schema/form validation where consistent.
- `maps`: reusable map components with privacy and permission boundaries.
- `charts`: accessible chart wrappers with clear metric definitions.
- `utilities`: dates, formatting, safe error text, pagination and other genuinely shared helpers.

Do not share role-specific pages or privileged state just to maximize code reuse.

## 4. Repository inspection before coding

Inspect:
- package manager and lockfile (`package-lock.json`, `pnpm-lock.yaml` or `yarn.lock`).
- Node.js version and existing React/TypeScript/Vite versions.
- workspace configuration and app/package boundaries.
- routing, state management, API client, Firebase auth/session helpers, ID-token refresh handling and permission helpers.
- design tokens, component library, accessibility, localization and responsive layouts.
- tests, lint/format configuration, CI/CD, environment variables and deployment config.
- current git status and uncommitted changes.
- backend OpenAPI schemas, endpoint permissions, DTOs, status transitions, pagination, media, WebSocket and notification contracts.

Never replace the package manager, router, UI library, state management or project structure without evidence and a documented migration plan.

## 5. Frontend layers

- **Pages/routes:** composition and route-level data loading.
- **Components:** presentational UI and interaction.
- **Feature hooks/controllers:** orchestration and UI state.
- **Domain/use-case logic:** business decisions that need client-side representation and testing.
- **Repositories/API client:** typed access to backend endpoints and normalized response/error handling.
- **DTO mappers:** convert API shapes into stable UI/domain shapes.
- **Shared packages:** common tokens, controls, types and utilities.

Do not put raw `fetch`/Axios calls in arbitrary components or duplicate business rules across apps. The backend remains authoritative for validation, workflow transitions, audit and authorization.

## 6. Routing and access control

- Separate route trees/layouts for public, pharmacy and admin apps.
- Pharmacy routes require authenticated pharmacy identity and permissions.
- Admin routes require backend-authorized admin identity and granular capabilities.
- Verification status controls actions according to backend rules.
- Handle unauthenticated, session-expired, forbidden, not-found and unavailable routes.
- Validate deep links and resource IDs.
- Do not render sensitive cached content during account switch or after logout.
- Route guards are not security boundaries; backend authorization is mandatory on every request.

## 7. Authentication and session security

- Use the official Firebase Authentication JavaScript SDK for enabled sign-in methods.
- Send the Firebase ID token as `Authorization: Bearer <Firebase-ID-token>` to protected Spring Boot APIs; Spring Boot verifies it using Firebase Admin SDK integrated with Spring Security.
- Let Firebase SDK manage ordinary ID-token refresh. Do not implement a duplicate custom refresh-token flow unless a separately approved requirement exists.
- Use Firebase SDK persistence intentionally for the browser threat model; do not store credentials or manually copied tokens in application-managed localStorage. Document the selected Firebase persistence mode and XSS risk.
- On sign-out or account switch, clear local user/profile state and sensitive cached data; handle invalid/expired tokens, disabled accounts, 401 and 403 without leaving privileged pages visible.
- Protect state-changing cookie-authenticated requests against CSRF if cookies are introduced; bearer-token APIs still require normal XSS protections.
- Apply CSP and secure headers at the hosting/backend layer where configured.
- Do not place credentials, Firebase Admin keys, database/API secrets or signing keys in Vite `VITE_*` variables; those values are bundled and publicly readable. Firebase web config is client-visible by design; security relies on provider settings, authorized domains, API restrictions where applicable and backend authorization.
- Never disable TLS/certificate validation to fix API errors.
- The backend must validate role, account status, ownership, verification and resource-level access.

## 8. API client and contracts

- Centralize base URLs and environment config.
- Use HTTPS in deployed environments.
- Use OpenAPI as the contract source when available.
- Use typed request/response DTOs; generate types where the toolchain supports reliable generation.
- Normalize errors: network, timeout, cancelled, 401, 403, validation, conflict, not found, rate limited, server failure and malformed response.
- Show user-safe errors; keep technical details in privacy-safe diagnostics.
- Apply bounded timeout/retry rules. Do not retry non-idempotent writes automatically unless idempotency is supported.
- Cancel obsolete searches and guard against stale responses.
- Use server pagination/filter/sort for large tables.
- Preserve forms after recoverable errors.
- Handle uncertain write outcomes without blindly creating duplicate records.
- Never invent API routes, fields, WebSocket events or response status codes. Log contract gaps in `Memory.md`.

## 9. Data tables and forms

- Tables should support relevant server-side search, filters, sorting, pagination and stable row identity.
- Preserve filters when returning from details where practical.
- Show loading skeleton/progress, no-results, empty-first-use, stale-data, error/retry and permission states.
- Avoid loading unbounded datasets into browser memory.
- Forms need typed validation, field-level errors, accessible labels, disabled/submitting states and confirmation for destructive/high-impact actions.
- Do not treat client validation as authoritative.
- Distinguish `unknown` availability from `out of stock`.
- Show last-updated timestamps where freshness matters.
- Do not render sample metrics as live production numbers.

## 10. Document and media handling

- Use backend-issued short-lived URLs or authenticated proxy access for private documents.
- Validate file type/size on client for UX and again on server for security.
- Show upload progress, failure, retry and cancellation where supported.
- Do not store sensitive documents in public buckets.
- Revoke/expire access according to the storage contract.
- Do not put private document URLs or sensitive metadata into analytics/logs.
- Admin verification views must show only documents the current admin is authorized to review.

## 11. Pharmacy and mobile integration

Canonical workflow:
Pharmacy registration → admin verification → pharmacy login → add medicine → set availability → Farmer mobile searches medicine → nearby pharmacy and availability → directions/call.

- Both web and mobile must use the same canonical backend medicine/pharmacy records.
- A pharmacy must not be discoverable as verified until backend status permits it.
- Display availability state and last update.
- Distinguish an inquiry from an order or confirmed reservation.
- Do not create prescription or treatment functionality in the pharmacy interface.
- Use PostGIS/backend matching for radius/distance queries where implemented.
- Location permission is optional if manual area search is available.

## 12. Admin and community intelligence integration

- Admin screens consume backend-produced clusters, model metrics and case states; the frontend does not calculate official health-cluster status independently.
- A possible cluster remains pending until the documented veterinarian/admin review workflow verifies it.
- Publishing a community warning requires authoritative server confirmation.
- Map views aggregate locality/time/species patterns and must not expose individual farmer locations.
- Emergency queues use backend urgency/status and escalation rules.
- Administrative decisions and sensitive actions must be audit logged by the backend.
- AI metrics must include the available model version, metric definition, evaluation window and sample size where exposed.
- The UI must not trigger model retraining/deployment without the approved ML pipeline and permission.

## 13. WebSocket and notifications

- Use authenticated WebSocket only where the backend contract defines events.
- Handle reconnect, token expiry, duplicate/out-of-order events and missed updates.
- Refresh canonical server state after events when needed.
- Browser notification support is optional and must degrade gracefully if unsupported/denied.
- FCM/browser notification configuration must be environment-specific.
- Deep links must be authenticated and authorized.
- Do not display sensitive health details in browser/OS notification previews by default.
- Receipt/delivery is not proof that a case action succeeded.

## 14. Maps

- Google Maps keys used in the browser are visible to users and must be restricted by origin/API/usage limits.
- Never place private server keys in frontend config.
- Handle location denied, no results, map load failure, quota errors and missing coordinates.
- Prefer PostGIS/backend for canonical distance and spatial filtering.
- Use aggregated locations for community surveillance.
- Do not track users continuously without a documented purpose and consent.

## 15. Performance, SEO and resilience

### Public website
- Use semantic HTML, metadata, descriptive titles, social preview metadata and meaningful internal links.
- Optimize images, lazy-load below-the-fold media and avoid unnecessarily large bundles.
- Do not rely on client-side-only rendering for essential public copy if SEO/initial load requires server rendering or prerendering; choose based on the actual deployment setup.
- Keep content fast, responsive and accessible.

### Pharmacy/Admin
- Code-split by application and major route.
- Lazy-load heavy maps/charts/document viewers.
- Paginate and virtualize large lists where useful.
- Debounce filters and cancel stale requests.
- Avoid expensive computations and unnecessary rerenders.
- Show clear progress and retry states.
- Avoid fake progress indicators.

## 16. Testing

- Unit: validators, mappers, permission helpers, state transitions, formatting, retry/idempotency decisions.
- Component: forms, tables, dialogs, status states, accessibility, loading/empty/error states.
- Integration: auth, role routing, pharmacy profile, medicine availability, admin verification, case queue, cluster review/publish.
- Contract: OpenAPI fixtures and typed DTOs.
- Security: XSS-safe rendering, CSRF strategy, role/ownership assumptions, deep links, token expiry, sensitive logs and upload authorization.
- E2E: pharmacy onboarding → admin verification → medicine update → mobile discoverability; admin cluster review → publish → authorized alert state.
- Use synthetic/test data. Do not use real farmer/animal health records in routine tests.

## 17. Deployment and environments

- Keep development, staging and production separate.
- Do not develop directly against production.
- Keep secrets out of source control.
- Verify environment variables and API endpoints per build/deploy environment.
- Recommended CI pipeline: lint → unit tests → build → security checks → integration tests → staging → approval → production.
- A deployment is not verified until actual pipeline and smoke-test evidence exists.
- Include rollback/recovery, logs/monitoring, backup and incident ownership in release planning.

## 18. Required decision records

Document in `Memory.md`:
- Workspace/package manager and monorepo decision.
- React/Vite/TypeScript versions.
- Material UI vs existing design system.
- Router/state management selection.
- API client, DTO generation and validation approach.
- Browser authentication/token/CSRF strategy.
- Table and chart libraries.
- Map key restrictions and privacy approach.
- Notification/WebSocket configuration.
- Environment, CI/CD and hosting decisions.
