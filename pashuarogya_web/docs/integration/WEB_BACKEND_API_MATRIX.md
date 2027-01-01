# Web Client ↔ Spring Boot API Mapping

**Backend base path:** `/api/v1`. All protected routes require `Authorization: Bearer <Firebase ID token>` after the browser client is migrated to Firebase Authentication. Success responses are `ApiResponse<T>`; errors are `ApiErrorResponse`. This web-only package does not include the backend source. The route inventory below was prepared against the separately supplied backend snapshot during the audit; when the backend folder is added to the same repository, re-check `backend/docs/API_CONTRACTS.md`, its current Java DTOs and OpenAPI output before implementation. Do not treat this matrix as a substitute for the live backend contract.

## 1. Pharmacy web

| Pharmacy UI capability | Current frontend behavior | Existing backend contract | Compatibility / work required |
|---|---|---|---|
| Sign up / sign in / restore / sign out | `pharmacyAuthService.ts` calls `/api/pharmacy/auth/register`, `/login`, `/me`, `/logout`; with no API base it falls back to browser-local demo accounts. | `POST /identity/register`, `GET /identity/me`; Firebase ID token verification. No custom password/cookie auth endpoints. | **Incompatible.** Add Firebase Web SDK auth, send ID token, create role mapping with `requestedRole: PHARMACY`; remove legacy cookie auth path for production. Demo auth must remain explicitly demo-only. |
| Pharmacy profile | Frontend captures many profile/license fields. | `GET /profiles/me`, `PUT /profiles/pharmacy`. DTO fields: name, ownerName, phone, email, address, licenseNumber, openingTime, closingTime, emergencyAvailable, latitude, longitude. | Partial. Add an approved schema/DTO/storage workflow for pharmacist registration, license issue/expiry, issuing authority, business/GST registration, pharmacist council data and private verification documents. |
| Dashboard | Calls `/api/pharmacy/dashboard`. | No aggregate dashboard route. Available component reads: `/pharmacy/inventory`, `/pharmacy-requests`, `/notifications`, `/profiles/me`, `/identity/me`, `/medicines`. | **Incompatible route.** Either compose supported APIs client-side or add a documented/authorized aggregate endpoint. Do not use fabricated payloads as live data. |
| Medicine discovery/catalogue | UI has medicine catalogue, create/edit/archive, images and pricing. | `GET /medicines`; `POST /admin/medicines` is Admin-only catalogue creation. | Partial. Pharmacy-owned medicine listing/image/price CRUD is not in current contract. Pharmacy must not call Admin-only catalogue endpoint. Decide whether catalogue is global and Admin-managed or extend the domain. |
| Inventory | UI uses pharmacy-specific records and local updates. | `GET /pharmacy/inventory`; `PUT /pharmacy/inventory/{medicineId}` with quantity/reason. Backend derives availability status. | Partial. Map UI quantities/status to returned backend fields; do not let client choose authoritative status. Persist every edit before updating UI. |
| Farmer requests | UI supports general farmer inquiries and availability replies. | `GET/POST /pharmacy-requests` and status update, but this workflow is tied to an existing veterinarian-authored prescription. | Not equivalent. Add a separately specified general inquiry workflow if required; do not classify it as a prescription request. |
| Prescriptions | UI has prescription request list, response and dispensing statuses. | Pharmacy requests can be created only by Farmer/Goshala against existing active prescription; pharmacy can move REQUESTED→ACCEPTED/REJECTED→READY→COMPLETED/CANCELLED. | Partial. Reconcile exact enum/status UI and DTO fields; dispensing and sale records are not the same as request state. Need explicit dispensing/inventory transaction policy and endpoints. |
| Sales / revenue | Frontend contains SalesView and local sales records. | No sales/POS/revenue API in current backend contract. | Missing. Requires approved sales/dispensing accounting model, schema, endpoints, audit and reconciliation; avoid showing sample revenue as real. |
| Location / hours | Frontend captures address, coordinates, weekly/temporary hours. | Profile DTO supports address, coordinates, openingTime, closingTime, emergencyAvailable. | Partial. Weekly schedule, holidays and temporary closure require additional data model and operations if required by UI. |
| Notifications | Frontend currently mutates read state locally or reports unconnected state. | `GET /notifications`, `PATCH /notifications/{notificationId}/read`, `PUT /notifications/preferences`. | Supported in part. Add bearer token and DTO mapping; no bulk-read route is listed. |
| Support tickets | Frontend help/support forms and local tickets. | No support-ticket endpoint. | Missing. Add backend persistence, validation, rate limits, attachment/security policy and Admin queue if needed. |
| Account/security settings | Frontend can change local demo credentials. | Backend identity is Firebase-managed; no custom username/password update route. | Incompatible. Use Firebase supported account actions and server-side profile data; remove local credential change from production mode. |

## 2. Admin web

| Admin UI capability | Existing backend support | Compatibility / work required |
|---|---|---|
| Admin authentication and route authorization | Firebase ID token verification and persisted ADMIN role checks exist in backend. React Admin app has no Firebase SDK, auth provider or route guard. | Add Firebase Web SDK integration and an authorization bootstrap using `/identity/me`. Every mutation must still be checked server-side. |
| User directory | `GET /admin/users?role=&verificationStatus=&page=&size=` returns `Page<AdminUserResponse>`. | Wire list, filters and pagination. Current sample records must be replaced after API tests. |
| Account status | `PATCH /admin/users/{userId}/status` with `AccountStatusUpdateRequest`. | Wire, require confirmation, show server response, handle 409/403 and audit. |
| Organization verification | `PATCH /admin/users/{userId}/verification` with status and reviewNotes. | Status update exists, but detailed verification dossier/document endpoints are absent. Extend with secure documents/review records before treating UI document review as real. |
| Dashboard | `GET /admin/analytics/overview` returns summary counts and role totals. | Can support headline cards after DTO mapping. Current graphs and recent activity still use sample datasets. |
| Detailed analytics | Only overview aggregation endpoint listed. | Add approved time-series/region/AI/vet metrics endpoints if UI requires them; define metric provenance. |
| Animals | No Admin-authorized animal directory/detail route listed; normal animal operations are owner scoped. | Add privacy-filtered Admin endpoints with granular permissions and audit; do not reuse owner endpoints or weaken role checks. |
| Health cases/emergency | Normal `GET /health-cases` is restricted to FARMER/GOSHALA/VETERINARIAN. Admin assignment action exists at `/admin/health-cases/{caseId}/assignment`. | Add purpose-limited Admin case queue/detail endpoints and status/clinical data disclosure rules. Do not expose full medical data by default. |
| Veterinarian/Goshala/Pharmacy review | Generic Admin user list and verification/status update exist. | Need role-specific profile details, secure verification documents and review history endpoints. |
| Community health | Review queue, cluster review, verified alert publish and public alert GET routes exist. | Map UI to exact DTOs and authorized status commands; not currently wired. |
| Content management | `/content`, `/content/me`, submit, admin review and publish routes exist. | Connect through backend DTOs; ensure content health claims use approved review. |
| Notifications | `/notifications` provides the current user's notifications. | Not a platform-wide admin broadcast endpoint. Need explicit bulk/targeted notification admin contract if UI requires it. |
| Contact inquiries | No endpoint. | Add a privacy-aware contact submission and Admin queue or external provider integration. |
| AI monitoring | AI jobs/reports are exposed for relevant workflows; no complete Admin model-performance/control endpoints. | Build read-only operational metrics only where reliable metrics exist; model deployment/retraining requires a separate approved pipeline. |
| Settings / audit | Audit records exist internally; not all UI settings/log read APIs are listed. | Add explicitly scoped Admin read endpoints and audit setting mutations. |

## 3. Public website

| Feature | Current state | Required action |
|---|---|---|
| Product information, stakeholder pages, AI safety explanation | Static public content. | No backend required unless CMS-driven content is approved. Verify claims against approved content and veterinary safety policy. |
| Published content | Backend exposes `GET /content` for published content. | Optional future CMS wiring; not required for static pages. |
| Published community alerts | Backend exposes `GET /community/alerts`. | Optional public data block; keep aggregated and approved only. |
| Contact form | UI explicitly reports local preview validation only and no personal data is stored/sent. | Add a secure public inquiry API or approved external form service before enabling real submission. |
| Pharmacy portal CTA | Default dev URL is `http://localhost:5175`; uses `VITE_PHARMACY_PORTAL_URL` override. | Set the full deployed HTTPS URL for every production build. |

## 4. Shared contract rules

- Prefix: `/api/v1` (not `/api`).
- Auth: Firebase ID token bearer header (not a custom PHP-style session/cookie login).
- Success: `success`, `message`, `data`, `timestamp`, `requestId`.
- Error: `timestamp`, `status`, `code`, `message`, `path`, `requestId`, `fieldErrors[]` (`field`, `code`, `message`).
- Roles and verification/account states are server-owned.
- Do not automatically retry non-idempotent writes.
- For large lists, use backend pagination and filters.
- Do not expose JPA entities or private clinical/document data.
