import { useRef, useState } from 'react'
import type { DocumentSlotId, VerifiedDocumentRecord } from '../../types/auth'
import type { VerificationStatus } from '../../types/pharmacy'
import {
  formatFileSize,
  REGISTRATION_DOCUMENT_SLOTS,
  verifyUploadedDocument,
} from '../../utils/documentVerification'
import {
  AlertTriangleIcon,
  CheckCircleIcon,
  FileTextIcon,
  ShieldCheckIcon,
  UploadIcon,
} from '../icons/PharmacyIcons'

interface VerificationDocumentsSectionProps {
  verificationStatus: VerificationStatus
  documents?: readonly VerifiedDocumentRecord[]
  drugLicenseNumber?: string
  licenseExpiryDate?: string
  onReplaceDocument?: (
    doc: VerifiedDocumentRecord,
  ) => Promise<{ ok: boolean; message: string }>
}

export function VerificationDocumentsSection({
  verificationStatus,
  documents = [],
  drugLicenseNumber,
  licenseExpiryDate,
  onReplaceDocument,
}: VerificationDocumentsSectionProps) {
  const [localDocs, setLocalDocs] = useState<Partial<Record<DocumentSlotId, VerifiedDocumentRecord>>>({})
  const [docError, setDocError] = useState<string | null>(null)
  const [docSuccess, setDocSuccess] = useState<string | null>(null)
  const [checkingSlot, setCheckingSlot] = useState<DocumentSlotId | null>(null)
  const fileRefs = useRef<Partial<Record<DocumentSlotId, HTMLInputElement | null>>>({})

  const displaySlots = REGISTRATION_DOCUMENT_SLOTS.filter((slot) => {
    if (!slot.required) {
      return documents.some((d) => d.slotId === slot.id) || Boolean(localDocs[slot.id])
    }
    return true
  })

  async function handleSelectFile(slotId: DocumentSlotId, file: File) {
    const slot = REGISTRATION_DOCUMENT_SLOTS.find((s) => s.id === slotId)
    if (!slot) return

    setCheckingSlot(slotId)
    setDocError(null)
    setDocSuccess(null)

    const result = await verifyUploadedDocument({
      file,
      slotId,
      title: slot.title,
      required: slot.required,
      allowPdf: slotId !== 'storefront-photo',
      referenceNumber: drugLicenseNumber,
      expiryDate: licenseExpiryDate,
    })

    setCheckingSlot(null)

    if (!result.ok) {
      setDocError(result.error)
      return
    }

    if (onReplaceDocument) {
      const saved = await onReplaceDocument(result.document)
      if (!saved.ok) {
        setDocError(saved.message)
        return
      }
      setDocSuccess(saved.message)
    } else {
      setLocalDocs((prev) => ({ ...prev, [slotId]: result.document }))
      setDocSuccess(`${slot.title} passed format & SHA-256 verification.`)
    }
  }

  return (
    <section className="dash-card" aria-labelledby="verification-docs-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <ShieldCheckIcon size={18} />
          </span>
          <h2 id="verification-docs-heading" className="dash-card-title">
            Verification Documents
          </h2>
        </div>

        <span
          className={`status-chip ${
            verificationStatus === 'VERIFIED'
              ? 'status-chip--instock'
              : 'status-chip--unknown'
          }`}
        >
          {verificationStatus === 'VERIFIED' && <CheckCircleIcon size={13} />}
          <span>{verificationStatus}</span>
        </span>
      </div>

      {docError && (
        <div className="toast-feedback toast-feedback--error" style={{ marginBottom: '12px' }} role="alert">
          <AlertTriangleIcon size={16} />
          <span>{docError}</span>
        </div>
      )}

      {docSuccess && (
        <div className="toast-feedback toast-feedback--success" style={{ marginBottom: '12px' }} role="status">
          <CheckCircleIcon size={16} />
          <span>{docSuccess}</span>
        </div>
      )}

      <div className="profile-doc-grid">
        {displaySlots.map((slot) => {
          const verifiedDoc =
            localDocs[slot.id] ?? documents.find((d) => d.slotId === slot.id)
          const isChecking = checkingSlot === slot.id

          return (
            <article key={slot.id} className="profile-doc-card" style={{ alignItems: 'center' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px', minWidth: 0, flex: 1 }}>
                <div className="profile-doc-icon" aria-hidden="true">
                  <FileTextIcon size={18} />
                </div>
                <div style={{ minWidth: 0 }}>
                  <h3 style={{ fontSize: '0.9rem', fontWeight: 700, color: 'var(--pa-text-main)' }}>
                    {slot.title}
                  </h3>
                  <div
                    style={{
                      marginTop: '4px',
                      fontSize: '0.77rem',
                      color: verifiedDoc ? 'var(--pa-primary-ink)' : 'var(--pa-text-muted)',
                      fontWeight: verifiedDoc ? 600 : 500,
                      whiteSpace: 'nowrap',
                      overflow: 'hidden',
                      textOverflow: 'ellipsis',
                    }}
                  >
                    {isChecking
                      ? 'Verifying file signature...'
                      : verifiedDoc
                        ? `${verifiedDoc.fileName} · ${verifiedDoc.detectedFormat} (${formatFileSize(verifiedDoc.fileSizeBytes)}) · ${verifiedDoc.sha256Short}`
                        : 'Pending upload'}
                  </div>
                </div>
              </div>

              <div style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', flexShrink: 0 }}>
                <input
                  ref={(el) => {
                    fileRefs.current[slot.id] = el
                  }}
                  type="file"
                  accept={slot.id === 'storefront-photo' ? 'image/jpeg,image/png' : '.pdf,image/jpeg,image/png'}
                  style={{ display: 'none' }}
                  onChange={(e) => {
                    const file = e.target.files?.[0]
                    e.target.value = ''
                    if (file) {
                      void handleSelectFile(slot.id, file)
                    }
                  }}
                  aria-label={`Select ${slot.title}`}
                />
                <button
                  type="button"
                  className="btn-action btn-action-edit"
                  disabled={isChecking}
                  onClick={() => fileRefs.current[slot.id]?.click()}
                >
                  <UploadIcon size={13} />
                  <span>{verifiedDoc ? 'Replace' : 'Upload'}</span>
                </button>
              </div>
            </article>
          )
        })}
      </div>
    </section>
  )
}
