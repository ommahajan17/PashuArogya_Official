# Web-Only Package Verification

**Date:** 28 December 2026  
**Scope:** React web source package only. No Flutter or Spring Boot source is included.

## Package inventory

- Public React/Vite app: 34 TypeScript/TSX files.
- Pharmacy React/Vite app: 75 TypeScript/TSX files.
- Admin React/Vite app: 55 TypeScript/TSX files.
- Shared TypeScript package: `frontend/packages/types`.
- npm workspace manifest and lockfile present.
- Six web project documents present under `docs/web/`.
- Web/backend API matrix and source audit present under `docs/integration/`.

## Configuration checks

- Public development server: port 5173, strict port.
- Admin development server: port 5174, strict port.
- Pharmacy development server: port 5175, strict port.
- Public preview server: port 4173, strict port.
- Workspace package JSON and lockfile parse successfully.
- No backend or mobile project folder is packaged.

## Commands and results

The audit environment reported Node.js `v22.16.0` and npm `10.9.2`. `node_modules` was not present in the package. A prior dependency installation attempt against the package registry failed with DNS error `EAI_AGAIN`; therefore the following are **not verified** in this environment:

- `npm ci`
- `npm run lint`
- `npm run typecheck`
- `npm run build`
- Browser/manual end-to-end tests

No automated frontend unit/component/E2E test suite is currently configured in the supplied web workspace.

## Functional integration status

- Admin: UI source present; sample data remains; Firebase Web authentication, API client and route authorization are not yet connected.
- Pharmacy: UI source present; local/demo behavior and legacy route assumptions remain; backend contract migration is pending.
- Public: informational UI present; contact submission remains preview-only and is not persisted.
- Shared types: added as a starting contract, not generated and not proof of live integration.

## Conclusion

This is a source-preserving **web-only handoff package**, not a claim of complete backend integration or production certification. After the web folder is added beside the actual backend, revalidate the routes/DTOs and complete authenticated vertical slices. Re-run all npm checks in an environment where the npm registry is reachable.
