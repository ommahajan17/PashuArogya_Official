import { useRef, useState } from 'react'
import {
  isAuthorizedPharmacyRole,
  replaceVerifiedDocumentInSession,
  simulateDemoVerificationTransition,
} from '../../services/pharmacyAuthService'
import type { DocumentSlotId, PharmacyAuthSession } from '../../types/auth'
import {
  formatFileSize,
  getPublicWebsiteUrl,
  REGISTRATION_DOCUMENT_SLOTS,
  verifyUploadedDocument,
} from '../../utils/documentVerification'
import {
  AlertTriangleIcon,
  ArrowLeftIcon,
  CheckCircleIcon,
  CheckIcon,
  ClockIcon,
  FileTextIcon,
  LogoutIcon,
  MoonIcon,
  StoreIcon,
  SunIcon,
  UploadIcon,
} from '../icons/PharmacyIcons'
import type { AppThemeMode } from '../PharmacyTopbar'

interface VerificationGateViewProps {
  session: PharmacyAuthSession
  theme: AppThemeMode
  onToggleTheme: () => void
  onSessionUpdated: (nextSession: PharmacyAuthSession) => void
  onSignOut: () => void
}

const REQUIRED_DOC_SLOTS = REGISTRATION_DOCUMENT_SLOTS.filter((s) => s.required)

export function VerificationGateView({
  session,
  theme,
  onToggleTheme,
  onSessionUpdated,
  onSignOut,
}: VerificationGateViewProps) {
  const [feedback, setFeedback] = useState<{
    type: 'success' | 'error'
    message: string
  } | null>(null)
  const [isUpdating, setIsUpdating] = useState(false)
  const fileRefs = useRef<Partial<Record<DocumentSlotId, HTMLInputElement | null>>>({})

  const roleAuthorized = isAuthorizedPharmacyRole(session.role)
  const status = session.verificationStatus

  async function handleReplaceDoc(slotId: DocumentSlotId, file: File) {
    const slot = REQUIRED_DOC_SLOTS.find((s) => s.id === slotId)
    if (!slot) return

    setIsUpdating(true)
    setFeedback(null)
    try {
      const checkResult = await verifyUploadedDocument({
        file,
        slotId,
        title: slot.title,
        required: true,
        allowPdf: true,
        referenceNumber: session.drugLicenseNumber,
        expiryDate: session.licenseExpiryDate,
      })

      if (!checkResult.ok) {
        setFeedback({ type: 'error', message: checkResult.error })
        return
      }

      const saveResult = await replaceVerifiedDocumentInSession(
        session,
        checkResult.document,
      )
      if (!saveResult.ok || !saveResult.session) {
        setFeedback({ type: 'error', message: saveResult.message })
        return
      }
      onSessionUpdated(saveResult.session)
      setFeedback({ type: 'success', message: saveResult.message })
    } finally {
      setIsUpdating(false)
    }
  }

  async function handleDemoTransition(nextStatus: 'VERIFIED' | 'REJECTED') {
    setIsUpdating(true)
    setFeedback(null)
    try {
      const result = await simulateDemoVerificationTransition(
        session,
        nextStatus,
        nextStatus === 'REJECTED'
          ? 'Document needs clearer Drug Licence scan.'
          : undefined,
      )
      if (!result.ok || !result.session) {
        setFeedback({ type: 'error', message: result.message })
        return
      }
      onSessionUpdated(result.session)
      setFeedback({ type: 'success', message: result.message })
    } finally {
      setIsUpdating(false)
    }
  }

  return (
    <div className="auth-portal-shell">
      <header className="auth-portal-topbar">
        <div className="auth-portal-brand">
          <div className="auth-brand-logo-ring">
            <img
              src="/images/logo-mark.png"
              alt="PashuArogya Official Logo"
              style={{ width: '100%', height: '100%', objectFit: 'contain' }}
            />
          </div>
          <div>
            <div className="auth-brand-title">PashuArogya</div>
            <div className="auth-brand-sub">{session.profile.pharmacyName}</div>
          </div>
        </div>

        <div className="auth-portal-topbar-actions">
          <a href={getPublicWebsiteUrl()} className="btn-secondary auth-back-public-btn">
            <ArrowLeftIcon size={15} />
            <span>Public Website</span>
          </a>
          <button
            type="button"
            className={`topbar-theme-icon-btn ${theme === 'dark' ? 'is-dark' : ''}`}
            onClick={onToggleTheme}
            aria-label={theme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode'}
          >
            <span className="topbar-theme-icon-wrap" aria-hidden="true">
              {theme === 'dark' ? <MoonIcon size={18} /> : <SunIcon size={18} />}
            </span>
          </button>
          <button type="button" className="btn-secondary" onClick={onSignOut}>
            <LogoutIcon size={15} />
            <span>Sign Out</span>
          </button>
        </div>
      </header>

      <main className="auth-portal-main">
        <div className="gate-container">
          {!roleAuthorized ? (
            <section className="dash-card">
              <h1 style={{ fontSize: '1.2rem', fontWeight: 800, color: 'var(--pa-text-main)' }}>
                Access Denied
              </h1>
              <p style={{ marginTop: '6px', fontSize: '0.88rem', color: 'var(--pa-text-secondary)' }}>
                Your account role is not authorized for the Pharmacy Portal.
              </p>
              <div style={{ marginTop: '16px' }}>
                <button type="button" className="btn-primary" onClick={onSignOut}>
                  <LogoutIcon size={15} />
                  <span>Return to Sign In</span>
                </button>
              </div>
            </section>
          ) : (
            <>
              <section className="dash-card">
                <div className="gate-hero-top">
                  <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                    <div className="profile-avatar-badge" aria-hidden="true">
                      <StoreIcon size={24} />
                    </div>
                    <div>
                      <h1 className="gate-title">{session.profile.pharmacyName}</h1>
                      <p className="gate-sub">
                        {session.profile.ownerName} · {session.drugLicenseNumber || 'Licence Pending'}
                      </p>
                    </div>
                  </div>

                  <span
                    className={`verification-pill ${status === 'REJECTED' || status === 'SUSPENDED'
                      ? 'is-rejected'
                      : 'is-pending'
                      }`}
                  >
                    {status === 'REJECTED' || status === 'SUSPENDED' ? (
                      <AlertTriangleIcon size={14} />
                    ) : (
                      <ClockIcon size={14} />
                    )}
                    <span>{status.replace(/_/g, ' ')}</span>
                  </span>
                </div>

                <div className="auth-stepper auth-stepper--three" style={{ marginTop: '16px' }}>
                  <div className="auth-step-pill is-done">
                    <span className="auth-step-num">
                      <CheckIcon size={12} />
                    </span>
                    <span>Registered</span>
                  </div>
                  <div className="auth-step-pill is-done">
                    <span className="auth-step-num">
                      <CheckIcon size={12} />
                    </span>
                    <span>Docs Verified</span>
                  </div>
                  <div
                    className={`auth-step-pill ${status === 'REJECTED' || status === 'SUSPENDED' ? '' : 'is-active'
                      }`}
                  >
                    <span className="auth-step-num">3</span>
                    <span>{status === 'REJECTED' ? 'Action Needed' : 'Admin Review'}</span>
                  </div>
                </div>

                {session.rejectionReason && status === 'REJECTED' && (
                  <div
                    className="toast-feedback toast-feedback--error"
                    style={{ marginTop: '14px' }}
                    role="alert"
                  >
                    <AlertTriangleIcon size={16} />
                    <span>{session.rejectionReason}</span>
                  </div>
                )}

                <p className="gate-boundary-msg">
                  Dashboard features remain locked until your application is verified.
                </p>
              </section>

              {feedback && (
                <div
                  className={`toast-feedback ${feedback.type === 'success'
                    ? 'toast-feedback--success'
                    : 'toast-feedback--error'
                    }`}
                  role="status"
                >
                  {feedback.type === 'success' ? (
                    <CheckCircleIcon size={16} />
                  ) : (
                    <AlertTriangleIcon size={16} />
                  )}
                  <span>{feedback.message}</span>
                </div>
              )}

              <section className="dash-card">
                <div className="dash-card-header">
                  <h2 className="dash-card-title">Verification Documents</h2>
                </div>

                <div className="auth-doc-list">
                  {REQUIRED_DOC_SLOTS.map((slot) => {
                    const doc = session.documents.find((d) => d.slotId === slot.id)
                    return (
                      <div
                        key={slot.id}
                        className={`auth-doc-card ${doc ? 'is-verified' : ''}`}
                      >
                        <div className="auth-doc-card-row">
                          <div className="profile-doc-icon" aria-hidden="true">
                            <FileTextIcon size={16} />
                          </div>
                          <div style={{ flex: 1, minWidth: 0 }}>
                            <div className="auth-doc-title">{slot.title}</div>
                            {doc ? (
                              <div className="auth-doc-verified-meta">
                                <CheckCircleIcon size={13} />
                                <span>
                                  {doc.fileName} ({formatFileSize(doc.fileSizeBytes)}) ·{' '}
                                  {doc.sha256Short}
                                </span>
                              </div>
                            ) : (
                              <div className="auth-doc-meta">Pending upload</div>
                            )}
                          </div>

                          <div>
                            <input
                              ref={(el) => {
                                fileRefs.current[slot.id] = el
                              }}
                              type="file"
                              accept=".pdf,image/jpeg,image/png"
                              style={{ display: 'none' }}
                              onChange={(e) => {
                                const picked = e.target.files?.[0]
                                e.target.value = ''
                                if (picked) {
                                  void handleReplaceDoc(slot.id, picked)
                                }
                              }}
                              aria-label={`Replace ${slot.title}`}
                            />
                            <button
                              type="button"
                              className="btn-action btn-action-edit"
                              disabled={isUpdating}
                              onClick={() => fileRefs.current[slot.id]?.click()}
                            >
                              <UploadIcon size={13} />
                              <span>{doc ? 'Replace' : 'Upload'}</span>
                            </button>
                          </div>
                        </div>
                      </div>
                    )
                  })}
                </div>
              </section>

              {session.authMode === 'demo_local' && (
                <div className="auth-demo-inline">
                  <span className="auth-demo-label">Demo Review:</span>
                  <button
                    type="button"
                    className="btn-primary"
                    style={{ minHeight: '34px', padding: '0 14px', fontSize: '0.82rem' }}
                    disabled={isUpdating}
                    onClick={() => handleDemoTransition('VERIFIED')}
                  >
                    Approve &amp; Open Portal
                  </button>
                  {status !== 'REJECTED' && (
                    <button
                      type="button"
                      className="btn-secondary btn-sm"
                      disabled={isUpdating}
                      onClick={() => handleDemoTransition('REJECTED')}
                    >
                      Simulate Rejection
                    </button>
                  )}
                </div>
              )}
            </>
          )}
        </div>
      </main>
    </div>
  )
}
