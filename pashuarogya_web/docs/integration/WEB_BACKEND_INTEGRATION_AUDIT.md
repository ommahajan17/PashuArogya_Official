# PashuArogya Web Source Audit and Backend Integration Gap Register

**Audit source:** the uploaded `PashuArogya.zip` web workspace. A separately supplied Spring Boot backend snapshot was inspected only as an API-contract reference; it is deliberately **not included** in this web-only deliverable.
**Audit date:** 28 December 2026.
**Status:** source-level web audit and backend compatibility review. No live credentials or connected Firebase/Supabase/PostgreSQL services were supplied for acceptance testing.

## 1. What was actually supplied

The web ZIP contains a React workspace with three Vite apps (`public-web`, `pharmacy-web`, `admin-web`), a minimal shared `packages/types` package, six web project documents and visual assets. It does **not** contain the Flutter `mobile/` project or the Spring Boot source folder. The latest separate backend ZIP was available in the conversation workspace and has been included in the combined archive. The Flutter source is not available in the uploaded web ZIP or the searched Library files; therefore this package cannot honestly be called a three-client merged workspace.

The original web ZIP included Git metadata. It is intentionally excluded from this distributable archive; web source files and web documentation are preserved. The archive contains no Spring Boot backend and no Flutter application.

## 2. Web source inventory

| Surface | Source inventory | Current state observed |
|---|---:|---|
| Admin web | 55 TS/TSX files | UI is present; pages use sample data and local state; no API calls, Firebase client, or route authentication guard found. |
| Pharmacy web | 75 TS/TSX files | Full UI is present; local demo data/auth fallback exists; the backend service uses legacy routes incompatible with the supplied backend. |
| Public web | 34 TS/TSX files | Informational pages are present; contact form is explicitly preview-only and does not transmit data. |
| Shared types | 1 TS file before this update | Previously contained only a generic health-status interface; expanded with current API envelope, identity, role, pharmacy profile and inventory types. |

## 3. Critical findings and corrections made

### Corrected in this package

1. **Port collision:** Admin and Pharmacy Vite configs both used port `5174`, but the Public website's pharmacy link defaulted to `http://localhost:5175`. Pharmacy now uses `5175` with `strictPort`; Admin remains `5174`; Public uses `5173`.
2. **Analytics route:** Admin already contained an `AnalyticsPage`, but `/analytics` redirected to the dashboard. The route now renders the existing page; `/reports` redirects to `/analytics`. The page's metrics remain sample data.
3. **Stale Pharmacy README:** its previous status said the directory was a placeholder even though a substantial UI existed. It now documents actual code and the current backend mismatch.
4. **Frontend workspace operations:** added root dev scripts for all three web apps, a combined lint/typecheck/build script, and a Node engine requirement. Removed the root `test` command because no web workspace currently defines an automated test script.
5. **Shared types:** added backend-aligned generic API envelopes, error details, page shape, roles/statuses, identity/admin users, health payload, pharmacy profile request and inventory result types.
6. **Current integration guidance:** added this audit and an API mapping document.

### Not changed because a safe implementation needs a new integration decision or missing dependency/source

- No Firebase Web SDK is installed or configured in either Pharmacy or Admin.
- No shared authenticated API client is present.
- Admin remains sample-data driven; no app-level admin login or server authorization flow is wired.
- Pharmacy's existing auth methods still call `/api/pharmacy/auth/*` and use cookie credentials; the current backend uses Firebase ID bearer tokens and `/api/v1/identity/*`.
- Pharmacy dashboard client calls `/api/pharmacy/dashboard`; no such endpoint exists in the supplied backend.
- The Pharmacy UI supports more data/actions than the backend DTOs/endpoints (documents, catalogue ownership, generic inquiries, sales, temporary closure, support tickets and aggregate dashboard).
- Public contact form has no persistent backend/provider integration. Its preview-only messaging is truthful and was preserved.
- Flutter app source was not supplied, so no Flutter files or mobile integration were modified.

## 4. Backend contract reference (not included in this ZIP)

A separately supplied Spring Boot snapshot was inspected during the audit to compare current API paths and DTO shapes. The backend package is intentionally excluded from this web-only archive. The route inventory used here must be revalidated against the actual backend folder when the user combines the projects; inspect its current `docs/API_CONTRACTS.md`, Java DTOs/controllers and OpenAPI output. The separately inspected backend snapshot used Java 21, Spring Boot 4.2.1, Maven Wrapper, PostgreSQL/PostGIS and Flyway V1–V4. The separate Python/FastAPI model service, WebSocket/STOMP, WebRTC/Agora negotiation and Google Maps route/geocoding/ETA integration were not included as completed deployable components in that snapshot.

## 5. Security findings

- Admin pages are not protected by Firebase auth or route guards in the present web source. Backend authorization must remain authoritative.
- Pharmacy demo accounts and mock data are browser-side presentation fixtures, not acceptable identity or stock systems. The `VITE_API_BASE_URL` path currently switches to legacy backend calls that do not match the current API contract.
- Firebase Web config may be browser-visible, but Admin SDK credentials, service-role keys, database passwords, AI service keys and private tokens must never be embedded in Vite variables or bundles.
- Pharmacy registration currently captures document/license metadata that the backend `PharmacyProfileRequest` does not accept. A migration, document metadata table/storage endpoints, DTO validation and Admin review flow are required before those fields can be treated as persisted.
- No authenticated Admin case/animal endpoints are listed in the current backend contract; the normal `/health-cases` controller permits FARMER/GOSHALA/VETERINARIAN and excludes ADMIN. Do not call it from the Admin page or weaken the authorization to make the screen load.

## 6. Verification evidence

- ZIP CRC/integrity of uploaded web archive: passed.
- Web project structure/package scripts/source routes: inspected.
- Backend route inventory and relevant Java controllers/DTOs: inspected.
- Node: `v22.16.0`; npm: `10.9.2` in the audit environment.
- Vite's official guide states Node.js `20.19+` or `22.12+` is required; the audit Node version satisfies this baseline.
- `npm ci --no-audit --no-fund --verbose`: **blocked** because package registry DNS requests returned `EAI_AGAIN` and the command timed out.
- Frontend build: attempted but **not validated** because dependency installation did not complete; TypeScript then reported missing `vite/client` and `node` type definitions. These errors are consequences of incomplete node_modules, not evidence that the application source itself compiles or fails.
- No frontend automated tests are configured.
- Maven `clean verify`, Flyway against PostgreSQL/PostGIS, Firebase, Supabase and live FCM were not run in this audit environment.

## 7. Release conclusion

This deliverable is a **web-only source package**: the three React applications, their npm workspace/shared TypeScript package, and web-specific documentation. It contains no backend or Flutter source. It is not a completed or production-certified integration. The next implementation must add Firebase Web Auth and a typed API client, wire supported Pharmacy/Admin APIs, extend backend contracts for missing capabilities, and later test the combined Flutter + web + backend repository after those source folders are provided together.
