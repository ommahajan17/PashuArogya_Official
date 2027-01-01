# PashuArogya Web Integration Roadmap

This roadmap applies only to the React Public, Pharmacy and Admin applications. The Flutter apps and Spring Boot backend will be combined from their separate folders later.

## Stage 1 — Merge and baseline

- Place `frontend/` beside the existing backend and Flutter folders.
- Preserve any existing project changes; do not overwrite backend/mobile files.
- Install dependencies with `npm ci`.
- Run lint, TypeScript checks and production builds.
- Fix only reproducible source/dependency issues.

## Stage 2 — Shared browser API/auth foundation

- Inspect the actual backend OpenAPI, controllers, DTOs, token filter and CORS configuration.
- Add Firebase Web SDK with public client configuration supplied through environment variables.
- Implement one typed API client that attaches a fresh Firebase ID token when required.
- Map the exact success/error/page DTOs.
- Handle expiry, 401/403/409/422/429, network failures and timeouts.
- Do not build authorization rules solely in React; Spring Security remains authoritative.

## Stage 3 — Pharmacy vertical slice

- Replace legacy `/api/pharmacy/auth/*` cookie login assumptions with Firebase sign-in and `/api/v1/identity/*`.
- Load the persisted Pharmacy role/profile from the backend.
- Wire only endpoints that exist and have matching DTOs.
- Reconcile missing profile-document, catalogue ownership, general inquiry, sales, temporary closure and support-ticket requirements with backend changes before presenting them as operational.
- Persist inventory changes on the server before updating the visible state.
- Prove that availability shown to Farmer mobile comes from canonical backend inventory records.

## Stage 4 — Admin vertical slice

- Add Firebase authentication, `/identity/me` bootstrap and an Admin route guard for presentation.
- Wire user list, status, verification and analytics overview to actual DTOs.
- Add backend-authorized Admin endpoints for any missing case, animal, document-review, metrics or notification capabilities. Never weaken existing owner/case authorization just to make an Admin screen load.
- Show sample/demo data only in a clearly marked development mode.
- Record every privileged mutation with backend audit evidence.

## Stage 5 — Public website

- Keep public informational content static unless CMS-driven content is explicitly needed.
- Connect published content/verified community alerts only to public-safe endpoints.
- Add a validated, rate-limited, privacy-aware contact submission endpoint or an approved form provider before enabling real submission.
- Review claims about animal health and AI with approved project content.

## Stage 6 — Shared system integration

- After the Flutter source is merged, verify shared roles and cross-client workflows.
- Confirm Farmer mobile discovery and Pharmacy web stock use the same backend source of truth.
- Verify admin review and pharmacy status changes propagate correctly to mobile clients.
- Verify notifications and deep links across clients where supported.

## Stage 7 — Acceptance and deployment

- Add frontend unit/component tests and browser E2E coverage.
- Test every protected role and negative authorization case against real backend test infrastructure.
- Run lint, typecheck, production builds and accessibility/responsive checks.
- Configure deployment domains, HTTPS, CORS, environment variables and secret management.
- Record test evidence and remaining limitations; do not call the system production-ready until acceptance criteria pass.
