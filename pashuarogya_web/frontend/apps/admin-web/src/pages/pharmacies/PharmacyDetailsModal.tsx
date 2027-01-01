import {
  EntityProfileLayout,
  ProfileDetailField,
  ProfileSectionCard,
} from '../../components/EntityProfileLayout'
import { StatusBadge } from '../../components/StatusBadge'
import {
  getPharmacyMedia,
  SAMPLE_PHARMACY_ITEMS,
} from '../../data/moduleMediaData'
import {
  type AdminPharmacyRecord,
  getPharmacyAccountBadgeVariant,
  getPharmacyVerificationBadgeVariant,
} from './pharmaciesData'

export interface PharmacyDetailsModalProps {
  pharmacy: AdminPharmacyRecord | null
  onClose: () => void
  onUpdatePharmacy?: (
    id: string,
    updates: Partial<
      Pick<AdminPharmacyRecord, 'verificationStatus' | 'accountStatus'>
    >
  ) => void
}

export function PharmacyDetailsModal({
  pharmacy,
  onClose,
  onUpdatePharmacy,
}: PharmacyDetailsModalProps) {
  if (!pharmacy) {
    return null
  }

  const numericHint = Number.parseInt(pharmacy.id.replace(/\D/g, ''), 10) || 0
  const media = getPharmacyMedia(numericHint)

  return (
    <EntityProfileLayout
      sectionLabel="Pharmacies"
      backLabel="Back to Pharmacies"
      onBack={onClose}
      title={pharmacy.name}
      subtitle={`${pharmacy.id} · ${pharmacy.city}, ${pharmacy.state}`}
      photoSrc={media.src}
      photoAlt={media.alt}
      topActions={
        onUpdatePharmacy ? (
          <>
            {pharmacy.verificationStatus !== 'Verified' ? (
              <button
                type="button"
                className="btn btn-primary btn-sm"
                onClick={() =>
                  onUpdatePharmacy(pharmacy.id, {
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
                onUpdatePharmacy(pharmacy.id, {
                  accountStatus:
                    pharmacy.accountStatus === 'Active' ? 'Inactive' : 'Active',
                })
              }
            >
              {pharmacy.accountStatus === 'Active' ? 'Deactivate' : 'Activate'}
            </button>
          </>
        ) : undefined
      }
      badges={
        <>
          <StatusBadge
            label={pharmacy.verificationStatus}
            variant={getPharmacyVerificationBadgeVariant(
              pharmacy.verificationStatus
            )}
          />
          <StatusBadge
            label={pharmacy.accountStatus}
            variant={getPharmacyAccountBadgeVariant(pharmacy.accountStatus)}
          />
        </>
      }
    >
      <ProfileSectionCard title="Pharmacy Details">
        <dl className="profile-spec-grid">
          <ProfileDetailField label="Owner Name" value={pharmacy.ownerName} />
          <ProfileDetailField label="Drug License" value={pharmacy.licenseNumber} mono />
          <ProfileDetailField label="Portal Registration" value={pharmacy.registrationNumber} mono />
          <ProfileDetailField label="Joined" value={pharmacy.registrationDate} />
          <ProfileDetailField label="Phone" value={pharmacy.phone} mono />
          <ProfileDetailField label="Email" value={pharmacy.email} mono />
          <ProfileDetailField label="City & State" value={`${pharmacy.city}, ${pharmacy.state}`} />
          <ProfileDetailField label="PIN Code" value={pharmacy.pinCode} mono />
          <ProfileDetailField label="Store Address" value={pharmacy.address} full />
        </dl>
      </ProfileSectionCard>

      <ProfileSectionCard title="Medicine Stock Preview">
        <div className="profile-linked-list">
          {SAMPLE_PHARMACY_ITEMS.map((item) => (
            <div key={item.name} className="profile-linked-row">
              <div className="profile-linked-left">
                <div className="entity-thumb-box">
                  <img src={item.image} alt={item.name} className="entity-thumb-img" />
                </div>
                <div>
                  <div className="profile-linked-title">{item.name}</div>
                  <div className="profile-linked-sub">
                    {item.form} · {item.category}
                  </div>
                </div>
              </div>
              <StatusBadge
                label={item.status}
                variant={item.status === 'In Stock' ? 'success' : 'warning'}
              />
            </div>
          ))}
        </div>
      </ProfileSectionCard>
    </EntityProfileLayout>
  )
}
