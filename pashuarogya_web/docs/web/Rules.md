# PashuArogya Web — Mandatory Engineering Rules

These rules apply to all human developers and AI coding agents working on the public website, Pharmacy web app and Admin web app.

## 1. Required workflow

For every task:
1. Read `README.md`, `PRD.md`, `Architecture.md`, `Design.md`, `Phases.md`, `Rules.md` and `Memory.md`.
2. Inspect repository files, package manager/lockfile, current branch and git diff/status.
3. Inspect related route, component, API contract, state and tests before editing.
4. Reproduce the issue or describe the intended behavior and acceptance criteria.
5. Plan the smallest safe change and identify security, data and regression risks.
6. Implement with the existing architecture and shared design system.
7. Run formatter, lint/typecheck, relevant tests and affected app build.
8. Review the final diff and nearby workflows.
9. Record actual commands/results and update `Memory.md`.

If a command cannot run, report the exact environmental blocker. Never pretend verification happened.

## 2. Scope rules

- Public website, Pharmacy and Admin are React web surfaces.
- Farmer, Veterinarian and Goshala operational apps are Flutter mobile.
- Do not recreate mobile role dashboards as web apps unless the project owner explicitly changes the approved architecture.
- Pharmacy manages profile and availability; it does not prescribe treatment.
- Admin moderates and operates the platform but does not replace professional veterinary decisions.
- Keep the three web surfaces separated by routing, auth and responsibility.
- Reuse shared UI/API/types where appropriate; do not build one giant, permission-mixed dashboard.

## 3. Code quality

- Use TypeScript strictly; avoid `any` as an escape from typing.
- Follow the existing lint/format conventions and lockfile.
- Keep components focused; avoid god components, duplicated business logic and over-abstraction.
- Keep API calls out of arbitrary render paths.
- Avoid effects for state derivation when a direct calculation is sufficient.
- Clean up event listeners, timers, WebSocket subscriptions and async work.
- Prevent stale responses from overwriting newer search/filter state.
- Use stable IDs/keys; never use array indices as keys for mutable lists.
- Handle rejected promises and cancellation deliberately.
- Keep dependencies minimal and compatible.
- Do not upgrade React, Vite, TypeScript, Node, router, UI library or package manager casually.
- Never disable lint/type checks, remove tests, or hide warnings merely to get a green result.
- Do not silently rewrite repository structure.

## 4. UI/UX rules

- Follow `Design.md` and the supplied PashuArogya reference materials.
- Use centralized design tokens and shared components.
- Make public pages responsive and operational dashboards usable on desktop/tablet.
- Every interactive control must perform a real action or be clearly disabled/not yet available.
- Do not ship decorative buttons, fake charts, sample production counts or placeholder success messages.
- Tables/forms must support appropriate loading, empty, no-results, validation, failure, permission, stale-data and retry states.
- Use accessible labels, keyboard navigation, visible focus, semantic headings and dialogs.
- Never communicate risk or status through color alone.
- Confirm destructive/high-impact actions.
- Preserve form data after recoverable failures.
- Keep localization-ready strings outside components where practical.
- Avoid horizontal overflow, tiny text, excessive motion and unnecessary UI complexity.

## 5. Security and privacy

- Browser bundles are public. Never put secrets, Supabase service-role keys, private AI credentials, database credentials or signing keys into frontend code or `VITE_*` variables.
- Use HTTPS in deployed environments.
- Firebase Authentication verifies client identity; backend Spring Security/RBAC is authoritative for role, verification, account status and resource access.
- Client-side route guards and disabled buttons are not security.
- Enforce resource-level authorization on every backend request.
- Use Firebase SDK browser persistence deliberately and document the XSS threat model; let Firebase manage token refresh. If cookie sessions are separately introduced, document and enforce CSRF protections.
- Do not place long-lived secrets in localStorage by default.
- Protect cookie-authenticated mutations against CSRF.
- Do not disable TLS validation.
- Escape/render untrusted text safely; avoid unsafe HTML injection.
- Validate files on both client and server.
- Keep private documents/media in protected storage and use backend-authorized access.
- Do not log Firebase ID tokens, OTPs, Firebase Admin credentials, private URLs, sensitive health records or unnecessary precise locations.
- Minimize personal information in tables, maps, exports and notification previews.
- Audit sensitive admin actions through backend mechanisms.
- Keep dev/staging/production data and credentials separate.

## 6. Veterinary and AI safety

- Do not market PashuArogya as an autonomous diagnosis or treatment platform.
- Public content must say AI provides preliminary assistance and does not replace a qualified veterinarian.
- Do not add medicine prescriptions, doses or antibiotic recommendations to the Pharmacy app.
- Admin content affecting animal health must be veterinarian-reviewed according to the approved workflow.
- AI model metrics must not be invented. Show real version/window/sample-size context where available.
- A possible health cluster is not a confirmed outbreak.
- Do not publish a community alert until the documented vet/admin verification workflow succeeds.
- Community maps must not expose identifiable individual farmer/animal locations.
- Keep farmer-reported, AI-generated, veterinarian-authored and system-generated data distinguishable.
- Do not silently edit or delete clinical history.
- Never let frontend calculations override backend emergency/case states.

## 7. API and state integrity

- Use actual OpenAPI/backend contracts; do not invent routes, fields, event types or status transitions.
- Normalize API errors and show user-safe messages.
- Use bounded retries only for transient and safe/idempotent operations.
- Never automatically repeat consequential creates or actions without idempotency support.
- Preserve form input after recoverable errors.
- Handle 401, 403, validation, conflict, rate limit, timeout and server failure distinctly.
- Do not display a successful state until the backend confirms it.
- Do not fabricate delivery, assignment, verification or publication.
- Keep pagination and filters server-driven for large data sets.
- Show freshness timestamps for availability and operational data.

## 8. Pharmacy-specific rules

- Verification status gates pharmacy capabilities and discoverability.
- Show medicine availability as `IN_STOCK`, `LOW_STOCK`, `OUT_OF_STOCK` or `UNKNOWN` when those are the canonical backend values.
- Unknown is not equivalent to out of stock.
- Show last-updated data and avoid claiming current availability when stale.
- Availability is not a prescription, purchase or treatment authorization.
- Do not invent checkout, payment, stock reservation or order fulfilment workflows.
- Ensure mobile and web read the same canonical records.
- Keep pharmacy documents private and access-controlled.

## 9. Admin-specific rules

- High-impact operations require permission checks, validation, clear confirmation and audit.
- Do not expose full health records to every admin role unless permitted.
- Emergency queues must reflect backend state.
- Cluster verification and alert publishing require server confirmation.
- Do not use individual precise coordinates in community-facing data.
- AI feedback is not permission to retrain/deploy a model immediately.
- Content publication must follow the approved review workflow.
- Avoid casual hard deletion of accounts/clinical history; use backend retention/deactivation rules.
- Audit screens must not allow editing or fabricating audit events.

## 10. Performance and accessibility

- Split code by app and major route.
- Lazy-load heavy charts, maps, media/document viewers.
- Debounce search and cancel obsolete requests.
- Paginate/virtualize large lists where needed.
- Optimize image sizes and avoid unnecessarily large bundles.
- Use semantic HTML, keyboard access, focus management and screen-reader labels.
- Check zoom and responsive behavior at common breakpoints.
- Measure performance rather than claiming improvements by intuition.
- Public pages should have meaningful titles/meta descriptions and optimized assets.
- Do not introduce SSR/prerendering without assessing existing hosting and SEO requirements.

## 11. Testing and delivery

Minimum relevant checks:
- Formatter.
- ESLint.
- TypeScript typecheck.
- Unit/component tests.
- Relevant integration/E2E tests.
- Build each affected app.
- Inspect git diff/status.
- Security review for auth, access, media, XSS/CSRF and logs.
- Check responsive and keyboard behavior.

Report exact results. A successful build does not prove security, correctness or production readiness.

## 12. Mandatory task report

After every coding task, report:
1. Goal/root cause.
2. Files changed.
3. Behavior changed and preserved.
4. Commands actually run and exact results.
5. Tests/builds not run and why.
6. Security/privacy implications.
7. Performance evidence if measured.
8. Remaining issues and next action.
9. `Memory.md` update.

Do not claim “perfect,” “zero errors,” “secure,” or “production-ready” without evidence.
