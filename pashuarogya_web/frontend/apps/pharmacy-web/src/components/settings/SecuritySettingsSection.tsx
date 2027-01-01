import { useState, type FormEvent } from 'react'
import {
  AlertTriangleIcon,
  CheckCircleIcon,
  CheckIcon,
  EyeIcon,
  EyeOffIcon,
  LockIcon,
  LogoutIcon,
  ShieldCheckIcon,
  UserIcon,
} from '../icons/PharmacyIcons'

interface SecuritySettingsSectionProps {
  authMode?: 'backend' | 'demo_local'
  currentUsername?: string
  onUpdateDemoCredentials?: (params: {
    currentPassword: string
    nextUsername?: string
    nextPassword?: string
  }) => Promise<{ ok: boolean; message: string }>
  onRequestLogout: () => void
}

interface PasswordErrors {
  username?: string
  currentPassword?: string
  newPassword?: string
  confirmPassword?: string
}

export function SecuritySettingsSection({
  authMode = 'backend',
  currentUsername = '',
  onUpdateDemoCredentials,
  onRequestLogout,
}: SecuritySettingsSectionProps) {
  const [usernameOverride, setUsernameOverride] = useState<string | null>(null)
  const usernameInput = usernameOverride ?? currentUsername
  const [currentPassword, setCurrentPassword] = useState('')
  const [newPassword, setNewPassword] = useState('')
  const [confirmPassword, setConfirmPassword] = useState('')

  const [showCurrent, setShowCurrent] = useState(false)
  const [showNew, setShowNew] = useState(false)
  const [showConfirm, setShowConfirm] = useState(false)

  const [errors, setErrors] = useState<PasswordErrors>({})
  const [statusFeedback, setStatusFeedback] = useState<{
    type: 'success' | 'error'
    message: string
  } | null>(null)
  const [isSaving, setIsSaving] = useState(false)

  // Firebase Auth JS SDK is used for production backend sessions; demo_local manages browser-local demo credentials.
  const isFirebaseAuthReady = false
  const isDemoLocal = authMode === 'demo_local' && Boolean(onUpdateDemoCredentials)
  const canSubmit = isDemoLocal || isFirebaseAuthReady

  const ruleMinLength = newPassword.length >= 8
  const ruleUpper = /[A-Z]/.test(newPassword)
  const ruleLower = /[a-z]/.test(newPassword)
  const ruleNumber = /\d/.test(newPassword)
  const rulesMetCount = [ruleMinLength, ruleUpper, ruleLower, ruleNumber].filter(Boolean).length
  const strengthPct = (rulesMetCount / 4) * 100
  const strengthColor =
    rulesMetCount <= 1 ? '#dc2626' : rulesMetCount <= 3 ? '#d97706' : '#15803d'

  function validatePasswords(): PasswordErrors {
    const next: PasswordErrors = {}
    const trimmedUser = usernameInput.trim()
    const usernameChanged = isDemoLocal && trimmedUser !== currentUsername

    if (isDemoLocal && trimmedUser) {
      if (!/^[a-zA-Z0-9._-]{3,30}$/.test(trimmedUser)) {
        next.username =
          'Username must be 3–30 characters using letters, numbers, dots, underscores, or hyphens.'
      }
    } else if (isDemoLocal && !trimmedUser) {
      next.username = 'Username cannot be empty.'
    }

    if (!currentPassword) {
      next.currentPassword = 'Current password is required for re-authentication.'
    }

    const wantsPasswordChange = Boolean(newPassword || confirmPassword || !usernameChanged)
    if (wantsPasswordChange) {
      if (!newPassword) {
        next.newPassword = 'New password is required.'
      } else if (!ruleMinLength || !ruleUpper || !ruleLower || !ruleNumber) {
        next.newPassword =
          'Password must be at least 8 characters and include uppercase, lowercase, and a number.'
      } else if (newPassword === currentPassword) {
        next.newPassword = 'New password must be different from the current password.'
      }
      if (!confirmPassword) {
        next.confirmPassword = 'Please confirm your new password.'
      } else if (confirmPassword !== newPassword) {
        next.confirmPassword = 'Passwords do not match.'
      }
    }
    return next
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    const validationErrors = validatePasswords()
    setErrors(validationErrors)
    if (Object.keys(validationErrors).length > 0) return

    if (isDemoLocal && onUpdateDemoCredentials) {
      setIsSaving(true)
      setStatusFeedback(null)
      try {
        const result = await onUpdateDemoCredentials({
          currentPassword,
          nextUsername: usernameInput.trim() || undefined,
          nextPassword: newPassword || undefined,
        })
        setStatusFeedback({
          type: result.ok ? 'success' : 'error',
          message: result.message,
        })
        if (result.ok) {
          setUsernameOverride(null)
          setCurrentPassword('')
          setNewPassword('')
          setConfirmPassword('')
        }
      } finally {
        setIsSaving(false)
      }
      return
    }

    if (!isFirebaseAuthReady) {
      setStatusFeedback({
        type: 'error',
        message:
          'Password updates require an active Firebase Authentication session. No password was stored or changed locally.',
      })
      setCurrentPassword('')
      setNewPassword('')
      setConfirmPassword('')
    }
  }

  function handleReset() {
    setUsernameOverride(null)
    setCurrentPassword('')
    setNewPassword('')
    setConfirmPassword('')
    setErrors({})
    setStatusFeedback(null)
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      <section className="dash-card" aria-labelledby="security-password-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon">
              <LockIcon size={18} />
            </span>
            <h2 id="security-password-heading" className="dash-card-title">
              Security &amp; Password
            </h2>
          </div>

          <span className={`status-chip ${isDemoLocal ? 'status-chip--instock' : 'status-chip--unknown'}`}>
            <ShieldCheckIcon size={13} />
            <span>{isDemoLocal ? 'Local Demo Credentials' : 'Firebase Auth Required'}</span>
          </span>
        </div>

        {statusFeedback && (
          <div
            className={`toast-feedback ${
              statusFeedback.type === 'success'
                ? 'toast-feedback--success'
                : 'toast-feedback--error'
            }`}
            style={{ marginBottom: '16px' }}
            role={statusFeedback.type === 'success' ? 'status' : 'alert'}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              {statusFeedback.type === 'success' ? (
                <CheckCircleIcon size={17} />
              ) : (
                <AlertTriangleIcon size={17} />
              )}
              <span>{statusFeedback.message}</span>
            </div>
          </div>
        )}

        <form onSubmit={handleSubmit} noValidate>
          <div className="form-grid">
            {isDemoLocal && (
              <div className="form-field">
                <label htmlFor="sec-username" className="form-label">
                  Pharmacy Username *
                </label>
                <div className="settings-password-wrap">
                  <span className="input-leading-icon">
                    <UserIcon size={15} />
                  </span>
                  <input
                    id="sec-username"
                    type="text"
                    className="form-input has-leading-icon"
                    value={usernameInput}
                    onChange={(e) => {
                      setUsernameOverride(e.target.value)
                      setErrors((prev) => ({ ...prev, username: undefined }))
                    }}
                    autoComplete="username"
                    placeholder="e.g. ruralvet"
                    style={{ width: '100%' }}
                  />
                </div>
                {errors.username && <span className="form-error">{errors.username}</span>}
              </div>
            )}

            <div className={`form-field ${isDemoLocal ? '' : 'is-full'}`}>
              <label htmlFor="sec-current-password" className="form-label">
                Current Password *
              </label>
              <div className="settings-password-wrap">
                <span className="input-leading-icon">
                  <LockIcon size={15} />
                </span>
                <input
                  id="sec-current-password"
                  type={showCurrent ? 'text' : 'password'}
                  className="form-input has-leading-icon"
                  value={currentPassword}
                  onChange={(e) => {
                    setCurrentPassword(e.target.value)
                    setErrors((prev) => ({ ...prev, currentPassword: undefined }))
                  }}
                  autoComplete="current-password"
                  placeholder="Enter current password"
                  style={{ width: '100%', paddingRight: '40px' }}
                />
                <button
                  type="button"
                  className="settings-password-toggle"
                  onClick={() => setShowCurrent((p) => !p)}
                  aria-label={showCurrent ? 'Hide current password' : 'Show current password'}
                >
                  {showCurrent ? <EyeOffIcon size={16} /> : <EyeIcon size={16} />}
                </button>
              </div>
              {errors.currentPassword && (
                <span className="form-error">{errors.currentPassword}</span>
              )}
            </div>

            <div className="form-field">
              <label htmlFor="sec-new-password" className="form-label">
                {isDemoLocal ? 'New Password (optional if updating username)' : 'New Password *'}
              </label>
              <div className="settings-password-wrap">
                <span className="input-leading-icon">
                  <LockIcon size={15} />
                </span>
                <input
                  id="sec-new-password"
                  type={showNew ? 'text' : 'password'}
                  className="form-input has-leading-icon"
                  value={newPassword}
                  onChange={(e) => {
                    setNewPassword(e.target.value)
                    setErrors((prev) => ({ ...prev, newPassword: undefined }))
                  }}
                  autoComplete="new-password"
                  placeholder="Minimum 8 characters"
                  style={{ width: '100%', paddingRight: '40px' }}
                />
                <button
                  type="button"
                  className="settings-password-toggle"
                  onClick={() => setShowNew((p) => !p)}
                  aria-label={showNew ? 'Hide new password' : 'Show new password'}
                >
                  {showNew ? <EyeOffIcon size={16} /> : <EyeIcon size={16} />}
                </button>
              </div>
              {errors.newPassword && (
                <span className="form-error">{errors.newPassword}</span>
              )}
            </div>

            <div className="form-field">
              <label htmlFor="sec-confirm-password" className="form-label">
                {isDemoLocal ? 'Confirm New Password' : 'Confirm New Password *'}
              </label>
              <div className="settings-password-wrap">
                <span className="input-leading-icon">
                  <LockIcon size={15} />
                </span>
                <input
                  id="sec-confirm-password"
                  type={showConfirm ? 'text' : 'password'}
                  className="form-input has-leading-icon"
                  value={confirmPassword}
                  onChange={(e) => {
                    setConfirmPassword(e.target.value)
                    setErrors((prev) => ({ ...prev, confirmPassword: undefined }))
                  }}
                  autoComplete="new-password"
                  placeholder="Re-enter new password"
                  style={{ width: '100%', paddingRight: '40px' }}
                />
                <button
                  type="button"
                  className="settings-password-toggle"
                  onClick={() => setShowConfirm((p) => !p)}
                  aria-label={showConfirm ? 'Hide confirm password' : 'Show confirm password'}
                >
                  {showConfirm ? <EyeOffIcon size={16} /> : <EyeIcon size={16} />}
                </button>
              </div>
              {errors.confirmPassword && (
                <span className="form-error">{errors.confirmPassword}</span>
              )}
            </div>

            {/* Live Password Strength & Requirements */}
            <div className="form-field is-full">
              <div className="password-strength-track" aria-hidden="true">
                <div
                  className="password-strength-fill"
                  style={{ width: `${strengthPct}%`, backgroundColor: strengthColor }}
                />
              </div>
              <div className="password-rules-grid">
                <span className={`password-rule-item ${ruleMinLength ? 'is-met' : ''}`}>
                  <CheckIcon size={12} /> 8+ characters
                </span>
                <span className={`password-rule-item ${ruleUpper ? 'is-met' : ''}`}>
                  <CheckIcon size={12} /> Uppercase letter (A–Z)
                </span>
                <span className={`password-rule-item ${ruleLower ? 'is-met' : ''}`}>
                  <CheckIcon size={12} /> Lowercase letter (a–z)
                </span>
                <span className={`password-rule-item ${ruleNumber ? 'is-met' : ''}`}>
                  <CheckIcon size={12} /> Number (0–9)
                </span>
              </div>
            </div>
          </div>

          <div
            style={{
              marginTop: '18px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'flex-end',
              gap: '10px',
            }}
          >
            <button type="button" className="btn-secondary" onClick={handleReset}>
              Clear
            </button>
            <button
              type="submit"
              className="btn-primary"
              disabled={!canSubmit || isSaving}
              title={
                isDemoLocal
                  ? 'Save demo username and password in local browser storage'
                  : isFirebaseAuthReady
                    ? 'Update Firebase password'
                    : 'Requires active Firebase Authentication SDK session'
              }
            >
              {isSaving
                ? 'Saving...'
                : isDemoLocal
                  ? 'Save Credentials'
                  : 'Update Password'}
            </button>
          </div>
        </form>
      </section>

      {/* Session Sign Out Card */}
      <section className="dash-card" aria-labelledby="security-session-heading">
        <div className="dash-card-header" style={{ marginBottom: 0 }}>
          <div className="dash-card-title-group">
            <span className="dash-card-icon">
              <ShieldCheckIcon size={18} />
            </span>
            <div>
              <h2 id="security-session-heading" className="dash-card-title">
                Active Pharmacy Session
              </h2>
              <p className="inquiry-disclaimer">
                Sign out to clear local pharmacy profile and session data.
              </p>
            </div>
          </div>
          <button
            type="button"
            className="btn-secondary"
            onClick={onRequestLogout}
          >
            <LogoutIcon size={15} />
            <span>Sign Out</span>
          </button>
        </div>
      </section>
    </div>
  )
}
