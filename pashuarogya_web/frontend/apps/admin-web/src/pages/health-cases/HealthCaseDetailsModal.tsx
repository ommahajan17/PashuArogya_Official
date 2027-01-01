import {
  EntityProfileLayout,
  ProfileDetailField,
  ProfileSectionCard,
} from '../../components/EntityProfileLayout'
import { StatusBadge } from '../../components/StatusBadge'
import {
  getAnimalSpeciesMedia,
  HEALTH_CASE_CLINICAL_MEDIA,
} from '../../data/moduleMediaData'
import {
  type AdminHealthCaseRecord,
  getHealthCasePriorityBadgeVariant,
  getHealthCaseStatusBadgeVariant,
  type HealthCaseStatus,
} from './healthCasesData'

export interface HealthCaseDetailsModalProps {
  healthCase: AdminHealthCaseRecord | null
  onClose: () => void
  onUpdateStatus?: (id: string, nextStatus: HealthCaseStatus) => void
}

export function HealthCaseDetailsModal({
  healthCase,
  onClose,
  onUpdateStatus,
}: HealthCaseDetailsModalProps) {
  if (!healthCase) {
    return null
  }

  const speciesMedia = getAnimalSpeciesMedia(healthCase.species)

  return (
    <EntityProfileLayout
      sectionLabel="Health Cases"
      backLabel="Back to Health Cases"
      onBack={onClose}
      title={`${healthCase.animalName} (${healthCase.species})`}
      subtitle={`${healthCase.id} · Reported ${healthCase.reportedDate}`}
      photoSrc={HEALTH_CASE_CLINICAL_MEDIA.src}
      photoAlt={HEALTH_CASE_CLINICAL_MEDIA.alt}
      topActions={
        onUpdateStatus ? (
          <>
            {healthCase.status === 'Open' ? (
              <button
                type="button"
                className="btn btn-secondary btn-sm"
                onClick={() =>
                  onUpdateStatus(healthCase.id, 'Under Treatment')
                }
              >
                Start Treatment
              </button>
            ) : null}
            {healthCase.status !== 'Resolved' ? (
              <button
                type="button"
                className="btn btn-primary btn-sm"
                onClick={() => onUpdateStatus(healthCase.id, 'Resolved')}
              >
                Mark Resolved
              </button>
            ) : (
              <button
                type="button"
                className="btn btn-secondary btn-sm"
                onClick={() => onUpdateStatus(healthCase.id, 'Open')}
              >
                Reopen Case
              </button>
            )}
          </>
        ) : undefined
      }
      badges={
        <>
          <StatusBadge
            label={healthCase.priority}
            variant={getHealthCasePriorityBadgeVariant(healthCase.priority)}
          />
          <StatusBadge
            label={healthCase.status}
            variant={getHealthCaseStatusBadgeVariant(healthCase.status)}
          />
        </>
      }
    >
      <ProfileSectionCard title="Case Details">
        <div className="profile-linked-row" style={{ marginBottom: '8px' }}>
          <div className="profile-linked-left">
            <div className="entity-thumb-box">
              <img
                src={speciesMedia.src}
                alt={speciesMedia.alt}
                className="entity-thumb-img"
              />
            </div>
            <div>
              <div className="profile-linked-title">
                {healthCase.animalName} · {healthCase.species} ({healthCase.breed})
              </div>
              <div className="profile-linked-sub">
                Animal ID: {healthCase.animalId} · Owner: {healthCase.ownerName}
              </div>
            </div>
          </div>
        </div>

        <dl className="profile-spec-grid">
          <ProfileDetailField label="Veterinarian" value={healthCase.assignedVeterinarian} />
          <ProfileDetailField label="Owner Contact" value={healthCase.ownerContact} mono />
          <ProfileDetailField label="Reported" value={healthCase.reportedDate} />
          <ProfileDetailField label="Last Updated" value={healthCase.lastUpdatedDate} />
          <ProfileDetailField label="Location" value={healthCase.location} full />
          <ProfileDetailField label="Health Concern" value={healthCase.healthConcern} full />
          <ProfileDetailField label="Notes" value={healthCase.treatmentNotes} full />
        </dl>
      </ProfileSectionCard>
    </EntityProfileLayout>
  )
}
