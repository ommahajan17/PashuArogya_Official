# PashuArogya Mobile — UI/UX and Design System

## 1. Source of visual truth

Use the supplied PashuArogya mobile UI reference image as the primary visual direction: a clean, nature-inspired veterinary product with deep/leaf green as the main brand color, white/off-white surfaces, soft green backgrounds, clear cards, animal photography/illustrations, rounded controls, strong hierarchy, and approachable language.

Use the supplied website reference for brand consistency, but do not copy desktop layouts into mobile. The mobile reference includes onboarding, language selection, role selection, farmer dashboard, animal management, health passport, AI health check/report, health timeline, preventive care, milk/nutrition, vet discovery/profile, consultation/prescription, community alerts, pharmacy/marketplace, Goshala, veterinarian dashboard, notifications, profile/settings and state screens.

Do not invent a different brand identity. Inspect actual image assets/logo and repository assets before replacing or redrawing them. The reference image is a visual target, not proof that every depicted data point or service already exists.

## 2. Brand and visual language

- Brand: **PashuArogya**
- Product descriptor: **AI-Powered Preventive Animal Healthcare**
- Tone: reassuring, clear, practical, trustworthy, rural-first, clinically responsible.
- Primary brand family: green, aligned with the supplied logo/reference.
- Surfaces: white/off-white with subtle pale-green backgrounds.
- Text: dark forest/charcoal for primary content; muted neutral for supporting text.
- Use warm amber/orange for caution and red for urgent danger; use green for positive/normal only when the meaning is valid.
- Do not encode severity using color alone; always include label/icon/text.
- Avoid visual noise, excessive gradients, glassmorphism, tiny text, excessive shadows, dense dashboards and decorative animations that delay actions.

Exact brand color values must be extracted from existing assets/design files when available. If no token source exists, define a small, documented token palette and keep it centralized; do not scatter guessed hex values through widgets.

## 3. Design tokens

Create a single source of truth for:
- Brand/semantic colors: primary, on-primary, background, surface, surface-variant, text-primary, text-secondary, border, success, info, warning, danger, disabled.
- Typography: display, headline, title, body, label, caption, button; use a readable platform-appropriate font and support text scaling.
- Spacing scale: consistent small/medium/large increments, applied consistently.
- Radius: small controls, cards, dialogs, large hero containers.
- Elevation: restrained, meaningful elevation only.
- Icon sizes and stroke weights.
- Minimum touch target.
- Animation durations/curves for short feedback and transitions.
- Layout breakpoints and safe-area rules.
- Status colors paired with labels and iconography.

Do not hardcode a token in each feature. Keep the theme centrally defined and test dark mode only if it is part of the approved scope; do not introduce an incomplete dark theme.

## 4. Layout principles

- Design mobile-first; respect safe areas, keyboard insets, system bars and notches.
- Use a clear page title and one primary action per decision-heavy screen.
- Keep primary farmer actions easy to find: AI Health Check, My Animals, Preventive Care and Find Veterinarian.
- Use bottom navigation only for top-level destinations; use nested routes for details/forms.
- Use cards for meaningful groups, not every text block.
- Prefer concise text, familiar icons with labels, progressive disclosure and plain-language explanations.
- Use list virtualization for long animal/case/notification/history lists.
- Preserve scroll and form state when navigating back where safe.
- Avoid horizontal overflow and fixed-height layouts that break with large text.
- Make urgency and next action prominent on AI report screens.
- Do not overload dashboards with analytics irrelevant to the active role.

## 5. Role-specific information architecture

### Farmer
Recommended primary navigation, consistent with the supplied mobile reference:
- Home
- Animals
- Health
- More

Map these destinations to real routes/features. “More” may include Preventive Care, Find Veterinarian, Community Alerts, Milk & Nutrition, Goshala Discovery, Pharmacy/Marketplace, Notifications and Settings where enabled. Do not add duplicate entry points without a usability reason.

Home hierarchy:
1. Greeting/profile and notification access.
2. Clear primary AI Health Check action.
3. Animal summary/recent animals.
4. Upcoming preventive care and follow-ups.
5. Recent health events/alerts.
6. Helpful secondary shortcuts.

### Veterinarian
Use a case-centric hierarchy:
- Dashboard/Case Queue
- Cases
- Consultations
- Profile/More

Emergency queue and pending cases must be easy to distinguish. Do not bury case urgency under analytics.

### Goshala
Use shelter operations:
- Dashboard
- Animals
- Care/Health
- More

Surface urgent health alerts, due care tasks and pending veterinary requests before noncritical metrics.

Navigation labels may be adjusted to the existing implementation, but preserve these information priorities.

## 6. Screen design specifications

### Onboarding
- Brand/logo and concise value proposition.
- Short slides with animal imagery and one idea per slide.
- Clear progress indicator and Skip/Next/Get Started controls as appropriate.
- No long blocking animation.
- Language selection with readable script names and explicit selected state.
- Role selection cards for Farmer, Veterinarian and Goshala; explain each role plainly.
- Do not show admin/pharmacy web roles as mobile roles.

### Authentication and profile
- Clear input labels, appropriate keyboard types, validation close to fields.
- OTP inputs support paste/autofill where supported and safe.
- Show resend timer only if based on real backend rate/expiry rules; never fabricate successful verification.
- Loading/disabled state for in-flight requests; retain values on recoverable error.
- Explain professional verification status to veterinarians.

### Farmer dashboard and animals
- Use animal photo/avatar, name/ID, species, age, and concise health status.
- Distinguish unknown status from healthy status.
- Add-animal form grouped logically and avoid unnecessary required fields.
- Animal detail has clear entry points for Health Passport, AI Health Check, preventive care and history.
- Empty state explains how to add the first animal.

### AI Health Check
- Step-by-step progress with the ability to review inputs.
- Input choices: photo, video, voice, symptoms, and history only where supported.
- Explain photo/video capture guidance using short plain-language tips.
- Show media preview, remove/retake, upload status and validation.
- Symptom list supports search/categories only when useful and preserves selection.
- Voice transcript must be reviewable/editable before submission where applicable.
- Show which inputs are included and what will be shared.
- During analysis, show truthful progress/status. Do not invent a percentage if the backend provides none.
- Keep an emergency contact/urgent-care action accessible when critical symptoms are present.

### AI report
- Heading must say “AI preliminary assessment” or equivalent, not “final diagnosis.”
- Display risk level and urgency with text + icon + semantic color.
- Show observations, evidence source, confidence/limitations, missing information and explanation.
- Explain why risk changed only when supporting evidence exists.
- Make next safest action clear: monitor, provide missing info, or contact a veterinarian.
- Separate AI findings from veterinarian-confirmed findings.
- Provide “Connect veterinarian” and “View health passport” actions when allowed.
- If low confidence/unsupported, do not display a fabricated condition label.
- If service fails, preserve the submitted case and show retry/contact options.

### Health passport and “What Changed?”
- Timeline ordered by server timestamps with source labels: Farmer, AI, Veterinarian, System.
- Event detail shows author/source, time, attachments and related case.
- Compare comparable observations; clearly show unavailable/missing baseline.
- Avoid implying causal relationships unless the backend/approved analysis supports them.
- Risk timeline includes explanatory text and does not exaggerate score precision.

### Veterinarian case screens
- Prioritize urgency, case age, current status and next action.
- Display animal details, history, symptoms, media and AI report in sections.
- Clearly label farmer-reported content and AI-generated observations.
- Use secure media viewing and handle expired access.
- Clinical forms must distinguish notes, diagnosis, prescription, treatment plan and follow-up.
- Confirm irreversible actions such as closing a case.
- Show save/submit outcome and prevent duplicate clinical submissions.

### Goshala screens
- Show shelter/animal counts only from actual backend data.
- Highlight urgent cases and due care tasks.
- Keep intake/transfer forms concise and auditable.
- Distinguish shelter-reported care from veterinarian-confirmed treatment.
- Handle staff access boundaries.

### Consultation and calls
- Clear call state (connecting, ringing, connected, reconnecting, ended, failed).
- Visible mute/camera/end controls with accessible labels.
- Ask permission at call initiation.
- Do not show connected status before provider confirmation.
- Chat differentiates sending, sent, failed and retry states.
- Keep urgent case context accessible without disrupting the call.

### Notifications and alerts
- Group by type/time when useful.
- Clearly mark read/unread and action required.
- Emergency/possible cluster labels must be accurate and not alarmist.
- Deep link to a valid destination; handle expired session and deleted resources.
- Avoid exposing detailed health information on lock screen.

## 7. Mandatory UI states

Every network-backed feature must handle relevant states:
- Initial/loading.
- Content loaded.
- Empty/no results.
- Offline/stale cache.
- Submitting/uploading/processing.
- Partial result.
- Validation error.
- Unauthorized/session expired.
- Permission denied.
- Network timeout.
- Server failure.
- Retryable vs non-retryable failure.
- Sync pending/failed/conflict.
- Unsupported input/condition.
- Low-confidence AI result.
- Success confirmation.

Use shared state components and consistent language. Never leave a spinner running indefinitely; provide cancellation/retry or a clear exit path.

## 8. Accessibility and localization

- All visible text must come from localization resources.
- Initial intended languages: English, Hindi and Marathi, subject to actual translations and service support.
- Do not claim speech recognition supports a language unless the configured model/service supports it.
- Support dynamic text scaling, screen readers, semantic roles, keyboard focus where relevant, adequate contrast and touch targets.
- Do not use color alone to express status.
- Format date/time/numbers through locale-aware utilities.
- Keep error messages short, actionable and nontechnical.
- Test long translated strings and mixed scripts.

## 9. Motion and feedback

- Use short transitions and subtle feedback only when they improve comprehension.
- Avoid blocking animation or artificial delays.
- Respect reduced-motion/platform accessibility settings where available.
- Never animate a fake analysis percentage.
- Provide haptic feedback only for meaningful actions and when supported.
- Avoid animation on every list item if it harms scrolling.

## 10. Design acceptance checklist

- [ ] Matches PashuArogya brand and supplied mobile reference.
- [ ] Uses central design tokens.
- [ ] Farmer tasks are understandable with low technical familiarity.
- [ ] Role-specific navigation is clear.
- [ ] Layout handles small screens, large text, safe areas and keyboard.
- [ ] Every network-backed screen has appropriate loading/empty/error/offline states.
- [ ] Risk uses label + icon + text, not color alone.
- [ ] AI is visibly preliminary and separate from veterinary decisions.
- [ ] Forms preserve values after recoverable errors.
- [ ] Screen readers and localization are checked.
- [ ] No fabricated data, fake progress or decorative-only controls.
