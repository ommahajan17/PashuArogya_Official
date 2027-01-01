import { useState } from 'react'
import {
  CheckCircleIcon,
  CloseIcon,
  EyeIcon,
  FileTextIcon,
} from '../icons/PharmacyIcons'
import type { SupportTicketRecord } from './helpContent'

interface MySupportRequestsSectionProps {
  tickets: SupportTicketRecord[]
  onToggleTicketStatus: (ticketId: string) => void
  onAddFollowUp: (ticketId: string, note: string) => void
}

export function MySupportRequestsSection({
  tickets,
  onToggleTicketStatus,
  onAddFollowUp,
}: MySupportRequestsSectionProps) {
  const [selectedTicketId, setSelectedTicketId] = useState<string | null>(null)
  const [followUpText, setFollowUpText] = useState('')

  const selectedTicket =
    tickets.find((t) => t.id === selectedTicketId) ?? null

  function handleSaveFollowUp() {
    if (!selectedTicket || !followUpText.trim()) return
    onAddFollowUp(selectedTicket.id, followUpText.trim())
    setFollowUpText('')
  }

  return (
    <section className="dash-card" aria-labelledby="my-support-requests-heading">
      <div className="dash-card-header">
        <h2 id="my-support-requests-heading" className="dash-card-title">
          My Support Requests
        </h2>
        {tickets.length > 0 && (
          <span className="demo-inline-pill">{tickets.length} DEMO</span>
        )}
      </div>

      {tickets.length === 0 ? (
        <div className="table-empty-state">
          <div
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
              width: 38,
              height: 38,
              borderRadius: '50%',
              backgroundColor: 'var(--pa-surface-tint)',
              color: 'var(--pa-primary-ink)',
              marginBottom: '6px',
            }}
          >
            <FileTextIcon size={18} />
          </div>
          <div className="table-empty-title">No support requests yet</div>
          <div>Submitted requests appear here.</div>
        </div>
      ) : (
        <div className="support-ticket-list">
          {tickets.map((ticket) => (
            <article key={ticket.id} className="support-ticket-card">
              <div
                style={{
                  display: 'flex',
                  alignItems: 'flex-start',
                  justifyContent: 'space-between',
                  gap: '10px',
                }}
              >
                <div>
                  <div
                    style={{
                      display: 'flex',
                      alignItems: 'center',
                      flexWrap: 'wrap',
                      gap: '8px',
                    }}
                  >
                    <span style={{ fontWeight: 800, fontSize: '0.82rem', color: 'var(--pa-primary-ink)' }}>
                      {ticket.id}
                    </span>
                    <span
                      className={`status-chip ${
                        ticket.status === 'RESOLVED'
                          ? 'status-chip--instock'
                          : 'status-chip--lowstock'
                      }`}
                    >
                      <span>{ticket.status === 'RESOLVED' ? 'Resolved' : 'Open'}</span>
                    </span>
                  </div>
                  <h3 style={{ fontSize: '0.9rem', fontWeight: 700, color: 'var(--pa-text-main)', marginTop: '4px' }}>
                    {ticket.subject}
                  </h3>
                  <div style={{ fontSize: '0.75rem', color: 'var(--pa-text-muted)', marginTop: '2px' }}>
                    {ticket.category} • {ticket.createdAt}
                  </div>
                </div>

                <button
                  type="button"
                  className="btn-action btn-action-view"
                  onClick={() => setSelectedTicketId(ticket.id)}
                >
                  <EyeIcon size={14} />
                  <span>View</span>
                </button>
              </div>
            </article>
          ))}
        </div>
      )}

      {/* Ticket Details Modal */}
      {selectedTicket && (
        <div
          className="modal-overlay"
          role="dialog"
          aria-modal="true"
          aria-labelledby="ticket-modal-title"
          onClick={(e) => {
            if (e.target === e.currentTarget) setSelectedTicketId(null)
          }}
        >
          <div className="modal-card-lg">
            <div
              style={{
                display: 'flex',
                alignItems: 'flex-start',
                justifyContent: 'space-between',
                gap: '12px',
                borderBottom: '1px solid var(--pa-border)',
                paddingBottom: '12px',
                marginBottom: '14px',
              }}
            >
              <div>
                <span style={{ fontSize: '0.75rem', fontWeight: 700, color: 'var(--pa-secondary-ink)' }}>
                  {selectedTicket.id} (Demo)
                </span>
                <h3
                  id="ticket-modal-title"
                  style={{ fontSize: '1.12rem', fontWeight: 800, color: 'var(--pa-forest-ink)', marginTop: '2px' }}
                >
                  {selectedTicket.subject}
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setSelectedTicketId(null)}
                aria-label="Close ticket modal"
                style={{ color: 'var(--pa-text-muted)', padding: '4px' }}
              >
                <CloseIcon size={18} />
              </button>
            </div>

            <div className="drawer-info-grid" style={{ marginBottom: '14px' }}>
              <div className="drawer-info-card">
                <span className="drawer-info-label">Category</span>
                <div className="drawer-info-value">{selectedTicket.category}</div>
              </div>
              <div className="drawer-info-card">
                <span className="drawer-info-label">Status</span>
                <div style={{ marginTop: '4px' }}>
                  <span
                    className={`status-chip ${
                      selectedTicket.status === 'RESOLVED'
                        ? 'status-chip--instock'
                        : 'status-chip--lowstock'
                    }`}
                  >
                    <span>
                      {selectedTicket.status === 'RESOLVED' ? 'Resolved (Demo)' : 'Open (Demo)'}
                    </span>
                  </span>
                </div>
              </div>
            </div>

            <div style={{ marginBottom: '14px' }}>
              <div className="drawer-message-box">{selectedTicket.description}</div>
              {selectedTicket.attachmentName && (
                <div style={{ fontSize: '0.78rem', color: 'var(--pa-secondary-ink)', marginTop: '6px', fontWeight: 600 }}>
                  Attachment: {selectedTicket.attachmentName}
                </div>
              )}
            </div>

            {selectedTicket.followUpNote && (
              <div
                style={{
                  marginBottom: '14px',
                  padding: '10px 12px',
                  borderRadius: '8px',
                  backgroundColor: 'var(--status-instock-bg)',
                  border: '1px solid var(--pa-border)',
                  fontSize: '0.84rem',
                  color: 'var(--pa-text-main)',
                }}
              >
                <strong>Note:</strong> {selectedTicket.followUpNote}
              </div>
            )}

            <div style={{ display: 'flex', gap: '8px', marginBottom: '14px' }}>
              <input
                type="text"
                className="form-input"
                value={followUpText}
                onChange={(e) => setFollowUpText(e.target.value)}
                placeholder="Add follow-up note..."
                style={{ flex: 1 }}
              />
              <button
                type="button"
                className="btn-secondary"
                disabled={!followUpText.trim()}
                onClick={handleSaveFollowUp}
              >
                Save Note
              </button>
            </div>

            <div
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                gap: '10px',
                borderTop: '1px solid #e2ebe4',
                paddingTop: '12px',
              }}
            >
              <button
                type="button"
                className="btn-secondary"
                onClick={() => onToggleTicketStatus(selectedTicket.id)}
              >
                <CheckCircleIcon size={15} />
                <span>
                  {selectedTicket.status === 'RESOLVED'
                    ? 'Reopen'
                    : 'Mark Resolved'}
                </span>
              </button>
              <button
                type="button"
                className="btn-primary"
                onClick={() => setSelectedTicketId(null)}
              >
                Close
              </button>
            </div>
          </div>
        </div>
      )}
    </section>
  )
}
