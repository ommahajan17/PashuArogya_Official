# PashuArogya Web — UI/UX and Design System

## 1. Design authority

Use the supplied PashuArogya website and mobile reference materials and the project web development PDF as the visual and information-architecture basis. Maintain the shared PashuArogya brand: nature-inspired green, white/off-white surfaces, clear hierarchy, restrained cards and shadows, accessible typography, approachable language and clinically responsible messaging.

Do not create an unrelated visual identity. Inspect the supplied logo/assets and existing implementation before replacing them. The reference defines visual direction, not proof that every depicted feature or metric exists.

## 2. Three surfaces, one brand

### Public Website
- Welcoming, spacious, editorial and trust-focused.
- Large clear hero, real product workflow, stakeholder sections, AI safety, FAQ and strong footer.
- Accessible navigation and clear CTA hierarchy.
- Avoid making the public site look like an admin dashboard.

### Pharmacy Web App
- Practical operational interface.
- Persistent sidebar/top navigation, clear page title and primary action.
- Dense but readable data tables, search/filter bars, stock-status labels and last-updated timestamps.
- Easy medicine availability editing without confusing it with prescribing.

### Admin Web App
- Professional, information-dense control plane.
- Persistent sidebar with grouped modules, top bar with user/session and notifications, clear breadcrumbs/page titles.
- Prioritized queues, filters, status chips, tables, detail panels and carefully defined charts.
- Emergency and verification items are prominent without alarmist visual noise.
- Keep privacy and role permissions visible in the workflow.

## 3. Brand and tokens

Use a centralized design-token source:
- Primary green and related brand tones.
- Background and surface neutrals.
- Primary/secondary text, border and disabled states.
- Semantic success/info/warning/danger colors.
- Typography scale and weights.
- Spacing, radius, elevation and responsive breakpoints.
- Focus ring, hover, active, selected and disabled states.
- Table density, row heights, form spacing and chart typography.

Exact brand color values should be extracted from the actual supplied logo/reference assets or existing theme. If unavailable, define a restrained palette once and document it; do not scatter guessed hex codes throughout components.

Risk/status must never depend on color alone. Pair status color with text and an appropriate icon/label.

## 4. Public website layout

### Global navigation
Home, About, How It Works, AI Health, For Farmers, For Veterinarians, For Goshalas, For Pharmacies, Safety & Trust, Community Health, Help/FAQ and Contact. Use a responsive mobile menu and accessible focus management.

### Home page sections
1. Hero: “Smarter Animal Health. Earlier Care. Better Outcomes.”
2. Short explanation of photo/video/voice/symptom/history inputs and preliminary AI assistance.
3. Lifecycle: Report → Analyze → Understand Risk → Guidance → Vet → Treatment → Follow-up → Prevention.
4. Feature overview with only supported capabilities.
5. Role-specific entry points.
6. AI safety/trust section.
7. Community intelligence with verification caveat.
8. FAQ.
9. Clear CTA and complete footer.

### Content page layout
Use consistent title/intro, short sections, meaningful diagrams/illustrations, related links and CTA. Do not use fabricated testimonials, unverified statistics, unsupported clinical claims or fake partner logos.

### AI safety presentation
Use a visible, plain-language statement that AI is preliminary and does not replace a qualified veterinarian. Separate what AI can assist with from what it cannot do. Explain uncertainty, emergency escalation and human verification for community alerts.

### Contact and legal
Contact forms need labels, validation, consent/privacy text, submit/loading/success/failure states and spam protection where supported. Legal pages must be complete and reviewed for actual deployment.

## 5. Pharmacy layout

- **Application shell:** sidebar/navigation, pharmacy identity and verification status, notification access and account menu.
- **Dashboard:** real counts for medicines and stock states, availability updates and inquiries; show timeframe and last update.
- **Medicines:** search, filters, pagination, status labels, add/edit form and row actions.
- **Medicine form:** name, generic name, category, form, strength and fields actually supported by the API.
- **Inventory/availability:** clear `IN_STOCK`, `LOW_STOCK`, `OUT_OF_STOCK`, `UNKNOWN` labels; last updated; confirmation for bulk/destructive changes.
- **Farmer Requests:** inquiries/statuses only if the feature exists in the API; distinguish inquiry from order.
- **Profile:** contact, address, operating hours, emergency availability, type, verification and documents.
- **Location:** map/list with manual fallback if location permission is denied.
- **Notifications/settings/help:** real states, safe links and account/logout controls.

Never ship sample counts as live. Stale or unknown availability must be visually distinct from current in-stock status.

## 6. Admin layout

- **Shell:** persistent grouped sidebar, top bar, breadcrumbs, current user/role, notification access and responsive collapse.
- **Dashboard:** backend metrics with timeframe/last updated, emergency queue, pending verification and possible-cluster summary.
- **Tables:** server-side pagination/filter/sort, stable row IDs, bulk actions only when safe, clear status labels and empty/error states.
- **Detail pages:** structured sections, audit-relevant context, clear allowed actions and reason fields where required.
- **Verification:** document review, identity/business details, approve/reject/request-review actions, confirmation and status history.
- **Cases:** urgency, lifecycle, assigned vet, AI observations/confidence and privacy-controlled location.
- **Community:** aggregated map, cluster detail, review status, verify/reject/request-vet-review and publish only after confirmation.
- **AI monitoring:** model/version, performance and errors with metric definitions and evaluation windows.
- **Content:** drafts, review/publish/archive state, author/reviewer/version and clear warnings for health-related content.
- **Analytics:** separate platform, health, AI, vet and community views with meaningful filters and definitions.
- **Audit logs:** read-only, searchable records with restricted access.
- **Settings:** documented settings only; high-impact changes require confirmation and audit.

## 7. Shared interaction patterns

- Buttons: primary, secondary, tertiary and destructive variants with consistent loading/disabled behavior.
- Forms: visible labels, inline errors, required/optional indicators, help text and keyboard support.
- Tables: responsive strategy (horizontal scroll or alternative card layout where necessary), sortable headers, pagination and no-results state.
- Dialogs: accessible focus trap, clear title, consequence text and explicit cancel/confirm.
- Toasts: concise result, not a substitute for inline error details.
- Status chips: text plus semantic color/icon.
- Charts: accessible summary/table alternative, defined metrics and loading/empty/error states.
- Maps: legend, filters, loading/error states, keyboard alternative where practical, aggregated data and privacy protection.
- Uploads: accepted types/limits, progress, retry and secure document visibility.
- Search: debounce, cancellation, clear button and no-results state.

## 8. Responsive behavior

- Public site: fully responsive from small mobile screens through wide desktop.
- Pharmacy/Admin: desktop-first for operational tables, still usable on tablet and smaller viewports.
- Sidebar collapses into a drawer on small screens.
- Avoid fixed widths that cause page overflow.
- Tables may scroll horizontally or switch to structured row cards if usability warrants it.
- Forms stack vertically on small screens.
- Dialogs become full-screen/sheet layouts when needed.
- Preserve focus and keyboard interaction when navigation/drawers open or close.

## 9. Accessibility

- Use semantic HTML, correct heading order and meaningful landmarks.
- All controls keyboard-accessible with visible focus.
- Dialogs and menus manage focus correctly.
- Forms connect labels, descriptions and errors programmatically.
- Icons-only buttons have accessible names.
- Charts have textual summaries or data-table alternatives.
- Risk/status includes text and icon, not color alone.
- Support zoom and text scaling.
- Respect reduced motion.
- Use accessible contrast and do not rely on hover-only interaction.
- Test major flows with keyboard and a screen reader.

## 10. Loading, empty, error and permission states

Every API-backed route must account for:
- Loading.
- Loaded data.
- Empty first-use.
- Search/filter no results.
- Stale data.
- Validation failure.
- Network timeout/offline.
- Server error.
- Unauthorized/session expired.
- Forbidden action.
- Upload failure.
- Conflict/concurrent update.
- Retry/cancel where appropriate.

Do not show a spinner forever, fake progress, or a success message before server confirmation.

## 11. Design acceptance checklist

- [ ] Consistent with supplied PashuArogya brand/reference.
- [ ] Public, Pharmacy and Admin surfaces are clearly distinct.
- [ ] Shared tokens/components are used.
- [ ] Public claims and AI disclaimers are accurate.
- [ ] No fake production metrics or testimonials.
- [ ] Pharmacy availability is not confused with prescription/order.
- [ ] Admin maps use aggregated/privacy-protected data.
- [ ] Tables/forms have all relevant states.
- [ ] Responsive layout and keyboard flow work.
- [ ] Status is not color-only.
- [ ] Legal/contact routes work.
- [ ] Every control is functional or explicitly unavailable.
