# PashuArogya Web — Development Memory and Handover

This is a living log. Record verified repository facts, accepted decisions, actual test results and remaining blockers. Do not replace “not verified” with a guess.

## 1. Product identity and final scope

PashuArogya is an AI-powered preventive animal healthcare platform.

### Web applications
1. Public Website — React.
2. Veterinary Pharmacy Web App — React.
3. Admin Web App — React.

### Mobile applications (not web dashboards)
- Farmer — Flutter.
- Veterinarian — Flutter.
- Goshala — Flutter.

This is the latest finalized architecture and supersedes older documents that placed Veterinarian/Goshala in React.

## 2. Technology baseline from the supplied specification

- React + TypeScript.
- Vite.
- Material UI or one consistent design system.
- React Router.
- Redux Toolkit or Zustand, using one coherent existing choice.
- REST API through Spring Boot + Java.
- Firebase Authentication SDK for React client identity.
- Firebase Admin SDK + Spring Security verifies Firebase ID tokens.
- PostgreSQL-backed RBAC, account status, verification and resource authorization remain server-side.
- JPA/Hibernate where applicable.
- PostgreSQL/PostGIS via approved Supabase architecture.
- Supabase Storage for protected media/documents.
- Python + FastAPI for AI.
- WebSocket where documented.
- Google Maps API.
- FCM/browser notifications where configured.
- Swagger/OpenAPI.
- Docker/Git/GitHub/Postman/GitHub Actions are listed project tools; inspect current implementation before assuming they are configured.

## 3. Source documents

Use these supplied project documents:
- `PashuArogya_Website_Developement_Full_Details.pdf`
- `PashuArogya_Information_Details.pdf`
- `PashuArogya_Features_List.pdf`
- `PashuArogya_System_Architecture.pdf`
- `PashuArogya_Technology_Stack.pdf`
- `PashuArogya_AIML_Specification(Refercence_DataSet).pdf`
- `Existing_Systems_Comparison_With_PashuArogya.pdf`
- Supplied PashuArogya web/mobile UI references.

The website development specification defines the web scope, app navigation, pharmacy flows, admin functions, vertical slices and phased implementation. If the original source is not available in the working repository, use the attached/indexed copy; do not claim repository inspection without evidence.

## 4. Current web source package state — audited 28 December 2026

The currently delivered web-only package is `PashuArogya-Web-Only.zip`. It contains `frontend/` and web-specific documentation only. It does **not** contain the Spring Boot backend or Flutter applications.

Verified source inventory in this package:
- `apps/admin-web`: 55 TypeScript/TSX source files.
- `apps/pharmacy-web`: 75 TypeScript/TSX source files.
- `apps/public-web`: 34 TypeScript/TSX source files.
- `packages/types`: shared TypeScript contract package.
- npm workspace root with `package-lock.json` and per-app Vite configuration.
- Development ports: Public 5173, Admin 5174, Pharmacy 5175. Ports are strict to prevent silent fallback.
- Node.js reported in the audit environment: `v22.16.0`; npm: `10.9.2`.

Source-level status:
- Public website: informational UI exists. Contact form is explicitly preview-only and does not persist or submit inquiries.
- Pharmacy portal: substantial UI and demo/local behavior exist. Its legacy authentication and dashboard routes do not match the current Spring Boot contract; Firebase Web authentication and a shared authenticated API client are not yet wired.
- Admin portal: substantial UI exists and the existing Analytics page is now reachable at `/analytics`; sample-data behavior remains. Firebase Web authentication, role bootstrap, API client and route guards are not yet wired.
- Shared TypeScript types have been added for the observed backend response envelope, identity/role/status values, page responses, admin users and a subset of pharmacy contracts. These are a starting contract, not generated types and not proof of API integration.

Verification limits:
- JSON/package-lock structure and source/configuration inventory were inspected.
- `npm ci` could not complete in the audit environment because package-registry DNS returned `EAI_AGAIN`; dependencies are not present in this package.
- Therefore lint, TypeScript, production builds and browser tests have **not** been verified in this package.
- No frontend unit/component/E2E test suite is currently configured.
- Backend, Firebase, Supabase, FCM, public inquiry persistence and live API integration are outside this web-only package and remain unverified.
- Production domains, hosting, keys and environment values are not supplied; do not add real secrets to Vite variables.

Use `../integration/WEB_BACKEND_INTEGRATION_AUDIT.md` and `../integration/WEB_BACKEND_API_MATRIX.md` as the source-level gap register. When the actual backend folder is placed beside this `frontend/` folder, re-check its current OpenAPI/DTOs and migrations before wiring or changing any route.

## 5. Critical product rules

- Public Website, Pharmacy and Admin are separate React surfaces.
- Veterinarian and Goshala operational interfaces remain Flutter mobile.
- Pharmacy maintains medicine availability; it does not prescribe or authorize treatment.
- Spring Boot is the authoritative business API and authorization layer.
- Never expose private keys, service-role credentials or AI secrets in browser bundles.
- Community clusters require veterinarian/admin verification before publishing alerts.
- Community maps must not expose identifiable individual farmer/animal locations.
- AI metrics must be real and versioned; unreviewed feedback must not trigger model deployment.
- Health-related content must follow approved veterinary review.
- Do not invent API routes, fields, statuses, role permissions or test results.

## 6. Session log template

### YYYY-MM-DD — Task title
- Goal:
- Repository/branch:
- Files inspected:
- Root cause/decision:
- Files changed:
- Behavior preserved:
- Commands run:
- Exact results:
- Tests/builds not run and why:
- Security/privacy review:
- Performance evidence:
- Known blockers:
- Next smallest safe task:

## 7. Decision log template

For each important decision:
- ID/title:
- Status: proposed / accepted / superseded.
- Context:
- Decision and rationale:
- Alternatives considered:
- Compatibility impact:
- Security/performance impact:
- Migration/rollback:
- Date and evidence:

Record decisions about monorepo/workspaces, package manager, UI system, router, state management, auth/CSRF, API client, DTO generation, table/chart packages, maps, notifications, hosting and CI/CD.

## 8. API/integration contract register

| Capability | Source | Status | Verify |
|---|---|---|---|
| Auth/login/refresh/logout | OpenAPI/backend | Not verified | Token/cookie contract, expiry, CSRF, revocation |
| Pharmacy registration | OpenAPI/backend | Not verified | Required fields, verification states |
| Pharmacy profile/documents | OpenAPI/storage | Not verified | Upload rules and private access |
| Medicine catalogue | OpenAPI/backend | Not verified | DTOs, search, pagination, status enum |
| Availability update | OpenAPI/backend | Not verified | Canonical status, last-updated, audit |
| Farmer mobile discovery | OpenAPI/mobile integration | Not verified | Same canonical records and location query |
| Admin users/verification | OpenAPI/backend | Not verified | Granular permissions and audit |
| Cases/emergency queue | OpenAPI/backend | Not verified | Statuses, urgency, privacy fields |
| Community clusters/alerts | OpenAPI/backend/PostGIS | Not verified | Review/publish transition |
| AI models/metrics/errors | AI/backend contract | Not verified | Metric definitions, versions, evaluation windows |
| Content management | OpenAPI/backend | Not verified | Review/version/publish rules |
| WebSocket | Backend contract | Not verified | Authentication and event schema |
| Browser notifications | Hosting/backend/FCM | Not verified | Permission, payload, deep-link rules |
| Maps | Google Maps/PostGIS | Not verified | Key restrictions, quotas, privacy |

## 9. Release evidence checklist

- [ ] Repository and toolchain inspected.
- [ ] Lint and TypeScript checks pass.
- [ ] Unit/component tests pass.
- [ ] Critical integration/E2E tests pass.
- [ ] Public site routes, SEO metadata and legal links verified.
- [ ] Pharmacy registration/verification/catalogue/availability flow verified.
- [ ] Mobile discovery reflects canonical pharmacy availability.
- [ ] Admin role/permission/verification flows tested.
- [ ] Community cluster verification and alert publication tested.
- [ ] AI monitoring shows real, versioned metrics.
- [ ] Security review covers auth, CSRF/XSS, role access, media, maps and logs.
- [ ] Keyboard/accessibility/responsive review complete.
- [ ] Production build/configuration verified.
- [ ] Deployment/rollback/monitoring/backup plan recorded.

## 10. First next action

Inspect the real web repository and record package manager, versions, workspace, existing routes, auth strategy, API/OpenAPI contracts, tests and baseline build results. Then implement the first vertical slice from `Phases.md`: pharmacy registration → admin verification → medicine availability → Farmer mobile discovery.
