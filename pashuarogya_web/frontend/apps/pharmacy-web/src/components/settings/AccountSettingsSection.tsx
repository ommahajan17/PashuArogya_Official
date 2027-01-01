import type {
  PharmacyProfile,
  PharmacyRoute,
  VerificationStatus,
} from '../../types/pharmacy'
import {
  ArrowRightIcon,
  CheckCircleIcon,
  MailIcon,
  PhoneIcon,
  StoreIcon,
  TagIcon,
  UserIcon,
} from '../icons/PharmacyIcons'

interface AccountSettingsSectionProps {
  profile: PharmacyProfile | null
  username?: string
  verificationStatus: VerificationStatus
  onNavigate: (route: PharmacyRoute) => void
}

export function AccountSettingsSection({
  profile,
  username,
  verificationStatus,
  onNavigate,
}: AccountSettingsSectionProps) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '18px' }}>
      <section className="dash-card" aria-labelledby="account-settings-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon">
              <UserIcon size={18} />
            </span>
            <h2 id="account-settings-heading" className="dash-card-title">
              Account Overview
            </h2>
          </div>

          <button
            type="button"
            className="dash-card-link"
            onClick={() => onNavigate('pharmacy-profile')}
          >
            <span>Manage Profile</span>
            <ArrowRightIcon size={14} />
          </button>
        </div>

        <div className="med-detail-specs" style={{ marginTop: 0 }}>
          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <StoreIcon size={16} />
            </span>
            <div style={{ minWidth: 0 }}>
              <div className="med-detail-spec-label">Pharmacy</div>
              <div className="med-detail-spec-value">
                {profile?.pharmacyName || 'Not loaded'}
              </div>
            </div>
          </div>

          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <UserIcon size={16} />
            </span>
            <div style={{ minWidth: 0 }}>
              <div className="med-detail-spec-label">Portal Username</div>
              <div className="med-detail-spec-value">
                {username || 'Not assigned'}
              </div>
            </div>
          </div>

          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <MailIcon size={16} />
            </span>
            <div style={{ minWidth: 0 }}>
              <div className="med-detail-spec-label">Account Email</div>
              <div
                className="med-detail-spec-value"
                style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}
                title={profile?.email}
              >
                {profile?.email || 'Not loaded'}
              </div>
            </div>
          </div>

          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <PhoneIcon size={16} />
            </span>
            <div style={{ minWidth: 0 }}>
              <div className="med-detail-spec-label">Mobile Number</div>
              <div className="med-detail-spec-value">
                {profile?.phone || 'Not loaded'}
              </div>
            </div>
          </div>

          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <TagIcon size={16} />
            </span>
            <div>
              <div className="med-detail-spec-label">Account Role</div>
              <div className="med-detail-spec-value">
                {profile?.accountRole || 'Pharmacy Owner'}
              </div>
            </div>
          </div>

          <div className="med-detail-spec-card">
            <span className="med-detail-spec-icon" aria-hidden="true">
              <CheckCircleIcon size={16} />
            </span>
            <div>
              <div className="med-detail-spec-label">Verification Status</div>
              <div className="med-detail-spec-value">{verificationStatus}</div>
            </div>
          </div>
        </div>
      </section>
    </div>
  )
}
