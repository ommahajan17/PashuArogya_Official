import type { PharmacyProfile } from '../../types/pharmacy'
import { MailIcon, PhoneIcon, TagIcon, UserIcon } from '../icons/PharmacyIcons'

export interface OwnerInfoFormValues {
  ownerName: string
  accountRole: string
  phone: string
  email: string
}

export type OwnerInfoFormErrors = Partial<Record<keyof OwnerInfoFormValues, string>>

interface OwnerInfoSectionProps {
  profile: PharmacyProfile
  isEditing: boolean
  formValues: OwnerInfoFormValues
  errors: OwnerInfoFormErrors
  onChange: (updates: Partial<OwnerInfoFormValues>) => void
}

export function OwnerInfoSection({
  profile,
  isEditing,
  formValues,
  errors,
  onChange,
}: OwnerInfoSectionProps) {
  return (
    <section className="dash-card" aria-labelledby="owner-info-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <UserIcon size={18} />
          </span>
          <h2 id="owner-info-heading" className="dash-card-title">
            Owner &amp; Contact
          </h2>
        </div>
      </div>

      {isEditing ? (
        <div className="form-grid">
          <div className="form-field is-full">
            <label htmlFor="profile-owner-name" className="form-label">
              Owner Full Name *
            </label>
            <div className="input-icon-wrap">
              <span className="input-leading-icon">
                <UserIcon size={15} />
              </span>
              <input
                id="profile-owner-name"
                type="text"
                autoComplete="off"
                className="form-input has-leading-icon"
                value={formValues.ownerName}
                onChange={(e) => onChange({ ownerName: e.target.value })}
                placeholder="Enter owner name"
              />
            </div>
            {errors.ownerName && (
              <span className="form-error">{errors.ownerName}</span>
            )}
          </div>

          <div className="form-field is-full">
            <label htmlFor="profile-account-role" className="form-label">
              Designation *
            </label>
            <div className="input-icon-wrap">
              <span className="input-leading-icon">
                <TagIcon size={15} />
              </span>
              <input
                id="profile-account-role"
                type="text"
                autoComplete="off"
                className="form-input has-leading-icon"
                value={formValues.accountRole}
                onChange={(e) => onChange({ accountRole: e.target.value })}
                placeholder="e.g. Pharmacy Owner"
              />
            </div>
            {errors.accountRole && (
              <span className="form-error">{errors.accountRole}</span>
            )}
          </div>

          <div className="form-field is-full">
            <label htmlFor="profile-phone" className="form-label">
              Contact Number *
            </label>
            <div className="input-icon-wrap">
              <span className="input-leading-icon">
                <PhoneIcon size={15} />
              </span>
              <input
                id="profile-phone"
                type="tel"
                autoComplete="off"
                className="form-input has-leading-icon"
                value={formValues.phone}
                onChange={(e) => onChange({ phone: e.target.value })}
                placeholder="+91 98000 00000"
              />
            </div>
            {errors.phone && <span className="form-error">{errors.phone}</span>}
          </div>

          <div className="form-field is-full">
            <label htmlFor="profile-email" className="form-label">
              Email Address *
            </label>
            <div className="input-icon-wrap">
              <span className="input-leading-icon">
                <MailIcon size={15} />
              </span>
              <input
                id="profile-email"
                type="email"
                autoComplete="off"
                className="form-input has-leading-icon"
                value={formValues.email}
                onChange={(e) => onChange({ email: e.target.value })}
                placeholder="pharmacy@example.com"
              />
            </div>
            {errors.email && <span className="form-error">{errors.email}</span>}
          </div>
        </div>
      ) : (
        <div className="med-detail-specs" style={{ marginTop: 0 }}>
          <div className="med-detail-spec-card" style={{ gridColumn: '1 / -1' }}>
            <span className="med-detail-spec-icon" aria-hidden="true">
              <UserIcon size={16} />
            </span>
            <div>
              <div className="med-detail-spec-label">Owner Name</div>
              <div className="med-detail-spec-value">{profile.ownerName}</div>
            </div>
          </div>

          <div className="med-detail-spec-card" style={{ gridColumn: '1 / -1' }}>
            <span className="med-detail-spec-icon" aria-hidden="true">
              <TagIcon size={16} />
            </span>
            <div>
              <div className="med-detail-spec-label">Designation</div>
              <div className="med-detail-spec-value">
                {profile.accountRole || 'Pharmacy Owner'}
              </div>
            </div>
          </div>

          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <PhoneIcon size={16} />
            </span>
            <div style={{ minWidth: 0 }}>
              <div className="med-detail-spec-label">Phone</div>
              <a
                href={`tel:${profile.phone.replace(/\s+/g, '')}`}
                className="med-detail-spec-value"
                style={{ display: 'block', color: 'var(--pa-primary-ink)' }}
              >
                {profile.phone}
              </a>
            </div>
          </div>

          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <MailIcon size={16} />
            </span>
            <div style={{ minWidth: 0 }}>
              <div className="med-detail-spec-label">Email</div>
              <a
                href={`mailto:${profile.email}`}
                className="med-detail-spec-value"
                style={{
                  display: 'block',
                  color: 'var(--pa-primary-ink)',
                  whiteSpace: 'nowrap',
                  overflow: 'hidden',
                  textOverflow: 'ellipsis',
                }}
                title={profile.email}
              >
                {profile.email}
              </a>
            </div>
          </div>
        </div>
      )}
    </section>
  )
}
