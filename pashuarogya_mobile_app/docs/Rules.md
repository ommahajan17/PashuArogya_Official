# PashuArogya Mobile — Mandatory Engineering, Security, and AI Rules

These rules apply to every AI coding tool and human contributor working on the Flutter mobile applications.

## 1. Mandatory workflow for every task

1. **Inspect:** read these Markdown files, relevant source files, git diff/status, SDK/package versions, API contracts and existing tests.
2. **Diagnose:** reproduce the issue and identify the root cause; distinguish symptoms from causes.
3. **Plan:** state the smallest safe change, affected files, risks, and tests.
4. **Implement:** modify only justified files; preserve existing behavior and architecture unless a documented reason requires change.
5. **Verify:** run formatter, static analysis, relevant unit/widget/integration tests, and the relevant build when feasible.
6. **Regression-check:** inspect the diff, verify adjacent workflows and security implications, and compare behavior before/after.
7. **Measure:** profile performance claims instead of guessing; compare on representative hardware where possible.
8. **Report:** list root cause, files changed, commands actually run, pass/fail results, unverified items and remaining risks.
9. **Update memory:** update `Memory.md` with decisions, progress, evidence, and next action.

Never skip verification silently. If a command cannot run, state why and provide the exact missing dependency/environment issue.

## 2. Non-negotiable implementation rules

- Inspect before editing. Never blindly rewrite the app.
- Preserve working features, data, API contracts, design decisions and integrations.
- Do not make unrelated refactors or broad find-and-replace changes.
- Do not add a dependency when the SDK or existing package can safely do the job.
- Do not change Flutter/Dart, Gradle, Android Gradle Plugin, Kotlin, NDK, iOS deployment target, or package versions casually. Check compatibility and explain the reason first.
- Keep `pubspec.lock` under version control for the app.
- Do not hide warnings or disable analyzers to create a green result.
- Do not add arbitrary splash delays, fake progress, unnecessary animations, or placeholder success.
- Do not ship mock/demo data as if it were production data.
- Do not mark a feature complete if it is only a visual shell.
- Do not claim tests, builds, profiling, security review, deployment, or performance gains unless actually verified.
- Do not remove existing tests to make a build pass.
- Do not swallow exceptions or use empty catch blocks without safe handling and diagnostics.
- Do not use `dynamic` broadly to bypass type safety.
- Avoid giant widgets, god controllers, duplicated business logic and tightly coupled UI/network code.
- Prefer readable code and simple abstractions over cleverness or overengineering.

## 3. Flutter and Dart quality

- Keep null safety and strong typing.
- Follow repository lint rules; format changed Dart files with `dart format`.
- Run `flutter analyze` and relevant `flutter test` commands.
- Keep widgets focused and reusable when reuse is real.
- Keep network and disk I/O out of build methods.
- Avoid expensive synchronous computation on the UI isolate.
- Use `const` where it improves clarity/rebuild behavior, not as a cosmetic exercise.
- Use lazy builders for long lists; paginate remote collections.
- Dispose controllers, focus nodes, animation controllers, streams and subscriptions correctly.
- Avoid `BuildContext` use after async gaps unless mounted/lifecycle safety is established.
- Prevent duplicate submissions and stale async results.
- Use immutable state where consistent with the project's state-management choice.
- Keep business rules testable without rendering widgets.
- Avoid broad `setState` rebuilds for unrelated screens.
- Do not cache private records beyond approved retention and logout behavior.

## 4. Performance rules

- Keep startup work minimal and defer nonessential initialization.
- Show the first meaningful screen as soon as required state is available.
- Never add an artificial delay to mask initialization problems.
- Profile before optimizing and capture a baseline for important changes.
- Avoid unnecessary rebuilds, repeated API calls, request storms and duplicate listeners.
- Debounce search; paginate lists; cache with explicit invalidation.
- Use thumbnails and bounded image sizes; avoid loading full-size media for list rows.
- Use streaming/chunked/resumable upload only when supported by the selected service.
- Process video frames and large image transformations off the UI isolate or in native/background facilities where appropriate.
- Bound in-memory caches and clear sensitive cache data on logout as required.
- Use cancellation and stale-response protection for searches, filters and navigation-bound requests.
- Use skeletons only where helpful; never simulate progress inaccurately.
- Optimize release builds and profile on real devices; debug-mode FPS is not a release benchmark.
- Performance target: smooth 60 FPS or the device's supported refresh rate, subject to measurement and device capability. Record device, build mode, route, test method and result.

## 5. UI/UX and accessibility rules

- Follow `Design.md` and supplied PashuArogya references.
- Do not invent a new brand, color system, navigation structure or screen style without a documented reason.
- Keep farmer flows simple, mobile-first, low-literacy friendly, and usable in sunlight/one-handed contexts where practical.
- Use clear labels, large practical touch targets, meaningful icons with text, visible focus, readable contrast and scalable text.
- Support screen readers and semantic labels for icons, status and form errors.
- Never communicate urgency by color alone; pair color with text/icon.
- Every data-driven screen must handle loading, populated, empty, error, offline/stale, permission-denied and retry states as relevant.
- Forms must preserve input after recoverable errors and show field-level validation.
- Confirm destructive actions and explain consequences.
- Do not put critical actions behind hover, hidden gestures or ambiguous icons.
- Use the localization framework for all user-facing strings.
- Avoid text embedded in images.
- Animation must support feedback and hierarchy, not delay user work.

## 6. Security and privacy

- HTTPS/TLS for production traffic.
- Let the Firebase SDK manage Firebase ID-token storage and refresh; do not manually persist Firebase tokens in app preferences or logs. Store any separate sensitive local data using platform-secure storage.
- Never embed service-role keys, private API keys, passwords, OTPs, signing keys or privileged backend credentials in the app.
- Client-side role checks improve UX only; backend authorization is mandatory.
- Validate every deep link and resource ID; the backend must enforce ownership and access.
- Never expose one farmer's records/media to another farmer.
- Veterinarians see only cases and records they are authorized to access.
- Goshala access is limited to authorized shelter/animal records.
- Do not log tokens, OTPs, private media URLs, raw sensitive transcripts or unnecessary personal/health data.
- Use least-privilege permissions and request camera, microphone, location, photos and notifications only when needed.
- Explain data collection/sharing and respect consent/revocation supported by the backend.
- Keep health media private; use short-lived access URLs or authenticated media proxy according to the actual contract.
- Sanitize user-visible errors and never expose stack traces, SQL details or server internals.
- Handle token expiry and logout securely; clear sensitive local data and invalidate local sessions.
- Do not disable TLS validation or certificate checks to “fix” networking.
- Use secure build configuration and keep secrets out of source control.
- Record sensitive clinical actions through backend audit mechanisms.

## 7. Animal-health and AI safety rules

- AI output is preliminary decision support, not a definitive diagnosis.
- The app must not independently prescribe medication or antibiotics.
- Only authorized veterinarian-authored treatment/prescription records may be presented as prescriptions.
- Show AI observations separately from veterinarian findings and final diagnosis.
- Do not convert confidence scores into medical certainty.
- If input is blurred, incomplete, unsupported, contradictory or low-confidence, explain the limitation and offer a safe next step.
- Missing information should trigger targeted questions only when the AI/backend requests or approved logic defines them.
- Do not invent clinical thresholds, disease labels, risk formulas, first-aid advice, vaccination schedules or medication doses.
- Critical symptoms and emergency status must remain visible and trigger the configured urgent veterinary pathway.
- Never delay emergency guidance while waiting for optional media or noncritical AI modules.
- If AI is unavailable, preserve the reportable case and offer veterinary contact; do not fake a result.
- “What Changed?” must compare comparable historical evidence and explain missing baselines.
- Trend/risk forecast is not a confirmed disease prediction.
- Community cluster results must be labelled “possible” until reviewed; farmer alerts require the specified veterinarian/admin verification.
- Do not expose identifiable individual locations through community maps.
- Preserve provenance: farmer-reported, AI-generated, vet-authored, and system-derived content must be distinguishable.
- AI learning feedback must not retrain or change production models directly from unreviewed mobile submissions.

## 8. API, retries, and data integrity

- Use documented API schemas only.
- Do not invent routes, payload fields, response status codes, WebSocket event types or query parameters.
- On contract gaps, create a concise issue in `Memory.md` and use a typed adapter boundary; do not pretend the feature works.
- Set timeouts and bounded retry policies.
- Retry transient/idempotent operations only; never blindly repeat a case create, prescription create, payment/order, or other non-idempotent write.
- Preserve request IDs/idempotency keys if the backend supports them.
- Handle 401/403/409/422/429/5xx and network timeouts distinctly.
- Keep user-entered content after recoverable failures.
- Avoid silently discarding pending writes or overwriting newer server data.
- Do not mark a case synced, delivered, accepted, or assigned without authoritative acknowledgement.

## 9. Offline and synchronization rules

- Clearly document what works offline and what requires connectivity.
- Local drafts and pending operations must survive process termination where intended.
- Keep sync metadata separate from domain truth.
- Deduplicate retries and handle conflicts.
- Never auto-merge conflicting clinical records without a defined safe rule.
- Surface pending, failed and conflict states to users.
- Do not queue sensitive media indefinitely without retention/consent policy.
- On logout, preserve or delete drafts according to documented account/privacy rules; never leak them into the next account.
- Offline AI is prohibited unless a supported on-device model is explicitly integrated and evaluated.

## 10. Testing and release rules

Minimum verification for changed code:
- Format changed code.
- Static analysis/lint.
- Relevant unit/widget tests.
- Integration tests for impacted critical flows when feasible.
- Build the affected target where environment permits.
- Inspect `git diff` and `git status`.
- Check secrets, logs, permissions, role boundaries and error states.
- Update tests when behavior changes.
- Record exact command and outcome; never report “all tests pass” if only one test or a build was run.

Release readiness additionally requires:
- Release configuration and signing handled securely.
- Environment endpoints and keys checked.
- No test/mock endpoints in production.
- Privacy policy/consent and permissions reviewed.
- Crash/monitoring strategy configured as approved.
- End-to-end smoke test on representative physical devices.
- Known issues and rollback/recovery plan documented.

## 11. Mandatory final response after every coding task

Report:
1. Root cause or task objective.
2. Files changed.
3. Behavior changed and behavior intentionally preserved.
4. Commands actually run and results.
5. Tests/builds not run and why.
6. Security/privacy implications.
7. Performance evidence, if measured.
8. Remaining issues and exact next step.
9. `Memory.md` updates.

Be direct and factual. Do not use “perfect,” “zero errors,” “production-ready,” or “optimized” as a claim without evidence.
