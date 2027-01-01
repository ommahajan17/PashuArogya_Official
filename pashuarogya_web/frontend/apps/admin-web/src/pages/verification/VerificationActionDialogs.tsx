import { useId, useRef, useState, type FormEvent } from 'react'
import { useModalFocusTrap } from '../../utils/useModalFocusTrap'
import {
  ADDITIONAL_DOCUMENT_OPTIONS,
  REJECTION_REASON_PRESETS,
  type VerificationTabId,
} from './verificationData'

export interface RejectApplicationDialogProps {
  open: boolean
  applicantName: string
  category: VerificationTabId
  initialReason?: string
  onConfirm: (reason: string) => void
  onCancel: () => void
}

export function RejectApplicationDialog(props: RejectApplicationDialogProps) {
  if (!props.open) {
    return null
  }
  return <RejectApplicationDialogContent {...props} />
}

function RejectApplicationDialogContent({
  open,
  applicantName,
  category,
  initialReason = '',
  onConfirm,
  onCancel,
}: RejectApplicationDialogProps) {
  const baseId = useId()
  const titleId = `${baseId}-title`
  const descriptionId = `${baseId}-description`
  const reasonId = `${baseId}-reason`
  const errorId = `${baseId}-error`

  const dialogRef = useRef<HTMLDivElement>(null)
  const textareaRef = useRef<HTMLTextAreaElement>(null)

  const [reason, setReason] = useState(initialReason)
  const [error, setError] = useState<string | null>(null)

  useModalFocusTrap(open, onCancel, dialogRef, textareaRef)

  const presets = REJECTION_REASON_PRESETS[category]

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const trimmed = reason.trim()
    if (trimmed.length < 5) {
      setError(
        'A rejection reason is required (enter at least 5 characters or pick a reason above).'
      )
      textareaRef.current?.focus()
      return
    }
    setError(null)
    onConfirm(trimmed)
  }

  return (
    <div
      className="confirm-dialog-backdrop"
      onClick={onCancel}
      role="presentation"
    >
      <div
        ref={dialogRef}
        className="confirm-dialog confirm-dialog--danger verification-action-dialog"
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        aria-describedby={descriptionId}
        onClick={(event) => event.stopPropagation()}
      >
        <form onSubmit={handleSubmit} noValidate>
          <div className="confirm-dialog__header">
            <span
              className="confirm-dialog__icon confirm-dialog__icon--danger"
              aria-hidden="true"
            >
              <svg
                width="20"
                height="20"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z" />
                <path d="M12 9v4" />
                <path d="M12 17h.01" />
              </svg>
            </span>
            <div className="confirm-dialog__content">
              <h2 id={titleId} className="confirm-dialog__title">
                Reject {applicantName}?
              </h2>
              <p id={descriptionId} className="confirm-dialog__description">
                Provide a clear rejection reason before confirming. This updates
                the application status to Rejected immediately in local mock
                state.
              </p>
            </div>
          </div>

          <div className="verification-dialog-body">
            <div className="verification-preset-group">
              <span className="verification-preset-label">
                Quick Rejection Reasons
              </span>
              <div className="verification-preset-chips">
                {presets.map((preset) => (
                  <button
                    key={preset}
                    type="button"
                    className={`verification-preset-chip${reason.trim() === preset ? ' is-selected' : ''}`}
                    onClick={() => {
                      setReason(preset)
                      setError(null)
                    }}
                  >
                    {preset}
                  </button>
                ))}
              </div>
            </div>

            <div className="form-field">
              <label htmlFor={reasonId} className="form-label">
                Rejection Reason <span aria-hidden="true">*</span>
              </label>
              <textarea
                ref={textareaRef}
                id={reasonId}
                className="form-input verification-note-input"
                rows={3}
                required
                placeholder="Explain why this application is being rejected..."
                value={reason}
                aria-required="true"
                aria-invalid={error ? 'true' : 'false'}
                aria-describedby={error ? errorId : undefined}
                onChange={(event) => {
                  setReason(event.target.value)
                  if (error) {
                    setError(null)
                  }
                }}
              />
              {error ? (
                <span id={errorId} className="form-error" role="alert">
                  {error}
                </span>
              ) : null}
            </div>
          </div>

          <div className="confirm-dialog__actions">
            <button
              type="button"
              className="btn btn-secondary"
              onClick={onCancel}
            >
              Cancel
            </button>
            <button type="submit" className="btn btn-danger">
              Confirm Rejection
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

export interface RequestDocumentsDialogProps {
  open: boolean
  applicantName: string
  category: VerificationTabId
  initialNote?: string
  onConfirm: (documents: string[], note: string) => void
  onCancel: () => void
}

export function RequestDocumentsDialog(props: RequestDocumentsDialogProps) {
  if (!props.open) {
    return null
  }
  return <RequestDocumentsDialogContent {...props} />
}

function RequestDocumentsDialogContent({
  open,
  applicantName,
  category,
  initialNote = '',
  onConfirm,
  onCancel,
}: RequestDocumentsDialogProps) {
  const baseId = useId()
  const titleId = `${baseId}-title`
  const descriptionId = `${baseId}-description`
  const noteId = `${baseId}-note`
  const errorId = `${baseId}-error`

  const dialogRef = useRef<HTMLDivElement>(null)
  const cancelButtonRef = useRef<HTMLButtonElement>(null)

  const [selectedDocs, setSelectedDocs] = useState<string[]>([])
  const [note, setNote] = useState(initialNote)
  const [error, setError] = useState<string | null>(null)

  useModalFocusTrap(open, onCancel, dialogRef, cancelButtonRef)

  const documentOptions = ADDITIONAL_DOCUMENT_OPTIONS[category]

  function handleToggleDocument(docName: string) {
    setSelectedDocs((prev) =>
      prev.includes(docName)
        ? prev.filter((item) => item !== docName)
        : [...prev, docName]
    )
    if (error) {
      setError(null)
    }
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const trimmedNote = note.trim()
    if (selectedDocs.length === 0 && trimmedNote.length < 5) {
      setError(
        'Select at least one additional document to request or enter instructions (at least 5 characters).'
      )
      return
    }
    setError(null)
    onConfirm(selectedDocs, trimmedNote)
  }

  return (
    <div
      className="confirm-dialog-backdrop"
      onClick={onCancel}
      role="presentation"
    >
      <div
        ref={dialogRef}
        className="confirm-dialog confirm-dialog--default verification-action-dialog"
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        aria-describedby={descriptionId}
        onClick={(event) => event.stopPropagation()}
      >
        <form onSubmit={handleSubmit} noValidate>
          <div className="confirm-dialog__header">
            <span
              className="confirm-dialog__icon confirm-dialog__icon--default"
              aria-hidden="true"
            >
              <svg
                width="20"
                height="20"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
                <polyline points="14 2 14 8 20 8" />
                <line x1="12" y1="18" x2="12" y2="12" />
                <line x1="9" y1="15" x2="15" y2="15" />
              </svg>
            </span>
            <div className="confirm-dialog__content">
              <h2 id={titleId} className="confirm-dialog__title">
                Request Additional Documents — {applicantName}
              </h2>
              <p id={descriptionId} className="confirm-dialog__description">
                Choose the documents or clarifications needed from the
                applicant. Status updates immediately to More Info Requested in
                local mock state.
              </p>
            </div>
          </div>

          <div className="verification-dialog-body">
            <fieldset className="verification-doc-checklist">
              <legend className="form-label">
                Select Additional Documents to Request
              </legend>
              <div className="verification-doc-checklist__items">
                {documentOptions.map((docOption) => {
                  const isChecked = selectedDocs.includes(docOption)
                  return (
                    <label
                      key={docOption}
                      className={`verification-doc-check-item${isChecked ? ' is-checked' : ''}`}
                    >
                      <input
                        type="checkbox"
                        checked={isChecked}
                        onChange={() => handleToggleDocument(docOption)}
                      />
                      <span>{docOption}</span>
                    </label>
                  )
                })}
              </div>
            </fieldset>

            <div className="form-field">
              <label htmlFor={noteId} className="form-label">
                Additional Instructions (Optional if documents selected)
              </label>
              <textarea
                id={noteId}
                className="form-input verification-note-input"
                rows={3}
                placeholder="Add any specific instructions for the applicant (e.g., clearer photo, signed copy, updated validity date)..."
                value={note}
                onChange={(event) => {
                  setNote(event.target.value)
                  if (error) {
                    setError(null)
                  }
                }}
              />
            </div>

            {error ? (
              <span id={errorId} className="form-error" role="alert">
                {error}
              </span>
            ) : null}
          </div>

          <div className="confirm-dialog__actions">
            <button
              ref={cancelButtonRef}
              type="button"
              className="btn btn-secondary"
              onClick={onCancel}
            >
              Cancel
            </button>
            <button type="submit" className="btn btn-primary">
              Send Document Request
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
