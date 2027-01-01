# PashuArogya Web Development Specification

This pack defines the React web ecosystem using the supplied PashuArogya web development specification and finalized role architecture.

## Included files
1. `PRD.md` — complete public website, pharmacy and admin requirements.
2. `Architecture.md` — React workspace, shared packages, backend/AI integrations, security and testing.
3. `Rules.md` — mandatory coding, security, privacy, AI-safety and verification rules.
4. `Phases.md` — phased delivery plan and first three vertical slices.
5. `Design.md` — public, Pharmacy and Admin UI/UX standards.
6. `Memory.md` — living development state, decision log, API contract register and release evidence.

## Required reading order
1. README
2. PRD
3. Architecture
4. Rules
5. Phases
6. Design
7. Memory
8. Inspect the actual repository, contracts and tests before coding.

## Final architecture
- React web: Public Website, Pharmacy, Admin.
- Flutter mobile: Farmer, Veterinarian, Goshala.
- Backend: Spring Boot + Java, Firebase Authentication, Firebase Admin ID-token verification, Spring Security/RBAC.
- Data: PostgreSQL/PostGIS through approved Supabase architecture.
- Media: Supabase Storage with controlled access.
- AI: Python + FastAPI.
- Integrations: documented WebSocket, Google Maps and FCM/browser notifications where configured.

Keep these files in version control and update `Memory.md` after every meaningful development session. These documents do not prove the code has been implemented, tested, secured or deployed.
