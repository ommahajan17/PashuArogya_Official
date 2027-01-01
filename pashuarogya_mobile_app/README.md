# pashuarogya_mobile_app

# PashuArogya Mobile Development Specification

This folder contains the authoritative Markdown guidance for implementing PashuArogya's Farmer, Veterinarian, and Goshala Flutter applications.

## Files

1. `PRD.md` — product scope, user journeys, screen inventory, priorities and acceptance criteria.
2. `Architecture.md` — Flutter architecture, backend/AI integration, data flow, security, offline sync and testing boundaries.
3. `Rules.md` — mandatory coding workflow, quality rules, security and animal-health AI safety constraints.
4. `Phases.md` — phased roadmap and exit criteria.
5. `Design.md` — UI/UX direction based on the supplied PashuArogya mobile references.
6. `Memory.md` — living development state, decision log, contract register and release evidence.

## Required reading order for every AI coding session

1. `README.md`
2. `PRD.md`
3. `Architecture.md`
4. `Rules.md`
5. `Phases.md`
6. `Design.md`
7. `Memory.md`
8. Then inspect the actual repository and relevant source files before coding.

## How to use

- Place these files in the mobile repository root or in a dedicated project-specification folder and configure the coding tool to read them.
- Keep them version-controlled.
- Update `Memory.md` after every meaningful work session.
- Update the PRD/architecture only through explicit, documented decisions.
- Never treat these documents as proof that implementation, tests, security review, or release readiness has already been completed.
