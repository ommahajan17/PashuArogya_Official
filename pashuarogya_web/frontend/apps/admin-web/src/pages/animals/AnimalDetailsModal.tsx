import { useNavigate } from 'react-router-dom'
import {
  EntityProfileLayout,
  ProfileDetailField,
  ProfileSectionCard,
} from '../../components/EntityProfileLayout'
import { StatusBadge } from '../../components/StatusBadge'
import { getAnimalSpeciesMedia } from '../../data/moduleMediaData'
import {
  getHealthCaseStatusBadgeVariant,
  SAMPLE_HEALTH_CASES_DATA,
} from '../health-cases/healthCasesData'
import {
  type AdminAnimalRecord,
  type AnimalHealthStatus,
  getAnimalHealthBadgeVariant,
} from './animalsData'

export interface AnimalDetailsModalProps {
  animal: AdminAnimalRecord | null
  onClose: () => void
  onUpdateHealthStatus?: (id: string, nextStatus: AnimalHealthStatus) => void
}

export function AnimalDetailsModal({
  animal,
  onClose,
  onUpdateHealthStatus,
}: AnimalDetailsModalProps) {
  const navigate = useNavigate()

  if (!animal) {
    return null
  }

  const media = getAnimalSpeciesMedia(animal.species)
  const linkedCases = SAMPLE_HEALTH_CASES_DATA.filter(
    (c) => c.animalId === animal.id
  )

  return (
    <EntityProfileLayout
      sectionLabel="Animals"
      backLabel="Back to Animals"
      onBack={onClose}
      title={`${animal.name} (${animal.species})`}
      subtitle={`${animal.id} · ${animal.breed}`}
      photoSrc={media.src}
      photoAlt={media.alt}
      topActions={
        onUpdateHealthStatus ? (
          <>
            {animal.healthStatus !== 'Healthy' ? (
              <button
                type="button"
                className="btn btn-primary btn-sm"
                onClick={() => onUpdateHealthStatus(animal.id, 'Healthy')}
              >
                Mark Healthy
              </button>
            ) : null}
            {animal.healthStatus !== 'Under Treatment' ? (
              <button
                type="button"
                className="btn btn-secondary btn-sm"
                onClick={() =>
                  onUpdateHealthStatus(animal.id, 'Under Treatment')
                }
              >
                Under Treatment
              </button>
            ) : null}
          </>
        ) : undefined
      }
      badges={
        <>
          <StatusBadge label={animal.species} variant="info" />
          <StatusBadge
            label={animal.healthStatus}
            variant={getAnimalHealthBadgeVariant(animal.healthStatus)}
          />
        </>
      }
    >
      <ProfileSectionCard title="Animal & Owner Details">
        <dl className="profile-spec-grid">
          <ProfileDetailField label="Species" value={animal.species} />
          <ProfileDetailField label="Breed" value={animal.breed} />
          <ProfileDetailField label="Age" value={animal.age} />
          <ProfileDetailField label="Gender" value={animal.gender} />
          <ProfileDetailField label="Owner" value={animal.ownerName} />
          <ProfileDetailField label="Owner Contact" value={animal.ownerContact} mono />
          <ProfileDetailField label="Registered" value={animal.registrationDate} />
          <ProfileDetailField label="Location" value={animal.location} />
        </dl>
      </ProfileSectionCard>

      {linkedCases.length > 0 ? (
        <ProfileSectionCard
          title="Health History"
          badge={<StatusBadge label={`${linkedCases.length}`} variant="info" />}
        >
          <div className="profile-linked-list">
            {linkedCases.map((item) => (
              <button
                key={item.id}
                type="button"
                className="profile-linked-row profile-linked-row--clickable"
                onClick={() => navigate('/health-cases')}
              >
                <div>
                  <div className="profile-linked-title">
                    {item.id} · {item.healthConcern}
                  </div>
                  <div className="profile-linked-sub">
                    {item.assignedVeterinarian} · {item.lastUpdatedDate}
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
