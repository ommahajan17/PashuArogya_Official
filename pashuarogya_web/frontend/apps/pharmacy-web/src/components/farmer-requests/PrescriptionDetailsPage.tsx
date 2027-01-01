import { useMemo, useState } from 'react'
import type {
  AvailabilityStatus,
  MedicineRecord,
  PrescribedMedicineItem,
  PrescriptionRequestRecord,
  PrescriptionStatus,
} from '../../types/pharmacy'
import { getAnimalEmoji, getMedicinePricing } from '../../utils/medicineFormat'
import {
  buildPrescriptionAutoReply,
  buildSnapshotPrescribedMedicines,
  isRxRespondedStatus,
  resolvePrescriptionStockSummary,
} from '../../utils/prescriptionAvailability'
import {
  ArrowLeftIcon,
  CalendarClockIcon,
  ClockIcon,
  CloseIcon,
  EyeIcon,
  FileTextIcon,
  MapPinIcon,
  PhoneIcon,
  PillIcon,
  ShieldCheckIcon,
  StethoscopeIcon,
  UserIcon,
} from '../icons/PharmacyIcons'
import { MedicineArtwork } from '../MedicineArtwork'
import { AvailabilityChip } from '../StatusChip'
import {
  AvailabilityReplyCard,
  type AvailabilityReplyItemInput,
} from './AvailabilityReplyCard'
import { PrescriptionStatusBadge } from './PrescriptionStatusBadge'

interface PrescriptionDetailsPageProps {
  prescription: PrescriptionRequestRecord
  medicines: MedicineRecord[]
  onBack: () => void
  onRespondPrescription: (
    prescriptionId: string,
    nextStatus: PrescriptionStatus,
    responseNote: string,
    itemsSnapshot: PrescribedMedicineItem[],
    autoSyncWithStock: boolean,
  ) => void
}

export function PrescriptionDetailsPage({
  prescription,
  medicines,
  onBack,
  onRespondPrescription,
}: PrescriptionDetailsPageProps) {
  const [previewZoomOpen, setPreviewZoomOpen] = useState(false)

  const stockSummary = useMemo(
    () => resolvePrescriptionStockSummary(prescription, medicines),
    [prescription, medicines],
  )

  const replyItems = useMemo<AvailabilityReplyItemInput[]>(
    () =>
      stockSummary.items.map((resolved) => ({
        key: resolved.item.itemId,
        medicineName: resolved.item.medicineName,
        liveStatus: resolved.liveStatus,
        savedStatus: resolved.item.availabilitySnapshot,
        matchedMedicine: resolved.matchedMedicine,
      })),
    [stockSummary.items],
  )

  const animalEmoji = getAnimalEmoji(prescription.animalDetails.species)
  const hasSavedReply =
    Boolean(prescription.pharmacistNotes) &&
    (isRxRespondedStatus(prescription.status) || prescription.status === 'DISPENSED')

  function resolveRxStatusFromChoices(
    choices: Record<string, AvailabilityStatus>,
  ): PrescriptionStatus {
    if (prescription.status === 'DISPENSED') return 'DISPENSED'
    const resolvedStatuses = stockSummary.items.map(
      (i) => choices[i.item.itemId] ?? i.liveStatus,
    )
    const inStockCount = resolvedStatuses.filter((s) => s === 'IN_STOCK').length
    const lowStockCount = resolvedStatuses.filter((s) => s === 'LOW_STOCK').length
    const outCount = resolvedStatuses.filter(
      (s) => s === 'OUT_OF_STOCK' || s === 'UNKNOWN',
    ).length

    if (inStockCount === 0 && lowStockCount === 0) return 'REJECTED'
    if (lowStockCount > 0 || outCount > 0) return 'PARTIALLY_AVAILABLE'
    return 'ACCEPTED'
  }

  function renderAttachmentPreview(isExpanded = false) {
    const { attachment } = prescription
    if (attachment.url && attachment.kind === 'image') {
      return (
        <img
          src={attachment.url}
          alt={attachment.title}
          className={isExpanded ? 'rx-preview-real-img is-expanded' : 'rx-preview-real-img'}
        />
      )
    }

    if (attachment.url && attachment.kind === 'pdf') {
      return (
        <iframe
          src={attachment.url}
          title={attachment.title}
          className={isExpanded ? 'rx-preview-pdf-frame is-expanded' : 'rx-preview-pdf-frame'}
        />
      )
    }

    return (
      <div className={`rx-slip-preview ${isExpanded ? 'is-expanded' : ''}`}>
        <div className="rx-slip-header">
          <div style={{ minWidth: 0 }}>
            <div className="rx-slip-clinic">{prescription.veterinarian.clinicName}</div>
            <div className="rx-slip-vet">
              {prescription.veterinarian.name} • {prescription.veterinarian.licenseNo}
            </div>
          </div>
          <span className="rx-slip-kind-pill">
            {attachment.kind === 'pdf' ? 'PDF Rx' : 'Image Rx'}
          </span>
        </div>

        <div className="rx-slip-meta">
          <span>
            <strong>Rx:</strong> #{prescription.prescriptionId}
          </span>
          <span>
            <strong>Date:</strong> {prescription.prescribedDate.split(',')[0]}
          </span>
        </div>

        <div className="rx-slip-body">
          <div className="rx-slip-symbol">Rx</div>
          <ul className="rx-slip-meds">
            {prescription.prescribedMedicines.map((m) => (
              <li key={m.itemId}>
                <strong>{m.medicineName}</strong> — {m.dosage} ({m.frequency}, {m.duration})
              </li>
            ))}
          </ul>
          {attachment.issuedNotes && (
            <div className="rx-slip-note">Note: {attachment.issuedNotes}</div>
          )}
        </div>

        <div className="rx-slip-footer">
          <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
            {attachment.fileName}
          </span>
          <span className="rx-slip-sign">Signed • {prescription.veterinarian.name}</span>
        </div>
      </div>
    )
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '18px' }}>
      {/* Clean Top Bar */}
      <div className="med-full-topbar">
        <div className="med-full-breadcrumb-row">
          <button
            type="button"
            className="btn-secondary med-full-back-btn"
            onClick={onBack}
          >
            <ArrowLeftIcon size={15} />
            <span>Back to Vet Prescriptions</span>
          </button>
          <span className="med-full-breadcrumb">
            Vet Prescriptions <span>/</span> <strong>#{prescription.prescriptionId}</strong>
          </span>
        </div>

        <div className="med-full-top-actions">
          <span className="inquiry-time-chip">
            <ClockIcon size={12} />
            <span>{prescription.prescribedDate}</span>
          </span>
          <PrescriptionStatusBadge status={prescription.status} />
        </div>
      </div>

      {/* Main Clean Split View */}
      <div className="rx-clean-split">
        {/* Left Column: Sky-Blue Prescription Info + Warm Cream Slip */}
        <aside className="rx-clean-sidebar">
          <section
            className="dash-card inquiry-section-card inquiry-section-farmer rx-patient-card"
            aria-labelledby="rx-info-heading"
          >
            <div className="dash-card-header" style={{ marginBottom: '2px' }}>
              <div className="dash-card-title-group">
                <span className="dash-card-icon inquiry-icon-sky">
                  <StethoscopeIcon size={18} />
                </span>
                <h2 id="rx-info-heading" className="dash-card-title">
                  Prescription Details
                </h2>
              </div>
            </div>

            <div className="rx-patient-hero">
              <div className="rx-animal-avatar" aria-hidden="true">
                <span className="rx-animal-emoji">{animalEmoji}</span>
              </div>
              <div style={{ minWidth: 0, flex: 1 }}>
                <div className="rx-patient-species">
                  {prescription.animalDetails.species}
                  {prescription.animalDetails.breed ? ` • ${prescription.animalDetails.breed}` : ''}
                </div>
                <div className="rx-patient-sub">
                  {[
                    prescription.animalDetails.age,
                    prescription.animalDetails.weight,
                    prescription.animalDetails.tagNumber
                      ? `#${prescription.animalDetails.tagNumber}`
                      : null,
                  ]
                    .filter(Boolean)
                    .join(' • ')}
                </div>
              </div>
            </div>

            {prescription.animalDetails.diagnosis && (
              <div className="inquiry-farmer-message-box" style={{ marginTop: 0 }}>
                <div className="inquiry-farmer-message-label">Diagnosis</div>
                <p className="inquiry-farmer-message-text">
                  {prescription.animalDetails.diagnosis}
                </p>
              </div>
            )}

            <div className="inquiry-kv-surface">
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">
                  <UserIcon size={13} /> Farmer
                </span>
                <span className="rx-clean-kv-val">{prescription.farmerName}</span>
              </div>
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">
                  <PhoneIcon size={13} /> Phone
                </span>
                <span className="rx-clean-kv-val">
                  <a
                    href={`tel:${prescription.farmerPhone.replace(/\s+/g, '')}`}
                    style={{ color: '#1d4ed8', textDecoration: 'underline' }}
                  >
                    {prescription.farmerPhone}
                  </a>
                </span>
              </div>
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">
                  <MapPinIcon size={13} /> Village
                </span>
                <span className="rx-clean-kv-val">{prescription.farmerLocation}</span>
              </div>
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">
                  <StethoscopeIcon size={13} /> Vet Doctor
                </span>
                <span className="rx-clean-kv-val">{prescription.veterinarian.name}</span>
              </div>
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">
                  <ShieldCheckIcon size={13} /> Clinic / Reg
                </span>
                <span className="rx-clean-kv-val">
                  {prescription.veterinarian.clinicName} ({prescription.veterinarian.licenseNo})
                </span>
              </div>
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">
                  <CalendarClockIcon size={13} /> Issued / Valid
                </span>
                <span className="rx-clean-kv-val">
                  {prescription.prescribedDate.split(',')[0]} • Valid till{' '}
                  {prescription.validUntil || '7 Days'}
                </span>
              </div>
            </div>
          </section>

          {/* Soft Warm Cream Card: Prescription Slip */}
          <section className="dash-card inquiry-section-card rx-slip-section-card">
            <div className="dash-card-header" style={{ marginBottom: '12px' }}>
              <div className="dash-card-title-group">
                <span className="dash-card-icon rx-icon-amber">
                  <FileTextIcon size={17} />
                </span>
                <h2 className="dash-card-title">Prescription Slip</h2>
              </div>
              <button
                type="button"
                className="btn-action btn-action-view"
                onClick={() => setPreviewZoomOpen(true)}
              >
                <EyeIcon size={14} />
                <span>Zoom</span>
              </button>
            </div>
            {renderAttachmentPreview(false)}
          </section>
        </aside>

        {/* Right Column: Mint Prescribed Medicines + Lavender Interactive Availability */}
        <div className="rx-clean-main">
          <section
            className="dash-card inquiry-section-card inquiry-section-medicine"
            aria-labelledby="prescribed-meds-heading"
          >
            <div className="dash-card-header" style={{ marginBottom: '12px' }}>
              <div className="dash-card-title-group">
                <span className="dash-card-icon inquiry-icon-mint">
                  <PillIcon size={18} />
                </span>
                <h2 id="prescribed-meds-heading" className="dash-card-title">
                  Prescribed Medicines ({stockSummary.totalCount})
                </h2>
              </div>
              <span className="status-chip status-chip--instock">
                <span>
                  {stockSummary.availableItems.length}/{stockSummary.totalCount} In Stock
                </span>
              </span>
            </div>

            <div className="inquiry-multi-med-list">
              {stockSummary.items.map(({ item, matchedMedicine, liveStatus }) => {
                const pricing = getMedicinePricing(
                  matchedMedicine?.price,
                  matchedMedicine?.discountPercent,
                )
                return (
                  <div key={item.itemId} className="inquiry-multi-med-row">
                    <div className="inquiry-multi-med-thumb">
                      <MedicineArtwork
                        form={matchedMedicine?.form || ''}
                        medicineName={item.medicineName}
                        imageUrl={matchedMedicine?.imageUrl}
                        fill
                      />
                    </div>
                    <div className="inquiry-multi-med-main">
                      <div className="inquiry-multi-med-head">
                        <span className="inquiry-multi-med-title">{item.medicineName}</span>
                        <AvailabilityChip status={liveStatus} />
                      </div>
                      <div className="inquiry-med-meta-chips">
                        <span className="inquiry-med-chip">
                          Rx: {item.prescribedQuantity} {item.quantityUnit}
                        </span>
                        <span className="inquiry-med-chip">
                          {item.dosage} • {item.frequency} ({item.duration})
                        </span>
                        {matchedMedicine?.stockQuantity !== undefined && (
                          <span className="inquiry-med-chip">
                            Store: {matchedMedicine.stockQuantity}{' '}
                            {matchedMedicine.stockUnit || item.quantityUnit}
                          </span>
                        )}
                        {pricing.hasPrice && (
                          <span className="inquiry-med-chip is-price">
                            {pricing.formattedFinal}
                          </span>
                        )}
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          </section>

          <AvailabilityReplyCard
            key={`${prescription.prescriptionId}-${prescription.status}-${prescription.respondedAt ?? 'init'}`}
            headingId="rx-availability-heading"
            sentAudienceLabel="Farmer & Vet"
            items={replyItems}
            hasSavedReply={hasSavedReply}
            savedResponse={hasSavedReply ? prescription.pharmacistNotes : undefined}
            savedRespondedAt={prescription.respondedAt}
            savedResolvedAt={prescription.dispensedAt}
            isResolved={prescription.status === 'DISPENSED'}
            autoSyncDefault={prescription.autoSyncWithStock ?? true}
            stockChangedSinceReply={stockSummary.hasStockChangedSinceReply}
            buildAutoMessage={(choices) =>
              buildPrescriptionAutoReply(prescription, medicines, choices)
            }
            onSendAvailability={(replyText, choices, autoSyncEnabled) => {
              onRespondPrescription(
                prescription.prescriptionId,
                resolveRxStatusFromChoices(choices),
                replyText,
                buildSnapshotPrescribedMedicines(prescription, medicines, choices),
                autoSyncEnabled,
              )
            }}
            onMarkResolved={(replyText, choices, autoSyncEnabled) => {
              onRespondPrescription(
                prescription.prescriptionId,
                'DISPENSED',
                replyText,
                buildSnapshotPrescribedMedicines(prescription, medicines, choices),
                autoSyncEnabled,
              )
            }}
            onReopenToResponded={(replyText, choices, autoSyncEnabled) => {
              const nonResolved =
                prescription.status === 'DISPENSED'
                  ? 'ACCEPTED'
                  : resolveRxStatusFromChoices(choices)
              onRespondPrescription(
                prescription.prescriptionId,
                nonResolved,
                replyText,
                buildSnapshotPrescribedMedicines(prescription, medicines, choices),
                autoSyncEnabled,
              )
            }}
          />
        </div>
      </div>

      {/* Expanded Prescription Preview Modal */}
      {previewZoomOpen && (
        <div
          className="modal-overlay"
          role="dialog"
          aria-modal="true"
          aria-label="Expanded prescription preview"
        >
          <div className="modal-card-lg" style={{ maxWidth: '780px' }}>
            <button
              type="button"
              className="modal-close-corner"
              onClick={() => setPreviewZoomOpen(false)}
              aria-label="Close prescription preview"
            >
              <CloseIcon size={18} />
            </button>
            <div className="modal-title-row" style={{ marginBottom: '14px', paddingRight: '36px' }}>
              <span className="modal-title-badge" aria-hidden="true">
                <FileTextIcon size={18} />
              </span>
              <h2 style={{ fontSize: '1.1rem', fontWeight: 800, color: 'var(--pa-forest-ink)' }}>
                {prescription.attachment.title}
              </h2>
            </div>
            {renderAttachmentPreview(true)}
          </div>
        </div>
      )}
    </div>
  )
}
