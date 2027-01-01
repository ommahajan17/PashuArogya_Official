# PashuArogya Web — Phased Development Plan

Work in small, verifiable vertical slices. Inspect the actual repository and API contracts before implementation. Complete exit criteria before marking a phase done.

## Phase 0 — Repository and contract audit
- Inspect Node/package manager, React/TypeScript/Vite versions, lockfile, workspace structure, routing, state, auth, UI, tests, CI and deployment.
- Inspect backend OpenAPI and role/verification/status contracts.
- Map existing routes and features; identify code to preserve.
- Record API gaps and security risks in `Memory.md`.

**Exit:** baseline documented; commands known; no unverified implementation claims.

## Phase 1 — Web foundation
- Establish workspace/apps/packages if the current repository does not already have a suitable structure.
- Configure TypeScript, Vite, routing, linting, formatting, testing and environment separation.
- Implement shared design tokens, buttons, forms, tables, dialogs, alerts, loading/empty/error/permission states.
- Build typed API client, normalized errors and auth boundaries.

**Exit:** all app shells build; shared UI is accessible; secrets are absent; tests/typecheck pass.

## Phase 2 — Public website
- Home, About, How It Works, AI Health, stakeholder pages, Safety & Trust, Community Health, FAQ, Contact and legal pages.
- Responsive navigation, footer, SEO metadata, optimized assets and contact form states.
- Use cautious, accurate AI/safety wording.

**Exit:** every public route works on mobile/desktop, legal links are present, no private data is exposed, links/CTAs are verified.

## Phase 3 — Pharmacy registration and verification
- Pharmacy registration/profile, contact verification if supported, document submission, location, verification status and login.
- Admin review workflow and backend status transitions.

**Exit:** pending/under-review/verified/rejected/suspended states reflect backend truth; unverified users cannot access prohibited capabilities.

## Phase 4 — Pharmacy catalogue and availability
- Dashboard, medicine list, search/filter, add/edit/deactivate, stock state, last updated, location, notifications and farmer inquiries if supported.
- Integrate canonical data consumed by Farmer Flutter app.

**Exit:** end-to-end pharmacy → backend → mobile availability flow works; no fake stock counts; failure/retry and stale data are clear.

## Phase 5 — Admin foundation and identity management
- Admin authentication, dashboard shell, user list/search/filter, profile detail, account status, role-aware permissions.
- Verification queues for veterinarians, Goshalas and pharmacies (Goshala/vet operations remain mobile; verification is admin web).

**Exit:** backend permissions enforced, high-impact actions auditable, pagination and errors handled.

## Phase 6 — Animal and health-case operations
- Animal records/passport views, all/high-risk/emergency/AI-processing/closed case queues, case detail and filters.
- Emergency monitoring and status freshness.

**Exit:** actual backend case state displayed; no unauthorized exposure; emergency items cannot silently disappear.

## Phase 7 — Community health intelligence
- Cluster list/detail, aggregated map, verification/rejection/request-vet-review, alert creation/publishing and status history.
- Integrate PostGIS/backend outputs.

**Exit:** possible cluster is not represented as confirmed outbreak; only verified workflow can publish alerts; map privacy is tested.

## Phase 8 — AI administration
- Models/versions, predictions, performance metrics, errors, feedback, false-positive/false-negative analysis and evaluation status where APIs provide them.
- Read-only monitoring first; model changes/deployment require approved backend/ML pipeline.

**Exit:** metrics have clear definitions and provenance; no fake performance; unreviewed feedback cannot trigger production retraining.

## Phase 9 — Content management
- Diseases/conditions, symptoms, first aid, preventive care and languages.
- Draft/review/publish/archive where supported; version history and reviewer attribution for health content.

**Exit:** veterinarian-reviewed content workflow is enforced by backend; historical records remain traceable.

## Phase 10 — Analytics, notifications, audit and settings
- Platform/health/AI/veterinary/community analytics.
- Notifications, audit logs, system settings and profile.
- Privacy-preserving aggregation, filters and exports only where approved.

**Exit:** values are server-backed, sensitive actions audited, exports authorized and every screen handles empty/error/loading.

## Phase 11 — Security, accessibility and performance hardening
- Review auth/session/CSRF/XSS, role access, media/document permissions, logs, CSP/headers, map keys and environment config.
- Keyboard, screen-reader, contrast, zoom and responsive tests.
- Profile public performance, dashboard bundles, large tables, maps and charts.

**Exit:** critical issues fixed or documented; performance measurements include method/environment; relevant automated checks pass.

## Phase 12 — CI/CD and production release
- Separate development/staging/production.
- CI: lint → typecheck → tests → build → security checks → integration tests → staging → approval → production.
- Verify domains, HTTPS, environment variables, keys, monitoring, backups and rollback.
- Smoke test all three web surfaces and cross-client integrations.

**Exit:** actual pipeline and release build pass; configuration/security reviewed; critical flows verified; known issues and rollback documented.

## First web vertical slice (must be built before a giant Admin dashboard)

Pharmacy registration → Admin verification → Pharmacy login → Add medicine → Set availability → Farmer mobile searches medicine → Nearby pharmacy/availability → Directions or call.

This proves shared authentication, RBAC, pharmacy data, API integration and web-to-mobile consistency.

## Second vertical slice
Veterinarian/Goshala registration → Admin verification → role activation → appropriate Flutter mobile dashboard.

This validates centralized identity and role activation without incorrectly moving these operational apps to web.

## Third vertical slice
Farmer cases → backend/PostGIS cluster detection → Admin dashboard → review → verify → community alert → Farmer mobile notification.
