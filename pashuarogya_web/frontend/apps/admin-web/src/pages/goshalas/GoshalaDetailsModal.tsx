import {
  EntityProfileLayout,
  ProfileDetailField,
  ProfileSectionCard,
} from '../../components/EntityProfileLayout'
import { StatusBadge } from '../../components/StatusBadge'
import { getGoshalaMedia } from '../../data/moduleMediaData'
import {
  type AdminGoshalaRecord,
  getGoshalaAccountBadgeVariant,
  getGoshalaVerificationBadgeVariant,
} from './goshalasData'

export interface GoshalaDetailsModalProps {
  goshala: AdminGoshalaRecord | null
  onClose: () => void
  onUpdateGoshala?: (
    id: string,
    updates: Partial<
      Pick<AdminGoshalaRecord, 'verificationStatus' | 'accountStatus'>
    >
  ) => void
}

export function GoshalaDetailsModal({
  goshala,
  onClose,
  onUpdateGoshala,
}: GoshalaDetailsModalProps) {
  if (!goshala) {
    return null
  }

  const hint = Number.parseInt(goshala.id.replace(/\D/g, ''), 10) || 0
  const media = getGoshalaMedia(hint)
  const occupancyPct = Math.min(
    100,
    Math.round((goshala.totalAnimals / Math.max(goshala.capacity, 1)) * 100)
  )

  return (
    <EntityProfileLayout
      sectionLabel="Goshalas"
      backLabel="Back to Goshalas"
      onBack={onClose}
      title={goshala.name}
      subtitle={`${goshala.id} · ${goshala.city}, ${goshala.state}`}
      photoSrc={media.src}
      photoAlt={media.alt}
      topActions={
        onUpdateGoshala ? (
          <>
            {goshala.verificationStatus !== 'Verified' ? (
              <button
                type="button"
                className="btn btn-primary btn-sm"
                onClick={() =>
                  onUpdateGoshala(goshala.id, {
                    verificationStatus: 'Verified',
                    accountStatus: 'Active',
                  })
                }
              >
                Approve
              </button>
            ) : null}
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              onClick={() =>
                onUpdateGoshala(goshala.id, {
                  accountStatus:
                    goshala.accountStatus === 'Active' ? 'Inactive' : 'Active',
                })
              }
            >
              {goshala.accountStatus === 'Active' ? 'Deactivate' : 'Activate'}
            </button>
          </>
        ) : undefined
      }
      badges={
        <>
          <StatusBadge
            label={goshala.verificationStatus}
            variant={getGoshalaVerificationBadgeVariant(
              goshala.verificationStatus
            )}
          />
          <StatusBadge
            label={goshala.accountStatus}
            variant={getGoshalaAccountBadgeVariant(goshala.accountStatus)}
          />
        </>
      }
    >
      <ProfileSectionCard title="Goshala Details">
        <dl className="profile-spec-grid">
          <ProfileDetailField label="Caretaker / Trustee" value={goshala.contactPerson} />
          <ProfileDetailField
            label="Trust Registration"
            value={goshala.registrationNumber}
            mono
          />
          <ProfileDetailField label="Phone" value={goshala.phone} mono />
          <ProfileDetailField label="Email" value={goshala.email} mono />
          <ProfileDetailField label="Joined" value={goshala.registrationDate} />
          <ProfileDetailField
            label="Current Cattle"
            value={`${goshala.totalAnimals.toLocaleString()} / ${goshala.capacity.toLocaleString()}`}
          />
          <ProfileDetailField label="Address" value={goshala.address} full />
        </dl>
      </ProfileSectionCard>

      <ProfileSectionCard
        title="Shelter Capacity"
        badge={
          <StatusBadge
            label={`${occupancyPct}% Filled`}
            variant={occupancyPct >= 90 ? 'warning' : 'success'}
          />
        }
      >
        <div className="admin-hbar-row">
          <div className="admin-hbar-head">
            <span className="admin-hbar-label">Occupancy</span>
            <span className="admin-hbar-value">
              <strong>{goshala.totalAnimals.toLocaleString()}</strong>{' '}
              <span className="admin-hbar-sub">
                / {goshala.capacity.toLocaleString()} animals
              </span>
            </span>
          </div>
          <div className="admin-hbar-track" aria-hidden="true">
            <div
              className="admin-hbar-fill"
              style={{
                width: `${occupancyPct}%`,
                backgroundColor: occupancyPct >= 90 ? '#d97706' : '#1f8a4c',
              }}
            />
          </div>
        </div>
      </ProfileSectionCard>
    </EntityProfileLayout>
  )
}
