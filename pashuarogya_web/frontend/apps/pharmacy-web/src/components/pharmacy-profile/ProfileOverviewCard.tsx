import type {
  PharmacyProfile,
  VerificationStatus,
} from '../../types/pharmacy'
import {
  AlertTriangleIcon,
  CheckCircleIcon,
  StoreIcon,
} from '../icons/PharmacyIcons'

interface ProfileOverviewCardProps {
  profile: PharmacyProfile
  verificationStatus: VerificationStatus
}

function getVerificationMeta(
  status: VerificationStatus,
): { label: string; pillClass: string; isPositive: boolean } {
  switch (status) {
    case 'VERIFIED':
      return {
        label: 'Verified Pharmacy',
        pillClass: 'verification-pill is-verified',
        isPositive: true,
      }
    case 'PENDING':
      return {
        label: 'Pending Verification',
        pillClass: 'verification-pill is-pending',
        isPositive: false,
      }
    case 'UNDER_REVIEW':
      return {
        label: 'Under Review',
        pillClass: 'verification-pill is-pending',
        isPositive: false,
      }
    case 'REJECTED':
      return {
        label: 'Rejected',
        pillClass: 'verification-pill is-rejected',
        isPositive: false,
      }
    case 'SUSPENDED':
      return {
        label: 'Suspended',
        pillClass: 'verification-pill is-rejected',
        isPositive: false,
      }
    case 'UNAVAILABLE':
    default:
      return {
        label: 'Unavailable',
        pillClass: 'verification-pill is-unavailable',
        isPositive: false,
      }
  }
}

export function ProfileOverviewCard({
  profile,
  verificationStatus,
}: ProfileOverviewCardProps) {
  const showVerification = verificationStatus !== 'UNAVAILABLE'
  const verificationMeta = getVerificationMeta(verificationStatus)

  return (
    <section className="profile-overview-card" aria-labelledby="profile-overview-name">
      <div className="profile-overview-banner" style={{ borderBottom: 'none' }}>
        <div className="profile-overview-identity">
          <div className="profile-avatar-badge" aria-hidden="true">
            <StoreIcon size={28} />
          </div>
          <div>
            <h2 id="profile-overview-name" className="profile-overview-name">
              {profile.pharmacyName}
            </h2>
            <div className="profile-overview-sub">
              <span>{profile.pharmacyType || 'Veterinary Pharmacy'}</span>
              {profile.villageOrTown || profile.district ? (
                <>
                  <span aria-hidden="true">•</span>
                  <span>
                    {[profile.villageOrTown, profile.district].filter(Boolean).join(', ')}
                  </span>
                </>
              ) : null}
            </div>
          </div>
        </div>

        <div className="profile-overview-badges">
          {showVerification && (
            <span className={verificationMeta.pillClass}>
              {verificationMeta.isPositive ? (
                <CheckCircleIcon size={15} />
              ) : (
                <AlertTriangleIcon size={15} />
              )}
              <span>{verificationMeta.label}</span>
            </span>
          )}
          <span
            className={`status-chip ${
              profile.emergencyAvailable
                ? 'status-chip--instock'
                : 'status-chip--unknown'
            }`}
          >
            <span>
              {profile.emergencyAvailable
                ? 'Emergency Support'
                : 'Standard Hours'}
            </span>
          </span>
        </div>
      </div>
    </section>
  )
}
