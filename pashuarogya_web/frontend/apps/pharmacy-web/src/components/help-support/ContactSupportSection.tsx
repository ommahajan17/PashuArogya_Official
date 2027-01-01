import { useRef, useState, type ChangeEvent, type FormEvent } from 'react'
import type { DataConnectionStatus } from '../../types/pharmacy'
import { isBackendConfigured } from '../../services/pharmacyApi'
import {
  AlertTriangleIcon,
  CheckCircleIcon,
  CloseIcon,
  SendIcon,
  TagIcon,
} from '../icons/PharmacyIcons'
import { ThemedSelect } from '../ThemedSelect'
import type { SupportTicketRecord } from './helpContent'

interface SupportFormValues {
  subject: string
  category: string
  urgency: 'Normal' | 'High'
  description: string
}

type SupportFormErrors = Partial<Record<'subject' | 'category' | 'description' | 'attachment', string>>

const EMPTY_FORM: SupportFormValues = {
  subject: '',
  category: '',
  urgency: 'Normal',
  description: '',
}

const SUPPORT_CATEGORIES = [
  'Account & Verification',
  'Medicines Catalogue',
  'Inventory & Stock Status',
  'Farmer Inquiries',
  'Location & Operating Hours',
  'Technical Issue',
]

const MAX_ATTACHMENT_BYTES = 5 * 1024 * 1024

interface ContactSupportSectionProps {
  connectionStatus: DataConnectionStatus
  prefillCategory?: string
  prefillSubject?: string
  onSubmitDemoTicket: (ticket: SupportTicketRecord) => void
}

export function ContactSupportSection({
  connectionStatus,
  prefillCategory,
  prefillSubject,
  onSubmitDemoTicket,
}: ContactSupportSectionProps) {
  const [formValues, setFormValues] = useState<SupportFormValues>(() => ({
    ...EMPTY_FORM,
    category: prefillCategory || '',
    subject: prefillSubject || '',
  }))
  const [attachmentName, setAttachmentName] = useState<string>('')
  const [errors, setErrors] = useState<SupportFormErrors>({})
  const [isSubmitting, setIsSubmitting] = useState(false)
  const [feedback, setFeedback] = useState<{
    type: 'success' | 'error'
    message: string
  } | null>(null)
  const fileInputRef = useRef<HTMLInputElement>(null)

  function validate(): SupportFormErrors {
    const next: SupportFormErrors = {}
    if (!formValues.subject.trim()) {
      next.subject = 'Subject is required.'
    }
    if (!formValues.category.trim()) {
      next.category = 'Select a category.'
    }
    if (!formValues.description.trim()) {
      next.description = 'Description is required.'
    } else if (formValues.description.trim().length < 15) {
      next.description = 'Enter at least 15 characters.'
    }
    return next
  }

  function handleFileSelect(e: ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0]
    if (!file) {
      setAttachmentName('')
      return
    }
    const allowedTypes = ['image/png', 'image/jpeg', 'application/pdf']
    if (!allowedTypes.includes(file.type)) {
      setErrors((p) => ({ ...p, attachment: 'Use PNG, JPG, or PDF only.' }))
      setAttachmentName('')
      return
    }
    if (file.size > MAX_ATTACHMENT_BYTES) {
      setErrors((p) => ({ ...p, attachment: 'Max file size is 5 MB.' }))
      setAttachmentName('')
      return
    }
    setErrors((p) => ({ ...p, attachment: undefined }))
    setAttachmentName(file.name)
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    const validationErrors = validate()
    setErrors(validationErrors)
    if (Object.keys(validationErrors).length > 0) return

    setIsSubmitting(true)
    setFeedback(null)

    try {
      await new Promise((resolve) => setTimeout(resolve, 250))

      if (isBackendConfigured() || connectionStatus !== 'demo') {
        setFeedback({
          type: 'error',
          message:
            'Backend support ticket API is not connected yet. Request not sent.',
        })
        return
      }

      const nowFormatted = new Date().toLocaleString('en-IN', {
        day: '2-digit',
        month: 'short',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit',
        hour12: true,
      })

      const ticketId = `#SUP-DEMO-${Math.floor(1000 + Math.random() * 9000)}`
      const newTicket: SupportTicketRecord = {
        id: ticketId,
        subject: formValues.subject.trim(),
        category: formValues.category.trim(),
        urgency: formValues.urgency,
        description: formValues.description.trim(),
        attachmentName: attachmentName || undefined,
        status: 'OPEN',
        createdAt: nowFormatted,
        updatedAt: nowFormatted,
        isDemo: true,
      }

      onSubmitDemoTicket(newTicket)
      setFormValues(EMPTY_FORM)
      setAttachmentName('')
      if (fileInputRef.current) {
        fileInputRef.current.value = ''
      }
      setFeedback({
        type: 'success',
        message: `Demo request ${ticketId} created.`,
      })
    } finally {
      setIsSubmitting(false)
    }
  }

  function handleReset() {
    setFormValues(EMPTY_FORM)
    setAttachmentName('')
    if (fileInputRef.current) {
      fileInputRef.current.value = ''
    }
    setErrors({})
    setFeedback(null)
  }

  return (
    <section
      id="contact-support-section"
      className="dash-card"
      style={{ borderColor: '#cce7d4' }}
      aria-labelledby="contact-support-heading"
    >
      <div className="dash-card-header">
        <h2 id="contact-support-heading" className="dash-card-title">
          Contact Support
        </h2>
        {connectionStatus === 'demo' && (
          <span className="demo-inline-pill">DEMO MODE</span>
        )}
      </div>

      {feedback && (
        <div
          className={`toast-feedback ${
            feedback.type === 'error' ? 'toast-feedback--error' : ''
          }`}
          style={{ marginBottom: '14px' }}
          role={feedback.type === 'error' ? 'alert' : 'status'}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            {feedback.type === 'error' ? (
              <AlertTriangleIcon size={17} />
            ) : (
              <CheckCircleIcon size={17} />
            )}
            <span>{feedback.message}</span>
          </div>
          <button
            type="button"
            onClick={() => setFeedback(null)}
            aria-label="Dismiss feedback"
            style={{ color: 'inherit', padding: '2px 6px' }}
          >
            <CloseIcon size={14} />
          </button>
        </div>
      )}

      <form onSubmit={handleSubmit} noValidate>
        <div className="form-grid">
          <div className="form-field is-full">
            <label htmlFor="support-subject" className="form-label">
              Subject <span style={{ color: '#b91c1c' }}>*</span>
            </label>
            <input
              id="support-subject"
              type="text"
              className="form-input"
              value={formValues.subject}
              onChange={(e) => {
                setFormValues((p) => ({ ...p, subject: e.target.value }))
                setErrors((p) => ({ ...p, subject: undefined }))
              }}
              placeholder="Summary of the issue"
            />
            {errors.subject && <span className="form-error">{errors.subject}</span>}
          </div>

          <div className="form-field">
            <label htmlFor="support-category" className="form-label">
              Category <span style={{ color: '#b91c1c' }}>*</span>
            </label>
            <ThemedSelect
              id="support-category"
              ariaLabel="Category"
              placeholder="Select category"
              leadingIcon={<TagIcon size={14} />}
              value={formValues.category}
              options={SUPPORT_CATEGORIES.map((cat) => ({
                value: cat,
                label: cat,
                icon: <TagIcon size={14} />,
              }))}
              onChange={(val) => {
                setFormValues((p) => ({ ...p, category: val }))
                setErrors((p) => ({ ...p, category: undefined }))
              }}
            />
            {errors.category && <span className="form-error">{errors.category}</span>}
          </div>

          <div className="form-field">
            <label htmlFor="support-urgency" className="form-label">
              Priority
            </label>
            <ThemedSelect<'Normal' | 'High'>
              id="support-urgency"
              ariaLabel="Priority"
              value={formValues.urgency}
              options={[
                { value: 'Normal', label: 'Normal', dotColor: '#15803d' },
                { value: 'High', label: 'High', dotColor: '#b45309' },
              ]}
              onChange={(val) =>
                setFormValues((p) => ({
                  ...p,
                  urgency: val,
                }))
              }
            />
          </div>

          <div className="form-field is-full">
            <label htmlFor="support-description" className="form-label">
              Description <span style={{ color: '#b91c1c' }}>*</span>
            </label>
            <textarea
              id="support-description"
              className="form-input"
              rows={3}
              value={formValues.description}
              onChange={(e) => {
                setFormValues((p) => ({ ...p, description: e.target.value }))
                setErrors((p) => ({ ...p, description: undefined }))
              }}
              placeholder="Describe what happened..."
              style={{ height: 'auto', padding: '10px 12px', resize: 'vertical' }}
            />
            {errors.description && (
              <span className="form-error">{errors.description}</span>
            )}
          </div>

          <div className="form-field is-full">
            <label htmlFor="support-attachment" className="form-label">
              Attachment (optional)
            </label>
            <input
              ref={fileInputRef}
              id="support-attachment"
              type="file"
              accept=".png,.jpg,.jpeg,.pdf"
              onChange={handleFileSelect}
              style={{ fontSize: '0.82rem', color: 'var(--pa-text-secondary)' }}
            />
            {attachmentName && (
              <span style={{ fontSize: '0.78rem', color: 'var(--pa-secondary-ink)', fontWeight: 600 }}>
                {attachmentName}
              </span>
            )}
            {errors.attachment && (
              <span className="form-error">{errors.attachment}</span>
            )}
          </div>
        </div>

        <div
          style={{
            marginTop: '14px',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'flex-end',
            gap: '10px',
          }}
        >
          <button
            type="button"
            className="btn-secondary"
            onClick={handleReset}
            disabled={isSubmitting}
          >
            Clear
          </button>
          <button type="submit" className="btn-primary" disabled={isSubmitting}>
            <SendIcon size={15} />
            <span>{isSubmitting ? 'Submitting…' : 'Submit Request'}</span>
          </button>
        </div>
      </form>
    </section>
  )
}
