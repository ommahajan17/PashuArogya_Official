import { useMemo, useState } from 'react'
import type {
  DispensingHistoryRecord,
  MedicineRecord,
  PrescribedMedicineItem,
  PrescriptionRequestRecord,
  PrescriptionStatus,
} from '../types/pharmacy'
import { CheckCircleIcon, CloseIcon } from './icons/PharmacyIcons'
import { PrescriptionDetailsPage } from './farmer-requests/PrescriptionDetailsPage'
import { PrescriptionRequestsSection } from './farmer-requests/PrescriptionRequestsSection'

interface PrescriptionsViewProps {
  prescriptions: PrescriptionRequestRecord[]
  dispensingHistory?: DispensingHistoryRecord[]
  medicines: MedicineRecord[]
  onRespondPrescription?: (
    prescriptionId: string,
    nextStatus: PrescriptionStatus,
    responseNote: string,
    itemsSnapshot: PrescribedMedicineItem[],
    autoSyncWithStock: boolean,
  ) => void
}

export function PrescriptionsView({
  prescriptions,
  medicines,
  onRespondPrescription,
}: PrescriptionsViewProps) {
  const [selectedPrescriptionId, setSelectedPrescriptionId] = useState<string | null>(null)
  const [feedbackToast, setFeedbackToast] = useState<string | null>(null)

  const selectedPrescription = useMemo(
    () =>
      selectedPrescriptionId
        ? prescriptions.find((rx) => rx.prescriptionId === selectedPrescriptionId) ?? null
        : null,
    [prescriptions, selectedPrescriptionId],
  )

  function handleRespondRx(
    prescriptionId: string,
    nextStatus: PrescriptionStatus,
    responseNote: string,
    itemsSnapshot: PrescribedMedicineItem[],
    autoSyncWithStock: boolean,
  ) {
    onRespondPrescription?.(
      prescriptionId,
      nextStatus,
      responseNote,
      itemsSnapshot,
      autoSyncWithStock,
    )
    setFeedbackToast(
      nextStatus === 'DISPENSED'
        ? `Prescription #${prescriptionId} marked as Resolved.`
        : `Availability reply sent for Prescription #${prescriptionId}.`,
    )
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {feedbackToast && (
        <div className="toast-feedback" role="status">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <CheckCircleIcon size={18} />
            <span>{feedbackToast}</span>
          </div>
          <button
            type="button"
            onClick={() => setFeedbackToast(null)}
            aria-label="Dismiss feedback"
            style={{ color: 'inherit', padding: '2px 6px', borderRadius: '4px' }}
          >
            <CloseIcon size={14} />
          </button>
        </div>
      )}

      {selectedPrescription ? (
        <PrescriptionDetailsPage
          key={selectedPrescription.prescriptionId}
          prescription={selectedPrescription}
          medicines={medicines}
          onBack={() => {
            setSelectedPrescriptionId(null)
            window.scrollTo({ top: 0, behavior: 'smooth' })
          }}
          onRespondPrescription={handleRespondRx}
        />
      ) : (
        <PrescriptionRequestsSection
          prescriptions={prescriptions}
          medicines={medicines}
          onViewDetails={(rxId) => {
            setSelectedPrescriptionId(rxId)
            window.scrollTo({ top: 0, behavior: 'smooth' })
          }}
        />
      )}
    </div>
  )
}
