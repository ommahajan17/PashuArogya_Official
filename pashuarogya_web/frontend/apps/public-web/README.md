# PashuArogya — Public Website

## Purpose

Public, informational and SEO-oriented website describing PashuArogya, stakeholder roles, workflows, AI safety, community health, contact and platform information. It does not host private farmer, veterinary, pharmacy or admin records.

## Run

From `frontend/`:

```bash
npm ci
npm run dev:public
```

Development URL: **http://localhost:5173/** (`strictPort: true`). The Pharmacy portal runs at `http://localhost:5175/`; configure `VITE_PHARMACY_PORTAL_URL` for deployed environments.

## Current integration status

Public product pages are static content, which is appropriate for the public surface. The contact form currently validates locally and explicitly tells users that it does not transmit or store personal data. There is no corresponding public contact-inquiry endpoint in the supplied Spring Boot API. Do not present the form as successfully submitted until a backend/provider integration is implemented.
