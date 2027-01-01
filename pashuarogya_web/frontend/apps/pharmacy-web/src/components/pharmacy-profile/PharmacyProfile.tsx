import { useState, type FormEvent } from 'react'
import type { VerifiedDocumentRecord } from '../../types/auth'
import type {
  DataConnectionStatus,
  PharmacyProfile,
  VerificationStatus,
} from '../../types/pharmacy'
import {
  AlertTriangleIcon,
  CheckCircleIcon,
  CloseIcon,
  EditIcon,
  RefreshIcon,
} from '../icons/PharmacyIcons'
import {
  OwnerInfoSection,
  type OwnerInfoFormErrors,
} from './OwnerInfoSection'
import {
  PharmacyInfoSection,
  type PharmacyInfoFormErrors,
} from './PharmacyInfoSection'
import { ProfileOverviewCard } from './ProfileOverviewCard'
import { VerificationDocumentsSection } from './VerificationDocumentsSection'

export interface PharmacyProfileUpdateValues {
  pharmacyName: string
  pharmacyType: string
  emergencyAvailable: boolean
  ownerName: string
  accountRole: string
  phone: string
  email: string
}

interface PharmacyProfileViewProps {
  profile: PharmacyProfile | null
  verificationStatus: VerificationStatus
  connectionStatus: DataConnectionStatus
  documents?: readonly VerifiedDocumentRecord[]
  drugLicenseNumber?: string
  licenseExpiryDate?: string
  onReplaceDocument?: (
    doc: VerifiedDocumentRecord,
  ) => Promise<{ ok: boolean; message: string }>
  isEditing: boolean
  onCancelEdit: () => void
  onSaveProfile: (
    updates: PharmacyProfileUpdateValues,
  ) => Promise<{ ok: boolean; message: string }>
  onRefresh?: () => void
}

type ProfileFormErrors = PharmacyInfoFormErrors & OwnerInfoFormErrors

function toFormValues(profile: PharmacyProfile | null): PharmacyProfileUpdateValues {
  return {
    pharmacyName: profile?.pharmacyName ?? '',
    pharmacyType: profile?.pharmacyType ?? '',
    emergencyAvailable: profile?.emergencyAvailable ?? false,
    ownerName: profile?.ownerName ?? '',
    accountRole: profile?.accountRole ?? '',
    phone: profile?.phone ?? '',
    email: profile?.email ?? '',
  }
}

function isValidEmail(email: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())
}

function isValidPhone(phone: string): boolean {
  const trimmed = phone.trim()
  if (!/^[+\d\s()-]+$/.test(trimmed)) return false
  const digitsOnly = trimmed.replace(/\D/g, '')
  return digitsOnly.length >= 10 && digitsOnly.length <= 15
}

export function PharmacyProfileView({
  profile,
  verificationStatus,
  connectionStatus,
  documents,
  drugLicenseNumber,
  licenseExpiryDate,
  onReplaceDocument,
  isEditing,
  onCancelEdit,
  onSaveProfile,
  onRefresh,
}: PharmacyProfileViewProps) {
  const [draftValues, setDraftValues] = useState<PharmacyProfileUpdateValues | null>(null)
  const [errors, setErrors] = useState<ProfileFormErrors>({})
  const [isSaving, setIsSaving] = useState(false)
  const [feedback, setFeedback] = useState<{
    type: 'success' | 'error'
    message: string
  } | null>(null)

  const formValues = isEditing
    ? (draftValues ?? toFormValues(profile))
    : toFormValues(profile)

  function handleFieldsChange(patch: Partial<PharmacyProfileUpdateValues>) {
    setDraftValues((prev) => ({
      ...(prev ?? toFormValues(profile)),
      ...patch,
    }))
    setErrors((prev) => {
      const next = { ...prev }
      let changed = false
      for (const key of Object.keys(patch)) {
        if (key in next) {
          delete next[key as keyof ProfileFormErrors]
          changed = true
        }
      }
      return changed ? next : prev
    })
  }

  function handleCancel() {
    setDraftValues(null)
    setErrors({})
    onCancelEdit()
  }

  function validate(): ProfileFormErrors {
    const nextErrors: ProfileFormErrors = {}

    if (!formValues.pharmacyName.trim()) {
      nextErrors.pharmacyName = 'Pharmacy name is required.'
    }
    if (!formValues.pharmacyType.trim()) {
      nextErrors.pharmacyType = 'Pharmacy type is required.'
    }
    if (!formValues.ownerName.trim()) {
      nextErrors.ownerName = 'Owner full name is required.'
    }
    if (!formValues.accountRole.trim()) {
      nextErrors.accountRole = 'Designation is required.'
    }
    if (!formValues.phone.trim()) {
      nextErrors.phone = 'Contact number is required.'
    } else if (!isValidPhone(formValues.phone)) {
      nextErrors.phone =
        'Enter a valid phone number containing 10 to 15 digits (e.g. +91 98000 00000).'
    }
    if (!formValues.email.trim()) {
      nextErrors.email = 'Email address is required.'
    } else if (!isValidEmail(formValues.email)) {
      nextErrors.email = 'Enter a valid email address (e.g. store@example.com).'
    }

    return nextErrors
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    const validationErrors = validate()
    setErrors(validationErrors)
    if (Object.keys(validationErrors).length > 0) {
      setFeedback({
        type: 'error',
        message: 'Please fix the highlighted validation errors before saving.',
      })
      return
    }

    setIsSaving(true)
    setFeedback(null)
    try {
      const result = await onSaveProfile({
        pharmacyName: formValues.pharmacyName.trim(),
        pharmacyType: formValues.pharmacyType.trim(),
        emergencyAvailable: formValues.emergencyAvailable,
        ownerName: formValues.ownerName.trim(),
        accountRole: formValues.accountRole.trim(),
        phone: formValues.phone.trim(),
        email: formValues.email.trim(),
      })

      setFeedback({
        type: result.ok ? 'success' : 'error',
        message: result.message,
      })

      if (result.ok) {
        setDraftValues(null)
        setErrors({})
        onCancelEdit()
      }
    } catch {
      setFeedback({
        type: 'error',
        message: 'Unexpected error occurred while saving pharmacy profile.',
      })
    } finally {
      setIsSaving(false)
    }
  }

  if (connectionStatus === 'loading' && !profile) {
    return (
      <section className="dash-card" aria-label="Loading pharmacy profile">
        <div className="table-empty-state" role="status">
          <div className="table-empty-title">Loading pharmacy profile…</div>
          <div>Retrieving organization details and verification state.</div>
        </div>
      </section>
    )
  }

  if (!profile) {
    return (
      <section className="dash-card" aria-label="Pharmacy profile unavailable">
        <div className="table-empty-state" role="alert">
          <div className="table-empty-title">Pharmacy profile not loaded</div>
          <div>
            Organization details, owner contact, and verification state will display here once authenticated with the backend API.
          </div>
          {onRefresh && (
            <div style={{ marginTop: '14px' }}>
              <button type="button" className="btn-secondary" onClick={onRefresh}>
                <RefreshIcon size={14} />
                <span>Retry</span>
              </button>
            </div>
          )}
        </div>
      </section>
    )
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {feedback && (
        <div
          className={`toast-feedback ${
            feedback.type === 'error' ? 'toast-feedback--error' : ''
          }`}
          role={feedback.type === 'error' ? 'alert' : 'status'}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            {feedback.type === 'error' ? (
              <AlertTriangleIcon size={18} />
            ) : (
              <CheckCircleIcon size={18} />
            )}
            <span>{feedback.message}</span>
          </div>
          <button
            type="button"
            onClick={() => setFeedback(null)}
            aria-label="Dismiss notification"
            style={{ color: 'inherit', padding: '2px 6px', borderRadius: '4px' }}
          >
            <CloseIcon size={14} />
          </button>
        </div>
      )}

      {/* Overview Header Card */}
      <ProfileOverviewCard
        profile={profile}
        verificationStatus={verificationStatus}
      />

      {/* Profile Form Wrapper */}
      <form
        onSubmit={handleSubmit}
        autoComplete="off"
        noValidate
        style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}
      >
        {isEditing && (
          <div className="profile-edit-bar" role="region" aria-label="Edit mode controls">
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', fontSize: '0.86rem', color: 'var(--pa-forest-ink)', fontWeight: 600 }}>
              <EditIcon size={16} />
              <span>Editing pharmacy &amp; owner profile details</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
              <button
                type="button"
                className="btn-secondary"
                onClick={handleCancel}
                disabled={isSaving}
              >
                Cancel
              </button>
              <button
                type="submit"
                className="btn-primary"
                disabled={isSaving}
              >
                {isSaving ? 'Saving Changes…' : 'Save Changes'}
              </button>
            </div>
          </div>
        )}

        {/* Two visually separated sections: Pharmacy Info & Owner Info */}
        <div className="profile-sections-grid">
          <PharmacyInfoSection
            profile={profile}
            verificationStatus={verificationStatus}
            isEditing={isEditing}
            formValues={{
              pharmacyName: formValues.pharmacyName,
              pharmacyType: formValues.pharmacyType,
              emergencyAvailable: formValues.emergencyAvailable,
            }}
            errors={errors}
            onChange={handleFieldsChange}
          />

          <OwnerInfoSection
            profile={profile}
            isEditing={isEditing}
            formValues={{
              ownerName: formValues.ownerName,
              accountRole: formValues.accountRole,
              phone: formValues.phone,
              email: formValues.email,
            }}
            errors={errors}
            onChange={handleFieldsChange}
          />
        </div>
      </form>

      {/* Verification Documents Section */}
      <VerificationDocumentsSection
        verificationStatus={verificationStatus}
        documents={documents}
        drugLicenseNumber={drugLicenseNumber}
        licenseExpiryDate={licenseExpiryDate}
        onReplaceDocument={onReplaceDocument}
      />
    </div>
  )
}
