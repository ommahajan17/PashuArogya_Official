import { useNavigate } from 'react-router-dom'
import {
  EntityProfileLayout,
  ProfileDetailField,
  ProfileSectionCard,
} from '../../components/EntityProfileLayout'
import { StatusBadge } from '../../components/StatusBadge'
import { getVeterinarianMedia } from '../../data/moduleMediaData'
import {
  getHealthCaseStatusBadgeVariant,
  SAMPLE_HEALTH_CASES_DATA,
} from '../health-cases/healthCasesData'
import {
  type AdminVeterinarianRecord,
  getVetAccountBadgeVariant,
  getVetVerificationBadgeVariant,
} from './veterinariansData'

export interface VeterinarianDetailsModalProps {
  veterinarian: AdminVeterinarianRecord | null
  onClose: () => void
  onUpdateVeterinarian?: (
    id: string,
    updates: Partial<
      Pick<AdminVeterinarianRecord, 'verificationStatus' | 'accountStatus'>
    >
  ) => void
}

export function VeterinarianDetailsModal({
  veterinarian,
  onClose,
  onUpdateVeterinarian,
}: VeterinarianDetailsModalProps) {
  const navigate = useNavigate()

  if (!veterinarian) {
    return null
  }

  const numericHint = Number.parseInt(veterinarian.id.replace(/\D/g, ''), 10) || 0
  const media = getVeterinarianMedia(numericHint)
  const lastName =
    veterinarian.name.replace(/^Dr\.\s+/i, '').split(' ').slice(-1)[0]?.toLowerCase() ?? ''
  const matchedCases = SAMPLE_HEALTH_CASES_DATA.filter((item) =>
    lastName ? item.assignedVeterinarian.toLowerCase().includes(lastName) : false
  )

  return (
    <EntityProfileLayout
      sectionLabel="Veterinary Doctors"
      backLabel="Back to Doctors"
      onBack={onClose}
      title={veterinarian.name}
      subtitle={`${veterinarian.id} · ${veterinarian.specialization}`}
      photoSrc={media.src}
      photoAlt={media.alt}
      topActions={
        onUpdateVeterinarian ? (
          <>
            {veterinarian.verificationStatus !== 'Verified' ? (
              <button
                type="button"
                className="btn btn-primary btn-sm"
                onClick={() =>
                  onUpdateVeterinarian(veterinarian.id, {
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
                onUpdateVeterinarian(veterinarian.id, {
                  accountStatus:
                    veterinarian.accountStatus === 'Active'
                      ? 'Inactive'
                      : 'Active',
                })
              }
            >
              {veterinarian.accountStatus === 'Active'
                ? 'Deactivate'
                : 'Activate'}
            </button>
          </>
        ) : undefined
      }
      badges={
        <>
          <StatusBadge
            label={veterinarian.verificationStatus}
            variant={getVetVerificationBadgeVariant(veterinarian.verificationStatus)}
          />
          <StatusBadge
            label={veterinarian.accountStatus}
            variant={getVetAccountBadgeVariant(veterinarian.accountStatus)}
          />
        </>
      }
    >
      <ProfileSectionCard title="Doctor Details">
        <dl className="profile-spec-grid">
          <ProfileDetailField label="Clinic / Practice" value={veterinarian.clinicName} />
          <ProfileDetailField label="Location" value={veterinarian.location} />
          <ProfileDetailField label="Qualification" value={veterinarian.qualification} />
          <ProfileDetailField label="Experience" value={veterinarian.experience} />
          <ProfileDetailField
            label="Council Registration"
            value={veterinarian.registrationNumber}
            mono
          />
          <ProfileDetailField label="Joined" value={veterinarian.registrationDate} />
          <ProfileDetailField label="Email" value={veterinarian.email} mono />
          <ProfileDetailField label="Phone" value={veterinarian.phone} mono />
        </dl>
      </ProfileSectionCard>

      {matchedCases.length > 0 ? (
        <ProfileSectionCard
          title="Assigned Cases"
          badge={<StatusBadge label={`${matchedCases.length}`} variant="info" />}
        >
          <div className="profile-linked-list">
            {matchedCases.map((item) => (
              <button
                key={item.id}
                type="button"
                className="profile-linked-row profile-linked-row--clickable"
                onClick={() => navigate('/health-cases')}
              >
                <div>
                  <div className="profile-linked-title">
                    {item.id} · {item.animalName} ({item.species})
                  </div>
                  <div className="profile-linked-sub">
                    {item.ownerName} · {item.healthConcern}
                  </div>
                </div>
                <StatusBadge
                  label={item.status}
                  variant={getHealthCaseStatusBadgeVariant(item.status)}
                />
              </button>
            ))}
          </div>
        </ProfileSectionCard>
      ) : null}
    </EntityProfileLayout>
  )
}
