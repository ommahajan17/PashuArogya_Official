# PashuArogya — Admin Web App

## Purpose

Privileged operational console UI for reviewing platform users and verification, animals, health cases, veterinary/Goshala/pharmacy directories, notifications, inquiries, analytics and settings. Veterinarian and Goshala operational workflows remain in Flutter; the admin website is for approved administrative oversight.

## Toolchain and run

- React `19.3.x`, React Router `7.18.x`, TypeScript `7.0.x`, Vite `8.3.x`.
- Development server: **http://localhost:5174/** (`strictPort: true`).

From `frontend/`:

```bash
npm ci
npm run dev:admin
```

## Current implementation status — important

The UI pages and interactions are present, but the app is currently backed by in-memory sample datasets and local verification state. No Firebase Web SDK, API client, authenticated route guard or live backend service calls are wired into this app. Local verification actions are not persisted to PostgreSQL. It is not production-ready as an admin console.

The supplied Spring Boot backend currently supports authenticated admin user listing, account status and verification updates, analytics overview, medicine catalogue administration, content review/publication and assignment actions. It does not yet expose the full admin API surface required by every existing screen, particularly detailed verification document retrieval, admin animal/case listing, support/contact inquiries, platform-wide notification dispatch, detailed analytics series, AI model monitoring and system settings.

The `/analytics` route is now wired to the existing `AnalyticsPage`; its current charts remain sample-data driven until live endpoints and DTOs are implemented.

Every privileged operation must be backed by server-side `ADMIN` authorization. Hiding a button or guarding a React route is not a security boundary. See `../../../docs/integration/WEB_BACKEND_API_MATRIX.md`.
