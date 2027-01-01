# PashuArogya — India privacy and launch-readiness checklist

This is an engineering checklist, not legal advice or a claim that the app is compliant. Have Indian privacy counsel review the current law, rules, notifications and the exact product/data flows before public release.

## Product and notice
- Provide a clear, standalone privacy notice in supported languages before collecting personal data.
- Identify the Data Fiduciary/contact, purposes, data categories, recipients/processors, retention approach and grievance/contact route.
- Make consent specific, informed, affirmative, and withdrawable where consent is the applicable basis; do not bundle unrelated purposes.
- Explain animal-health data, photos/videos/voice, precise location, contact details, veterinary communications, and any AI processing in plain language.
- Do not claim an AI output is a diagnosis. Display limitations and emergency/veterinary escalation advice.

## Data subject / Data Principal workflows
- Provide channels to request access to applicable information, correction, erasure where applicable, withdrawal of consent, and grievance redressal.
- Implement identity verification and prevent disclosure to an unauthorized person.
- Define retention and deletion behavior across app, backend, media storage, logs, backups and processors.
- Record consent/notice version and timestamp where required; do not treat a checkbox alone as proof of all compliance obligations.

## Security and minimisation
- Collect only fields needed for a declared purpose.
- Never ship database passwords, service-role keys, Firebase Admin credentials or private AI keys in the app.
- Enforce server-side access control, least privilege, secure media access, rate limits, audit logging and incident response.
- Use secure transport and appropriate encryption/access controls for data at rest and backups.
- Restrict staff access to clinical records and record sensitive professional actions.
- Establish vendor/processor agreements and review cross-border processing and hosting obligations.

## Children and vulnerable users
- Assess whether the product is likely to be used by children and whether age/guardian controls or other obligations apply. Do not assume an adult-only audience without a product decision and legal review.

## Launch gates
- Review current Digital Personal Data Protection Act, applicable rules/commencement notifications, IT/security requirements, consumer protection and any applicable veterinary/telemedicine/professional rules.
- Review account deletion, data export, consent withdrawal, grievance handling, breach response and retention/deletion end-to-end.
- Complete a privacy/security review and document the evidence before production launch.
