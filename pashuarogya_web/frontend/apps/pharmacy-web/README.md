# PashuArogya — Veterinary Pharmacy Web App

## Purpose

The Pharmacy web UI supports pharmacy registration/profile presentation, verification status, catalogue and inventory screens, prescription-linked requests, location/hours, notifications, settings and support UI. It is intended to use the common Spring Boot backend; it must not diagnose, prescribe or authorize treatment.

## Toolchain

- React `19.3.x`, TypeScript `7.0.x`, Vite `8.3.x` (see `package.json` and lockfile for exact resolution).
- npm workspace: `frontend/`.
- Development server: **http://localhost:5175/** (`strictPort: true`).

## Run

From `frontend/`:

```bash
npm ci
npm run dev:pharmacy
```

## Current implementation status — important

The UI is implemented, but this client is **not yet integrated with the supplied Spring Boot API**. The current auth service still targets legacy routes (`/api/pharmacy/auth/login`, `/register`, `/me`, `/logout`) and the dashboard service targets `/api/pharmacy/dashboard`. The supplied backend exposes versioned `/api/v1` routes and Firebase bearer-token authentication; those legacy routes do not exist in the current backend contract. The local demo account/data fallback is presentation-only and must never be used for production authentication or operational stock.

The correct backend identity flow is Firebase Web SDK sign-in/sign-up → obtain Firebase ID token → `POST /api/v1/identity/register` when creating the application role mapping → `GET /api/v1/identity/me` → `GET /api/v1/profiles/me` / `PUT /api/v1/profiles/pharmacy`. The browser must send `Authorization: Bearer <Firebase ID token>`; do not create a second custom username/password session system.

The Pharmacy backend currently supports medicine catalogue discovery, verified-pharmacy inventory read/update, nearby pharmacy search and prescription-linked pharmacy requests. It does not currently support all UI actions: pharmacy document upload/verification dossier fields, pharmacy-created catalogue entries, generic farmer inquiries, sales/dispensing ledger, full dashboard aggregation, temporary closure state or support tickets. Do not map unsupported UI actions to fake success.

See `../../../docs/integration/WEB_BACKEND_API_MATRIX.md` for exact route mapping and missing backend contracts.
