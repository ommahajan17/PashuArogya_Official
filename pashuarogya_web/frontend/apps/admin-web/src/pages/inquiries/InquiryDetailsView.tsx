import { type FormEvent, useState } from 'react'
import { StatusBadge } from '../../components/StatusBadge'
import {
  getInquiryRoleVariant,
  getInquiryStatusVariant,
  type InquiryRecord,
  type InquiryStatus,
} from './inquiriesData'

export interface InquiryDetailsViewProps {
  record: InquiryRecord
  onBack: () => void
  onUpdateInquiry: (
    id: string,
    updates: { status: InquiryStatus; adminReply?: string; repliedDate?: string }
  ) => void
}

export function InquiryDetailsView({
  record,
  onBack,
  onUpdateInquiry,
}: InquiryDetailsViewProps) {
  const [replyText, setReplyText] = useState(record.adminReply ?? '')
  const [replyError, setReplyError] = useState<string | null>(null)

  function handleSendReply(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const trimmed = replyText.trim()
    if (trimmed.length < 5) {
      setReplyError('Please write a brief reply (at least 5 characters).')
      return
    }

    const todayLabel = new Date().toLocaleDateString('en-GB', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
    })

    setReplyError(null)
    onUpdateInquiry(record.id, {
      status: 'Replied',
      adminReply: trimmed,
      repliedDate: todayLabel,
    })
  }

  function handleMarkInProgress() {
    onUpdateInquiry(record.id, {
      status: 'In Progress',
    })
  }

  return (
    <div className="dashboard-page">
      <div className="inquiry-detail-topbar">
        <button
          type="button"
          className="btn btn-secondary btn-sm"
          onClick={onBack}
        >
          ← Back to Inquiries
        </button>

        <div className="inquiry-detail-topbar__actions">
          {record.status === 'New' ? (
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              onClick={handleMarkInProgress}
            >
              Mark In Progress
            </button>
          ) : null}
          <StatusBadge
            label={record.status}
            variant={getInquiryStatusVariant(record.status)}
          />
        </div>
      </div>

      <div className="inquiry-detail-shell">
        {/* Main Question & Reply Panel */}
        <div className="inquiry-detail-main">
          <section className="settings-panel-card" aria-label="Inquiry message">
            <div className="settings-panel-card__header settings-panel-card__header--split">
              <div>
                <div className="inquiry-detail-id">{record.id}</div>
                <h1 className="inquiry-detail-subject">{record.subject}</h1>
              </div>
              <StatusBadge
                label={record.role}
                variant={getInquiryRoleVariant(record.role)}
              />
            </div>

            <div className="settings-panel-card__body">
              <div className="inquiry-sender-row">
                <div className="inquiry-sender-avatar" aria-hidden="true">
                  {record.fullName
                    .split(' ')
                    .slice(0, 2)
                    .map((part) => part[0])
                    .join('')
                    .toUpperCase()}
                </div>
                <div className="inquiry-sender-meta">
                  <span className="inquiry-sender-name">{record.fullName}</span>
                  <span className="inquiry-sender-email">{record.email}</span>
                </div>
                <span className="inquiry-sender-date">
                  Received {record.submittedDate}
                </span>
              </div>

              <div className="inquiry-message-box">
                <p className="inquiry-message-text">{record.message}</p>
              </div>
            </div>
          </section>

          {/* Saved Admin Reply (if already replied) */}
          {record.adminReply ? (
            <section
              className="settings-panel-card"
              aria-label="Sent admin response"
            >
              <div className="settings-panel-card__header settings-panel-card__header--split">
                <h2 className="settings-panel-card__title">Admin Response</h2>
                {record.repliedDate ? (
                  <span className="inquiry-sender-date">
                    Replied {record.repliedDate}
                  </span>
                ) : null}
              </div>
              <div className="settings-panel-card__body">
                <p className="inquiry-message-text">{record.adminReply}</p>
              </div>
            </section>
          ) : null}

          {/* Reply Form */}
          <section
            className="settings-panel-card"
            aria-labelledby="inquiry-reply-heading"
          >
            <div className="settings-panel-card__header">
              <div>
                <h2
                  id="inquiry-reply-heading"
                  className="settings-panel-card__title"
                >
                  {record.adminReply ? 'Update Reply' : 'Reply to Inquiry'}
                </h2>
                <p className="settings-panel-card__subtitle">
                  Write a clear response for {record.fullName}.
                </p>
              </div>
            </div>

            <form onSubmit={handleSendReply} noValidate>
              <div className="settings-panel-card__body">
                <div className="form-field">
                  <label htmlFor="inquiry-reply-input" className="form-label">
                    Response Message
                  </label>
                  <textarea
                    id="inquiry-reply-input"
                    className="form-textarea"
                    rows={4}
                    placeholder="Type your response here..."
                    value={replyText}
                    aria-invalid={replyError ? 'true' : 'false'}
                    onChange={(event) => {
                      setReplyText(event.target.value)
                      if (replyError) {
                        setReplyError(null)
                      }
                    }}
                  />
                  {replyError ? (
                    <span className="form-error" role="alert">
                      {replyError}
                    </span>
                  ) : null}
                </div>
              </div>

              <div className="settings-panel-card__footer">
                <button type="submit" className="btn btn-primary">
                  {record.adminReply ? 'Save Updated Reply' : 'Send Reply'}
                </button>
              </div>
            </form>
          </section>
        </div>
      </div>
    </div>
  )
}
