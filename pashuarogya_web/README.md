# PashuArogya Web — Web-Only Package

This archive contains **only the React web side** of PashuArogya:

- `frontend/apps/public-web` — public website.
- `frontend/apps/pharmacy-web` — pharmacy portal.
- `frontend/apps/admin-web` — admin portal.
- `frontend/packages/types` — shared TypeScript contracts.
- `docs/web` — web product requirements, architecture, rules, phases, design and handover.
- `docs/integration` — web-to-backend compatibility matrix and source-level integration audit.

**This package intentionally does not contain** the Flutter mobile application or the Java Spring Boot backend. Those remain in your separate project folders and can be combined later.

## Add this web folder to your existing PashuArogya repository

1. Extract `PashuArogya-Web-Only.zip`.
2. Copy the complete `frontend/` directory into the root of your existing PashuArogya repository, beside your existing backend and Flutter directories.
3. Copy `docs/web/` and `docs/integration/` into your repository's `docs/` directory if you want to keep the web documentation with the project. If those directories already exist, merge carefully and preserve your newer files.
4. Do not copy this package over your backend or Flutter folders. It is not intended to replace either one.

Expected layout (your actual mobile/backend folder names may differ):

```text
PashuArogya/
├── frontend/                 # copy from this package
│   ├── apps/
│   │   ├── public-web/
│   │   ├── pharmacy-web/
│   │   └── admin-web/
│   ├── packages/
│   │   └── types/
│   ├── package.json
│   └── package-lock.json
├── pashuarogya-backend/      # your existing backend; not in this ZIP
├── pashuarogya-mobile-app/   # your existing Flutter app; not in this ZIP
└── docs/
```

If your repository already has a `frontend/` directory, compare and merge the contents rather than blindly overwriting it. Preserve local uncommitted changes and commit or back them up before merging.

## Requirements

- Node.js `^20.19.0 || >=22.12.0`.
- npm 10 or a compatible version supporting workspaces.

Run all commands from `frontend/`.

```bash
npm ci
```

Start individual web applications in separate terminals:

```bash
npm run dev:public
npm run dev:pharmacy
npm run dev:admin
```

Default development ports:

| Application | URL |
|---|---|
| Public | http://localhost:5173 |
| Admin | http://localhost:5174 |
| Pharmacy | http://localhost:5175 |

Quality commands:

```bash
npm run lint
npm run typecheck
npm run build
npm run check
```

## Current integration status

The React screens and routes are included, but this package is not a completed live integration:

- Admin still contains sample-data behavior and does not yet have Firebase Web authentication, an API client or route guards.
- Pharmacy contains demo/local behavior and legacy endpoint assumptions that must be migrated to the current backend's Firebase bearer-token and `/api/v1` contract.
- Public contact form remains preview-only; no persistent inquiry API is included.
- Shared TypeScript types are a starting point and must be reconciled against the actual backend DTOs/OpenAPI specification when the backend folder is combined.
- No frontend automated unit/component/E2E test suite is configured.

See `docs/integration/WEB_BACKEND_INTEGRATION_AUDIT.md` and `docs/integration/WEB_BACKEND_API_MATRIX.md` before implementing backend calls.

Do not place database passwords, Firebase Admin credentials, Supabase service-role keys, AI secrets or private tokens in any `VITE_*` variable. Vite-exposed variables are bundled into browser-accessible code.
