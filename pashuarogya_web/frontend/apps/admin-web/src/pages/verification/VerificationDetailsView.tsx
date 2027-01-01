import { useState } from 'react'
import { ConfirmDialog } from '../../components/ConfirmDialog'
import {
  EntityProfileLayout,
  ProfileDetailField,
  ProfileSectionCard,
} from '../../components/EntityProfileLayout'
import { StatusBadge } from '../../components/StatusBadge'
import {
  getGoshalaMedia,
  getVeterinarianMedia,
  type EntityMediaAsset,
} from '../../data/moduleMediaData'
import { DocumentPreviewModal } from './DocumentPreviewModal'
import { RejectApplicationDialog } from './VerificationActionDialogs'
import type { VerificationStatusUpdatePayload } from './verificationStore'
import {
  getDocumentStatusVariant,
  getVerificationStatusVariant,
  type VerificationRequestRecord,
  type VerificationTabId,
} from './verificationData'

export interface VerificationDetailsViewProps {
  record: VerificationRequestRecord
  onBack: () => void
  onUpdateStatus: (payload: VerificationStatusUpdatePayload) => void
}

function getCategoryLabel(category: VerificationTabId): string {
  switch (category) {
    case 'veterinarians':
      return 'Veterinarian Verification'
    case 'goshalas':
      return 'Goshala Verification'
  }
}

function getCategoryMedia(record: VerificationRequestRecord): EntityMediaAsset {
  const numericHint = Number.parseInt(record.id.replace(/\D/g, ''), 10) || 0
  switch (record.category) {
    case 'veterinarians':
      return getVeterinarianMedia(numericHint)
    case 'goshalas':
      return getGoshalaMedia(numericHint)
  }
}

export function VerificationDetailsView({
  record,
  onBack,
  onUpdateStatus,
}: VerificationDetailsViewProps) {
  const [isApproveDialogOpen, setIsApproveDialogOpen] = useState(false)
  const [isRejectDialogOpen, setIsRejectDialogOpen] = useState(false)
  const [viewerDocIndex, setViewerDocIndex] = useState<number | null>(null)

  const media = getCategoryMedia(record)
  const categoryLabel = getCategoryLabel(record.category)
  const veterinarianProfile =
    record.category === 'veterinarians'
      ? record.veterinarianProfile
      : undefined
  const goshalaProfile =
    record.category === 'goshalas' ? record.goshalaProfile : undefined
  const isVeterinarian = record.category === 'veterinarians'

  function getDefaultApprovalNote(): string {
    if (isVeterinarian) {
      return 'Veterinary qualification, council registration number, certificate, and clinic details approved in local preview.'
    }
    return 'Goshala trust registration, trustee identity, land documents, and shelter capacity approved in local preview.'
  }

  function handleConfirmApproval() {
    onUpdateStatus({
      id: record.id,
      nextStatus: 'Verified',
      note: getDefaultApprovalNote(),
    })
    setIsApproveDialogOpen(false)
  }

  function handleConfirmRejection(reason: string) {
    onUpdateStatus({
      id: record.id,
      nextStatus: 'Rejected',
      note: `Rejected — ${reason}`,
      rejectionReason: reason,
    })
    setIsRejectDialogOpen(false)
  }

  const approvalDialogTitle = `Approve ${record.applicantName}?`
  const approvalDialogDescription = isVeterinarian
    ? 'Confirm approval to mark this veterinarian as Verified immediately in local mock state and update all verification summary counts.'
    : 'Confirm approval to mark this goshala as Verified immediately in local mock state and update all verification summary counts.'
  const approvalConfirmLabel = 'Confirm Approval'

  return (
    <>
      <EntityProfileLayout
        sectionLabel="Verification Center"
        backLabel="Back to Verification Center"
        onBack={onBack}
        title={record.applicantName}
        subtitle={`${record.id} · ${record.referenceNumber}`}
        photoSrc={media.src}
        photoAlt={media.alt}
        topActions={
          <>
            <button
              type="button"
              className="btn btn-primary btn-sm"
              onClick={() => setIsApproveDialogOpen(true)}
              disabled={record.status === 'Verified'}
            >
              Approve
            </button>
            <button
              type="button"
              className="btn btn-danger btn-sm"
              onClick={() => setIsRejectDialogOpen(true)}
              disabled={record.status === 'Rejected'}
            >
              Reject
            </button>
          </>
        }
        badges={
          <>
            <StatusBadge
              label={record.status}
              variant={getVerificationStatusVariant(record.status)}
            />
            <StatusBadge label={categoryLabel} variant="neutral" />
          </>
        }
      >
        {record.status === 'Rejected' && record.rejectionReason ? (
          <ProfileSectionCard
            title="Rejection Reason"
            badge={<StatusBadge label="Rejected" variant="danger" />}
          >
            <p className="verification-status-callout verification-status-callout--danger">
              {record.rejectionReason}
            </p>
          </ProfileSectionCard>
        ) : null}

        {record.status === 'More Info Requested' &&
        record.requestedDocuments &&
        record.requestedDocuments.length > 0 ? (
          <ProfileSectionCard
            title="Requested Additional Documents"
            badge={
              <StatusBadge
                label={`${record.requestedDocuments.length} Requested`}
                variant="info"
              />
            }
          >
            <ul className="verification-requested-docs-list">
              {record.requestedDocuments.map((docLabel) => (
                <li key={docLabel} className="verification-requested-docs-item">
                  <span>{docLabel}</span>
                  <StatusBadge label="Requested" variant="warning" />
                </li>
              ))}
            </ul>
          </ProfileSectionCard>
        ) : null}

        {veterinarianProfile ? (
          <>
            <ProfileSectionCard
              title="Doctor Details"
              badge={
                <StatusBadge
                  label={`Registered ${record.submittedDate}`}
                  variant="info"
                />
              }
            >
              <dl className="profile-spec-grid">
                <ProfileDetailField
                  label="Doctor Name"
                  value={record.applicantName}
                />
                <ProfileDetailField
                  label="Application ID"
                  value={record.id}
                  mono
                />
                <ProfileDetailField
                  label="Mobile Number"
                  value={record.phone}
                  mono
                />
                <ProfileDetailField
                  label="Email Address"
                  value={record.email}
                  mono
                />
                <ProfileDetailField
                  label="Gender"
                  value={veterinarianProfile.gender}
                />
                <ProfileDetailField
                  label="Clinical Experience"
                  value={veterinarianProfile.experience}
                />
                <ProfileDetailField
                  label="Languages Spoken"
                  value={veterinarianProfile.languagesSpoken}
                />
                <ProfileDetailField
                  label="Practice Location"
                  value={record.location}
                />
              </dl>
            </ProfileSectionCard>

            <ProfileSectionCard
              title="Veterinary Qualification & Council Registration"
              badge={
                <StatusBadge
                  label={veterinarianProfile.councilRegistrationNumber}
                  variant="info"
                />
              }
            >
              <dl className="profile-spec-grid">
                <ProfileDetailField
                  label="Veterinary Qualification"
                  value={veterinarianProfile.qualification}
                />
                <ProfileDetailField
                  label="Specialization"
                  value={veterinarianProfile.specialization}
                />
                <ProfileDetailField
                  label="University / Institution"
                  value={veterinarianProfile.university}
                  full
                />
                <ProfileDetailField
                  label="Graduation Year"
                  value={veterinarianProfile.graduationYear}
                  mono
                />
                <ProfileDetailField
                  label="Council Registration Number"
                  value={veterinarianProfile.councilRegistrationNumber}
                  mono
                />
                <ProfileDetailField
                  label="State Veterinary Council"
                  value={veterinarianProfile.councilName}
                />
                <ProfileDetailField
                  label="Registration Validity"
                  value={veterinarianProfile.registrationValidUntil}
                />
              </dl>
            </ProfileSectionCard>

            <ProfileSectionCard title="Clinic Details">
              <dl className="profile-spec-grid">
                <ProfileDetailField
                  label="Clinic / Practice Name"
                  value={veterinarianProfile.clinicName}
                />
                <ProfileDetailField
                  label="Clinic Type"
                  value={veterinarianProfile.clinicType}
                />
                <ProfileDetailField
                  label="Clinic Address"
                  value={veterinarianProfile.clinicAddress}
                  full
                />
                <ProfileDetailField
                  label="City & State"
                  value={`${veterinarianProfile.city}, ${veterinarianProfile.state}`}
                />
                <ProfileDetailField
                  label="PIN Code"
                  value={veterinarianProfile.pinCode}
                  mono
                />
                <ProfileDetailField
                  label="Consultation Hours"
                  value={veterinarianProfile.consultationHours}
                />
                <ProfileDetailField
                  label="Emergency / Field Support"
                  value={veterinarianProfile.emergencyAvailability}
                />
              </dl>
            </ProfileSectionCard>
          </>
        ) : goshalaProfile ? (
          <>
            <ProfileSectionCard
              title="Goshala Details"
              badge={
                <StatusBadge
                  label={`Registered ${record.submittedDate}`}
                  variant="info"
                />
              }
            >
              <dl className="profile-spec-grid">
                <ProfileDetailField
                  label="Goshala Name"
                  value={record.applicantName}
                />
                <ProfileDetailField
                  label="Application ID"
                  value={record.id}
                  mono
                />
                <ProfileDetailField
                  label="Organization Type"
                  value={goshalaProfile.organizationType}
                />
                <ProfileDetailField
                  label="Established Year"
                  value={goshalaProfile.establishedYear}
                  mono
                />
                <ProfileDetailField
                  label="Contact Phone"
                  value={record.phone}
                  mono
                />
                <ProfileDetailField
                  label="Email Address"
                  value={record.email}
                  mono
                />
                <ProfileDetailField
                  label="Shelter Address"
                  value={goshalaProfile.shelterAddress}
                  full
                />
                <ProfileDetailField
                  label="City & State"
                  value={`${goshalaProfile.city}, ${goshalaProfile.state}`}
                />
                <ProfileDetailField
                  label="PIN Code"
                  value={goshalaProfile.pinCode}
                  mono
                />
              </dl>
            </ProfileSectionCard>

            <ProfileSectionCard
              title="Trustee Information"
              badge={
                <StatusBadge
                  label={goshalaProfile.totalTrustees}
                  variant="neutral"
                />
              }
            >
              <dl className="profile-spec-grid">
                <ProfileDetailField
                  label="Primary Trustee / Contact Person"
                  value={goshalaProfile.trusteeName}
                />
                <ProfileDetailField
                  label="Designation / Role"
                  value={goshalaProfile.trusteeRole}
                />
                <ProfileDetailField
                  label="Trustee Mobile Number"
                  value={goshalaProfile.trusteePhone}
                  mono
                />
                <ProfileDetailField
                  label="Trustee ID Proof (Sample)"
                  value={goshalaProfile.trusteeIdProof}
                  mono
                />
                <ProfileDetailField
                  label="Governing Board"
                  value={goshalaProfile.totalTrustees}
                />
              </dl>
            </ProfileSectionCard>

            <ProfileSectionCard
              title="Trust Registration & AWBI Details"
              badge={
                <StatusBadge
                  label={
                    goshalaProfile.awbiApplicable
                      ? 'AWBI Applicable'
                      : 'AWBI Not Applicable'
                  }
                  variant={goshalaProfile.awbiApplicable ? 'info' : 'neutral'}
                />
              }
            >
              <dl className="profile-spec-grid">
                <ProfileDetailField
                  label="Trust / Society Registration No."
                  value={goshalaProfile.trustRegistrationNumber}
                  mono
                />
                <ProfileDetailField
                  label="Trust Registration Date"
                  value={goshalaProfile.trustRegistrationDate}
                />
                <ProfileDetailField
                  label="Registering Authority"
                  value={goshalaProfile.trustRegistrationAuthority}
                  full
                />
                <ProfileDetailField
                  label="State Animal Welfare Board"
                  value={goshalaProfile.stateWelfareBoard}
                  full
                />
                {goshalaProfile.awbiApplicable ? (
                  <>
                    <ProfileDetailField
                      label="AWBI Registration Number"
                      value={goshalaProfile.awbiRegistrationNumber ?? '—'}
                      mono
                    />
                    <ProfileDetailField
                      label="AWBI Recognition Status"
                      value={goshalaProfile.awbiStatus}
                    />
                  </>
                ) : (
                  <ProfileDetailField
                    label="AWBI Applicability"
                    value={goshalaProfile.awbiStatus}
                    full
                  />
                )}
              </dl>
            </ProfileSectionCard>

            <ProfileSectionCard
              title="Shelter & Land Information"
              badge={
                <StatusBadge
                  label={`${Math.round((goshalaProfile.currentCattleCount / goshalaProfile.maxCapacity) * 100)}% Occupancy`}
                  variant="success"
                />
              }
            >
              <dl className="profile-spec-grid">
                <ProfileDetailField
                  label="Land Ownership Type"
                  value={goshalaProfile.landOwnershipType}
                />
                <ProfileDetailField
                  label="Total Land Area"
                  value={goshalaProfile.totalLandArea}
                />
                <ProfileDetailField
                  label="Current Cattle Count"
                  value={`${goshalaProfile.currentCattleCount} Animals`}
                />
                <ProfileDetailField
                  label="Maximum Shelter Capacity"
                  value={`${goshalaProfile.maxCapacity} Animals`}
                />
                <ProfileDetailField
                  label="Covered Cattle Sheds"
                  value={`${goshalaProfile.coveredShedCount} Sheds`}
                />
                <ProfileDetailField
                  label="Quarantine / Isolation Capacity"
                  value={`${goshalaProfile.quarantineBayCapacity} Animals`}
                />
                <ProfileDetailField
                  label="Water & Fodder Infrastructure"
                  value={goshalaProfile.waterAndFodderStorage}
                  full
                />
                <ProfileDetailField
                  label="Veterinary Care Support"
                  value={goshalaProfile.veterinarySupport}
                  full
                />
                <ProfileDetailField
                  label="Cattle Rescue / Ambulance"
                  value={goshalaProfile.ambulanceAvailable}
                  full
                />
              </dl>
            </ProfileSectionCard>
          </>
        ) : (
          <ProfileSectionCard
            title="Applicant & Registration Details"
            badge={
              <StatusBadge
                label={`Registered ${record.submittedDate}`}
                variant="info"
              />
            }
          >
            <dl className="profile-spec-grid">
              {record.details.map((field) => (
                <ProfileDetailField
                  key={field.label}
                  label={field.label}
                  value={field.value}
                  mono={field.mono}
                  full={field.full}
                />
              ))}
            </dl>
          </ProfileSectionCard>
        )}

        <ProfileSectionCard
          title="Submitted Documents"
          badge={
            <StatusBadge
              label={`${record.documents.length} Document${record.documents.length === 1 ? '' : 's'}`}
              variant="info"
            />
          }
        >
          <div className="verification-docs-grid">
            {record.documents.map((doc, index) => {
              const ext = doc.fileName.split('.').pop()?.toUpperCase() ?? 'PDF'
              return (
                <div key={doc.id} className="verification-doc-item">
                  <div className="verification-doc-item__top">
                    <div className="verification-doc-item__icon" aria-hidden="true">
                      <svg
                        width="18"
                        height="18"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="2"
                        strokeLinecap="round"
                        strokeLinejoin="round"
                      >
                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
                        <polyline points="14 2 14 8 20 8" />
                        <line x1="16" y1="13" x2="8" y2="13" />
                        <line x1="16" y1="17" x2="8" y2="17" />
                      </svg>
                    </div>
                    <div className="verification-doc-item__info">
                      <div className="verification-doc-item__title">
                        {doc.title}
                      </div>
                      <div className="verification-doc-item__meta">
                        <span className="verification-doc-item__ext">{ext}</span>
                        <span className="data-table__mono-text">
                          {doc.fileName}
                        </span>
                      </div>
                      <div className="verification-doc-item__sub">
                        Ref: {doc.referenceCode} · Uploaded {doc.submittedDate}
                      </div>
                    </div>
                  </div>

                  <div className="verification-doc-item__footer">
                    <StatusBadge
                      label={doc.status}
                      variant={getDocumentStatusVariant(doc.status)}
                    />
                    <button
                      type="button"
                      className="btn btn-primary btn-sm"
                      onClick={() => setViewerDocIndex(index)}
                    >
                      View Document
                    </button>
                  </div>
                </div>
              )
            })}
          </div>
        </ProfileSectionCard>

        <ProfileSectionCard title="Verification Actions">
          <div className="verification-decision-box">
            <p className="verification-decision-hint">
              Review the details above, then approve or reject this application.
            </p>

            <div className="verification-decision-actions">
              <button
                type="button"
                className="btn btn-primary"
                onClick={() => setIsApproveDialogOpen(true)}
                disabled={record.status === 'Verified'}
              >
                <svg
                  width="16"
                  height="16"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2.2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  aria-hidden="true"
                >
                  <polyline points="20 6 9 17 4 12" />
                </svg>
                <span>Approve</span>
              </button>
              <button
                type="button"
                className="btn btn-danger"
                onClick={() => setIsRejectDialogOpen(true)}
                disabled={record.status === 'Rejected'}
              >
                <svg
                  width="16"
                  height="16"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2.2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  aria-hidden="true"
                >
                  <line x1="18" y1="6" x2="6" y2="18" />
                  <line x1="6" y1="6" x2="18" y2="18" />
                </svg>
                <span>Reject</span>
              </button>
            </div>
          </div>
        </ProfileSectionCard>
      </EntityProfileLayout>

      <ConfirmDialog
        open={isApproveDialogOpen}
        title={approvalDialogTitle}
        description={approvalDialogDescription}
        confirmLabel={approvalConfirmLabel}
        variant="default"
        onConfirm={handleConfirmApproval}
        onCancel={() => setIsApproveDialogOpen(false)}
      />

      <RejectApplicationDialog
        open={isRejectDialogOpen}
        applicantName={record.applicantName}
        category={record.category}
        onConfirm={handleConfirmRejection}
        onCancel={() => setIsRejectDialogOpen(false)}
      />

      <DocumentPreviewModal
        open={viewerDocIndex !== null}
        record={record}
        documents={record.documents}
        activeIndex={viewerDocIndex ?? 0}
        onSelectIndex={setViewerDocIndex}
        onClose={() => setViewerDocIndex(null)}
      />
    </>
  )
}
