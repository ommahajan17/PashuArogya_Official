# Instructions for AI coding agents — PashuArogya Web

## Scope

This package is the **web side only**. Work on the Public, Pharmacy and Admin React applications and the shared TypeScript package under `frontend/`. The Flutter mobile application and Spring Boot backend are held separately and are intentionally absent from this package.

## Before changing code

1. Inspect the actual source and these documents:
   - `docs/web/Memory.md`
   - `docs/web/PRD.md`
   - `docs/web/Architecture.md`
   - `docs/web/Rules.md`
   - `docs/web/Phases.md`
   - `docs/web/Design.md`
   - `docs/integration/WEB_BACKEND_INTEGRATION_AUDIT.md`
   - `docs/integration/WEB_BACKEND_API_MATRIX.md`
2. Preserve existing UI/UX, routes, assets and established component patterns unless a verified requirement calls for a change.
3. Do not assume that a screen with sample data is connected to the backend.
4. When backend integration starts, inspect the actual sibling backend's current OpenAPI output, controllers, DTOs, security rules and migrations. The API matrix is a source-level reference, not the final authority.
5. Keep roles, authorization, verification, inventory, prescriptions, case transitions and all business decisions server-authoritative.

## Security

- Browser code may contain only public Firebase web configuration and other explicitly public client settings.
- Never put Firebase Admin service-account credentials, database passwords, Supabase service-role keys, AI secrets or private API tokens in `VITE_*` variables.
- Never rely on route hiding or client-side role state for authorization; every protected API action must be enforced by Spring Boot.
- Preserve privacy for animal-health records, farmer identity and precise location.
- A pharmacy may manage authorized inventory and prescription fulfilment, but cannot diagnose or prescribe.
- Do not publish unverified community-health alerts or imply AI output is a veterinary diagnosis.

## Development discipline

- Use the existing npm workspace and package lockfile.
- Avoid duplicate API clients, auth providers or state-management frameworks.
- Do not silently invent endpoints, DTO fields, role permissions or workflow statuses.
- Keep loading, empty, error and success states truthful; do not replace missing APIs with fake successful writes.
- Add or update tests for implemented behavior.
- Run lint, TypeScript checks and production builds when dependencies are available, and report exact commands/results.
- Keep `docs/web` and `docs/integration` synchronized with the actual code.
