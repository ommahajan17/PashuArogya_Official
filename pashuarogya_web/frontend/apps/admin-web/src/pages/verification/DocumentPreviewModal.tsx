import { useEffect, useState } from 'react'
import { StatusBadge } from '../../components/StatusBadge'
import {
  getDocumentStatusVariant,
  type VerificationDocument,
  type VerificationRequestRecord,
} from './verificationData'

export interface DocumentPreviewModalProps {
  open: boolean
  record: VerificationRequestRecord
  documents: readonly VerificationDocument[]
  activeIndex: number
  onSelectIndex: (index: number) => void
  onClose: () => void
}

interface DocumentField {
  label: string
  value: string
  mono?: boolean
}

function getDocumentHeader(
  doc: VerificationDocument,
  record: VerificationRequestRecord
): { authority: string; docType: string; summaryLine: string } {
  const lower = doc.title.toLowerCase()
  const vet = record.veterinarianProfile
  const goshala = record.goshalaProfile

  if (vet) {
    if (lower.includes('council') || lower.includes('registration')) {
      return {
        authority: vet.certificateIssuingAuthority,
        docType: 'Veterinary Registration Certificate',
        summaryLine: `This certifies that ${record.applicantName} holds active registration with ${vet.councilName} under registration number ${vet.councilRegistrationNumber}.`,
      }
    }
    if (lower.includes('degree') || lower.includes('bvsc') || lower.includes('mvsc')) {
      return {
        authority: vet.university,
        docType: 'Academic Qualification Certificate',
        summaryLine: `Awarded ${vet.qualification} (${vet.specialization}) in ${vet.graduationYear} to ${record.applicantName}.`,
      }
    }
    return {
      authority: `${vet.city}, ${vet.state} Municipal & Practice Record`,
      docType: 'Clinic & Practice Proof',
      summaryLine: `Confirms clinical practice premises at ${vet.clinicName} (${vet.clinicType}), ${vet.clinicAddress}.`,
    }
  }

  if (goshala) {
    if (lower.includes('land') || lower.includes('lease') || lower.includes('7/12') || lower.includes('deed')) {
      return {
        authority: `Land & Revenue Department · ${goshala.state}`,
        docType: 'Land Ownership / Premises Document',
        summaryLine: `Records ${goshala.landOwnershipType} covering ${goshala.totalLandArea} for ${record.applicantName} at ${goshala.shelterAddress}.`,
      }
    }
    if (lower.includes('awbi')) {
      return {
        authority: 'Animal Welfare Board of India (AWBI)',
        docType: 'AWBI Recognition Record',
        summaryLine: `Recognition status for ${record.applicantName}: ${goshala.awbiStatus}${goshala.awbiRegistrationNumber ? ` (Ref: ${goshala.awbiRegistrationNumber})` : ''}.`,
      }
    }
    if (lower.includes('trustee') || lower.includes('id')) {
      return {
        authority: 'Identity Verification Record',
        docType: 'Authorized Trustee ID Proof',
        summaryLine: `Identifies ${goshala.trusteeName} (${goshala.trusteeRole}) as authorized representative of ${record.applicantName}.`,
      }
    }
    return {
      authority: goshala.trustRegistrationAuthority,
      docType: 'Trust / Society Registration Certificate',
      summaryLine: `Certifies registration of ${record.applicantName} (${goshala.organizationType}) under registration number ${goshala.trustRegistrationNumber}.`,
    }
  }

  return {
    authority: 'PashuArogya Verification Submission',
    docType: 'Submitted Supporting Document',
    summaryLine: `Supporting verification document submitted by ${record.applicantName} on ${doc.submittedDate}.`,
  }
}

function getDocumentFields(
  doc: VerificationDocument,
  record: VerificationRequestRecord
): DocumentField[] {
  const vet = record.veterinarianProfile
  const goshala = record.goshalaProfile
  const fields: DocumentField[] = [
    { label: 'Applicant Name', value: record.applicantName },
    { label: 'Document Reference', value: doc.referenceCode, mono: true },
    { label: 'Application ID', value: record.id, mono: true },
    { label: 'Uploaded Date', value: doc.submittedDate },
  ]

  if (vet) {
    fields.push(
      {
        label: 'Council Registration No.',
        value: vet.councilRegistrationNumber,
        mono: true,
      },
      { label: 'Qualification', value: vet.qualification },
      { label: 'Clinic / Practice', value: vet.clinicName },
      { label: 'Validity', value: vet.registrationValidUntil }
    )
  } else if (goshala) {
    fields.push(
      {
        label: 'Trust Registration No.',
        value: goshala.trustRegistrationNumber,
        mono: true,
      },
      { label: 'Primary Trustee', value: `${goshala.trusteeName} (${goshala.trusteeRole})` },
      { label: 'Shelter Location', value: `${goshala.city}, ${goshala.state} - ${goshala.pinCode}` },
      { label: 'Land Area & Type', value: `${goshala.totalLandArea} · ${goshala.landOwnershipType}` }
    )
  }

  return fields
}

export function DocumentPreviewModal({
  open,
  record,
  documents,
  activeIndex,
  onSelectIndex,
  onClose,
}: DocumentPreviewModalProps) {
  const [zoomPercent, setZoomPercent] = useState(100)

  useEffect(() => {
    if (!open) {
      return
    }
    const previousOverflow = document.body.style.overflow
    document.body.style.overflow = 'hidden'

    function handleKeyDown(event: KeyboardEvent) {
      if (event.key === 'Escape') {
        onClose()
      } else if (event.key === 'ArrowRight' && activeIndex < documents.length - 1) {
        onSelectIndex(activeIndex + 1)
      } else if (event.key === 'ArrowLeft' && activeIndex > 0) {
        onSelectIndex(activeIndex - 1)
      }
    }

    window.addEventListener('keydown', handleKeyDown)
    return () => {
      document.body.style.overflow = previousOverflow
      window.removeEventListener('keydown', handleKeyDown)
    }
  }, [open, activeIndex, documents.length, onClose, onSelectIndex])

  if (!open || documents.length === 0) {
    return null
  }

  const safeIndex = Math.max(0, Math.min(activeIndex, documents.length - 1))
  const doc = documents[safeIndex]
  const fileExt = doc.fileName.split('.').pop()?.toUpperCase() ?? 'PDF'
  const headerInfo = getDocumentHeader(doc, record)
  const fields = getDocumentFields(doc, record)

  return (
    <div
      className="doc-viewer-backdrop"
      role="presentation"
      onClick={onClose}
    >
      <div
        className="doc-viewer-modal"
        role="dialog"
        aria-modal="true"
        aria-labelledby="doc-viewer-title"
        onClick={(event) => event.stopPropagation()}
      >
        {/* Top Viewer Toolbar */}
        <header className="doc-viewer-header">
          <div className="doc-viewer-header__left">
            <span className="doc-viewer-ext-badge">{fileExt}</span>
            <div className="doc-viewer-header__meta">
              <h2 id="doc-viewer-title" className="doc-viewer-header__title">
                {doc.title}
              </h2>
              <span className="doc-viewer-header__sub">
                {doc.fileName} · Document {safeIndex + 1} of {documents.length}
              </span>
            </div>
          </div>

          <div className="doc-viewer-header__controls">
            <div className="doc-viewer-zoom-group" aria-label="Zoom controls">
              <button
                type="button"
                className="btn btn-secondary btn-sm"
                aria-label="Zoom out"
                disabled={zoomPercent <= 80}
                onClick={() => setZoomPercent((z) => Math.max(80, z - 15))}
              >
                −
              </button>
              <span className="doc-viewer-zoom-label">{zoomPercent}%</span>
              <button
                type="button"
                className="btn btn-secondary btn-sm"
                aria-label="Zoom in"
                disabled={zoomPercent >= 130}
                onClick={() => setZoomPercent((z) => Math.min(130, z + 15))}
              >
                +
              </button>
            </div>

            <button
              type="button"
              className="btn btn-secondary btn-sm"
              aria-label="Close document viewer"
              onClick={onClose}
            >
              Close
            </button>
          </div>
        </header>

        {/* Visual Document Canvas */}
        <div className="doc-viewer-canvas">
          <div
            className="doc-viewer-paper"
            style={{
              transform: `scale(${zoomPercent / 100})`,
              transformOrigin: 'top center',
            }}
          >
            <div className="doc-viewer-paper__frame">
              <div className="doc-viewer-paper__top">
                <div className="doc-viewer-paper__seal" aria-hidden="true">
                  <svg
                    width="24"
                    height="24"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  >
                    <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
                    <path d="m9 12 2 2 4-4" />
                  </svg>
                </div>
                <div className="doc-viewer-paper__heading-block">
                  <span className="doc-viewer-paper__authority">
                    {headerInfo.authority}
                  </span>
                  <h3 className="doc-viewer-paper__doc-title">
                    {headerInfo.docType}
                  </h3>
                </div>
                <span className="doc-viewer-paper__watermark">
                  Sample Preview
                </span>
              </div>

              <div className="doc-viewer-paper__divider" />

              <p className="doc-viewer-paper__statement">
                {headerInfo.summaryLine}
              </p>

              <dl className="doc-viewer-paper__grid">
                {fields.map((field) => (
                  <div key={field.label} className="doc-viewer-paper__field">
                    <dt className="doc-viewer-paper__label">{field.label}</dt>
                    <dd
                      className={`doc-viewer-paper__value${field.mono ? ' data-table__mono-text' : ''}`}
                    >
                      {field.value}
                    </dd>
                  </div>
                ))}
              </dl>

              <div className="doc-viewer-paper__footer">
                <div className="doc-viewer-paper__sig">
                  <span className="doc-viewer-paper__sig-line" />
                  <span className="doc-viewer-paper__sig-label">
                    Issuing Authority Stamp &amp; Signature
                  </span>
                </div>
                <div className="doc-viewer-paper__stamp">
                  <span className="doc-viewer-paper__stamp-title">
                    FILE ATTACHED
                  </span>
                  <span className="doc-viewer-paper__stamp-ref">
                    {doc.referenceCode}
                  </span>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Bottom Navigation & Status Bar */}
        <footer className="doc-viewer-footer">
          <div className="doc-viewer-footer__status">
            <StatusBadge
              label={doc.status}
              variant={getDocumentStatusVariant(doc.status)}
            />
            <span className="doc-viewer-footer__meta">
              Uploaded {doc.submittedDate} · Ref: {doc.referenceCode}
            </span>
          </div>

          <div className="doc-viewer-footer__nav">
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              disabled={safeIndex <= 0}
              onClick={() => onSelectIndex(safeIndex - 1)}
            >
              ← Previous
            </button>
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              disabled={safeIndex >= documents.length - 1}
              onClick={() => onSelectIndex(safeIndex + 1)}
            >
              Next →
            </button>
          </div>
        </footer>
      </div>
    </div>
  )
}
