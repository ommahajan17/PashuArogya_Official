# PashuArogya Frontend Workspace

This npm workspace contains the three approved React + TypeScript + Vite web surfaces:

- `apps/public-web` — public information website (default development port **5173**).
- `apps/pharmacy-web` — veterinary pharmacy portal (default development port **5175**).
- `apps/admin-web` — privileged admin UI shell (default development port **5174**).
- `packages/types` — shared TypeScript contracts aligned to the current Spring Boot API.

## Requirements

- Node.js `^20.19.0 || >=22.12.0` (Vite 8 requirement).
- npm 10 or a compatible npm version with workspace support.

## Install

Run from this directory (`frontend/`):

```bash
npm ci
```

## Run each application

```bash
npm run dev:public
npm run dev:pharmacy
npm run dev:admin
```

Open the printed Vite URL. Ports are strict so an accidental port collision fails visibly instead of silently choosing another port.

## Quality checks

```bash
npm run lint
npm run typecheck
npm run build
# Or all three in sequence
npm run check
```

No automated frontend unit/component/E2E test suite is configured in this workspace yet. Do not treat an empty test command as passing tests.

## Current integration status

The web UI source is present, but the Admin app is still sample-data driven and has no Firebase/API integration. The Pharmacy app includes local demo behavior and legacy API paths that do not match the current backend contract. The Public website is informational; its contact form explicitly runs in local preview mode and does not submit data. See `../docs/integration/WEB_BACKEND_INTEGRATION_AUDIT.md` and `../docs/integration/WEB_BACKEND_API_MATRIX.md` before configuring a backend URL.

Do not put database passwords, Firebase Admin credentials, Supabase service-role keys or AI service secrets in any `VITE_*` variable. Vite-exposed variables are browser-visible.
