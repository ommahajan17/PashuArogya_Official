import { useNavigate } from 'react-router-dom'
import { StatusBadge } from '../../components/StatusBadge'
import {
  EntityProfileLayout,
  ProfileDetailField,
  ProfileSectionCard,
} from '../../components/EntityProfileLayout'
import {
  getAnimalSpeciesMedia,
  getUserRoleMedia,
} from '../../data/moduleMediaData'
import {
  getAnimalHealthBadgeVariant,
  SAMPLE_ANIMALS_DATA,
} from '../animals/animalsData'
import {
  getHealthCaseStatusBadgeVariant,
  SAMPLE_HEALTH_CASES_DATA,
} from '../health-cases/healthCasesData'
import {
  type AdminUserRecord,
  getStatusBadgeVariant,
  type UserAccountStatus,
} from './usersData'

export interface UserDetailsModalProps {
  user: AdminUserRecord | null
  onClose: () => void
  onUpdateStatus?: (id: string, nextStatus: UserAccountStatus) => void
}

export function UserDetailsModal({
  user,
  onClose,
  onUpdateStatus,
}: UserDetailsModalProps) {
  const navigate = useNavigate()

  if (!user) {
    return null
  }

  const media = getUserRoleMedia('Farmer')
  const linkedAnimals = SAMPLE_ANIMALS_DATA.filter(
    (animal) => animal.ownerName.toLowerCase() === user.name.toLowerCase()
  )
  const linkedCases = SAMPLE_HEALTH_CASES_DATA.filter(
    (item) => item.ownerName.toLowerCase() === user.name.toLowerCase()
  )

  return (
    <EntityProfileLayout
      sectionLabel="Farmers"
      backLabel="Back to Farmers"
      onBack={onClose}
      title={user.name}
      subtitle={`${user.id} · ${user.location}`}
      photoSrc={media.src}
      photoAlt={media.alt}
      topActions={
        onUpdateStatus ? (
          user.status === 'Active' ? (
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              onClick={() => onUpdateStatus(user.id, 'Inactive')}
            >
              Deactivate
            </button>
          ) : (
            <button
              type="button"
              className="btn btn-primary btn-sm"
              onClick={() => onUpdateStatus(user.id, 'Active')}
            >
              Activate
            </button>
          )
        ) : undefined
      }
      badges={
        <>
          <StatusBadge label="Farmer" variant="info" />
          <StatusBadge
            label={user.status}
            variant={getStatusBadgeVariant(user.status)}
          />
        </>
      }
    >
      <ProfileSectionCard title="Farmer Details">
        <dl className="profile-spec-grid">
          <ProfileDetailField label="Full Name" value={user.name} />
          <ProfileDetailField label="Farmer ID" value={user.id} mono />
          <ProfileDetailField label="Mobile Number" value={user.phone} mono />
          <ProfileDetailField label="Email" value={user.email} mono />
          <ProfileDetailField label="Joined" value={user.registrationDate} />
          <ProfileDetailField label="Location" value={user.location} />
        </dl>
      </ProfileSectionCard>

      <ProfileSectionCard
        title="Farming Information"
        badge={
          <StatusBadge
            label={`${user.totalAnimals} Animals`}
            variant="success"
          />
        }
      >
        <dl className="profile-spec-grid">
          <ProfileDetailField label="Farm Type" value={user.farmType} />
          <ProfileDetailField label="Landholding Area" value={user.landArea} />
          <ProfileDetailField
            label="Primary Livestock"
            value={user.primaryLivestock}
            full
          />
          <ProfileDetailField
            label="Dairy Cooperative / Union"
            value={user.cooperativeName}
            full
          />
        </dl>
      </ProfileSectionCard>

      {linkedAnimals.length > 0 ? (
        <ProfileSectionCard
          title="Registered Animals"
          badge={<StatusBadge label={`${linkedAnimals.length}`} variant="success" />}
        >
          <div className="profile-linked-list">
            {linkedAnimals.map((animal) => {
              const animalMedia = getAnimalSpeciesMedia(animal.species)
              return (
                <button
                  key={animal.id}
                  type="button"
                  className="profile-linked-row profile-linked-row--clickable"
                  onClick={() => navigate('/animals')}
                >
                  <div className="profile-linked-left">
                    <div className="entity-thumb-box">
                      <img
                        src={animalMedia.src}
                        alt={animalMedia.alt}
                        className="entity-thumb-img"
                      />
                    </div>
                    <div>
                      <div className="profile-linked-title">
                        {animal.name} · {animal.species} ({animal.breed})
                      </div>
                      <div className="profile-linked-sub">
                        {animal.id} · {animal.gender} · {animal.age}
                      </div>
                    </div>
                  </div>
                  <StatusBadge
                    label={animal.healthStatus}
                    variant={getAnimalHealthBadgeVariant(animal.healthStatus)}
                  />
                </button>
              )
            })}
          </div>
        </ProfileSectionCard>
      ) : null}

      {linkedCases.length > 0 ? (
        <ProfileSectionCard
          title="Health Cases"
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
                    {item.id} · {item.animalName} ({item.species})
                  </div>
                  <div className="profile-linked-sub">
                    {item.healthConcern} · {item.assignedVeterinarian}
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
