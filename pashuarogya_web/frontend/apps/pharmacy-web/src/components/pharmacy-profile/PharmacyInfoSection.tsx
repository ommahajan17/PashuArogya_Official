import type { PharmacyProfile, VerificationStatus } from '../../types/pharmacy'
import {
  CheckCircleIcon,
  ShieldCheckIcon,
  StoreIcon,
  TagIcon,
} from '../icons/PharmacyIcons'
import { ThemedSelect } from '../ThemedSelect'

export interface PharmacyInfoFormValues {
  pharmacyName: string
  pharmacyType: string
  emergencyAvailable: boolean
}

export type PharmacyInfoFormErrors = Partial<Record<'pharmacyName' | 'pharmacyType', string>>

interface PharmacyInfoSectionProps {
  profile: PharmacyProfile
  verificationStatus: VerificationStatus
  isEditing: boolean
  formValues: PharmacyInfoFormValues
  errors: PharmacyInfoFormErrors
  onChange: (updates: Partial<PharmacyInfoFormValues>) => void
}

const PHARMACY_TYPE_OPTIONS = [
  'Rural Veterinary Medical Store',
  'Veterinary Medical Store',
  'Livestock & Dairy Pharmacy',
  'Veterinary Clinic Dispensary',
  'Cooperative Veterinary Store',
]

export function PharmacyInfoSection({
  profile,
  verificationStatus,
  isEditing,
  formValues,
  errors,
  onChange,
}: PharmacyInfoSectionProps) {
  const typeChoices = PHARMACY_TYPE_OPTIONS.includes(formValues.pharmacyType)
    ? PHARMACY_TYPE_OPTIONS
    : formValues.pharmacyType
      ? [formValues.pharmacyType, ...PHARMACY_TYPE_OPTIONS]
      : PHARMACY_TYPE_OPTIONS

  return (
    <section className="dash-card" aria-labelledby="pharmacy-info-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <StoreIcon size={18} />
          </span>
          <h2 id="pharmacy-info-heading" className="dash-card-title">
            Pharmacy Information
          </h2>
        </div>
      </div>

      {isEditing ? (
        <div className="form-grid">
          <div className="form-field is-full">
            <label htmlFor="profile-pharmacy-name" className="form-label">
              Pharmacy Name *
            </label>
            <div className="input-icon-wrap">
              <span className="input-leading-icon">
                <StoreIcon size={15} />
              </span>
              <input
                id="profile-pharmacy-name"
                type="text"
                autoComplete="off"
                className="form-input has-leading-icon"
                value={formValues.pharmacyName}
                onChange={(e) => onChange({ pharmacyName: e.target.value })}
                placeholder="Enter registered pharmacy name"
              />
            </div>
            {errors.pharmacyName && (
              <span className="form-error">{errors.pharmacyName}</span>
            )}
          </div>

          <div className="form-field is-full">
            <label htmlFor="profile-pharmacy-type" className="form-label">
              Pharmacy Type *
            </label>
            <ThemedSelect
              id="profile-pharmacy-type"
              ariaLabel="Pharmacy Type"
              placeholder="Select pharmacy type"
              leadingIcon={<TagIcon size={14} />}
              value={formValues.pharmacyType}
              options={typeChoices.map((opt) => ({
                value: opt,
                label: opt,
                icon: <StoreIcon size={14} />,
              }))}
              onChange={(val) => onChange({ pharmacyType: val })}
            />
            {errors.pharmacyType && (
              <span className="form-error">{errors.pharmacyType}</span>
            )}
          </div>

          <div className="form-field is-full">
            <span className="form-label">Emergency Support</span>
            <button
              type="button"
              role="switch"
              aria-checked={formValues.emergencyAvailable}
              onClick={() => onChange({ emergencyAvailable: !formValues.emergencyAvailable })}
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                gap: '12px',
                padding: '10px 14px',
                borderRadius: '10px',
                border: `1px solid ${formValues.emergencyAvailable ? 'var(--pa-secondary)' : 'var(--pa-border)'}`,
                backgroundColor: formValues.emergencyAvailable ? 'var(--pa-surface-tint)' : 'var(--pa-surface-soft)',
                cursor: 'pointer',
                fontSize: '0.86rem',
                color: 'var(--pa-text-main)',
                fontWeight: 600,
                textAlign: 'left',
              }}
            >
              <span>Available for urgent inquiries</span>
              <span
                aria-hidden="true"
                style={{
                  width: '38px',
                  height: '22px',
                  borderRadius: '999px',
                  backgroundColor: formValues.emergencyAvailable ? '#2d6a4f' : '#cbd5e1',
                  position: 'relative',
                  flexShrink: 0,
                  transition: 'background-color 0.16s ease',
                }}
              >
                <span
                  style={{
                    position: 'absolute',
                    top: '2px',
                    left: formValues.emergencyAvailable ? '18px' : '2px',
                    width: '18px',
                    height: '18px',
                    borderRadius: '50%',
                    backgroundColor: '#ffffff',
                    transition: 'left 0.16s ease',
                  }}
                />
              </span>
            </button>
          </div>
        </div>
      ) : (
        <div className="med-detail-specs" style={{ marginTop: 0 }}>
          <div className="med-detail-spec-card" style={{ gridColumn: '1 / -1' }}>
            <span className="med-detail-spec-icon" aria-hidden="true">
              <StoreIcon size={16} />
            </span>
            <div>
              <div className="med-detail-spec-label">Pharmacy Name</div>
              <div className="med-detail-spec-value">{profile.pharmacyName}</div>
            </div>
          </div>

          <div className="med-detail-spec-card" style={{ gridColumn: '1 / -1' }}>
            <span className="med-detail-spec-icon" aria-hidden="true">
              <TagIcon size={16} />
            </span>
            <div>
              <div className="med-detail-spec-label">Pharmacy Type</div>
              <div className="med-detail-spec-value">
                {profile.pharmacyType || 'Not specified'}
              </div>
            </div>
          </div>

          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <ShieldCheckIcon size={16} />
            </span>
            <div>
              <div className="med-detail-spec-label">Emergency Support</div>
              <div className="med-detail-spec-value">
                {profile.emergencyAvailable ? 'Available' : 'Standard Hours'}
              </div>
            </div>
          </div>

          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <CheckCircleIcon size={16} />
            </span>
            <div>
              <div className="med-detail-spec-label">Verification</div>
              <div className="med-detail-spec-value">{verificationStatus}</div>
            </div>
          </div>
        </div>
      )}
    </section>
  )
}
