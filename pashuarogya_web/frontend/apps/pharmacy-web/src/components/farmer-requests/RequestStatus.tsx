import type { AvailabilityStatus, InquiryStatus, MedicineRecord } from '../../types/pharmacy'
import { AvailabilityChip, InquiryStatusChip } from '../StatusChip'

interface RequestStatusBadgeProps {
  status?: InquiryStatus
}

export function RequestStatusBadge({ status }: RequestStatusBadgeProps) {
  if (!status) {
    return (
      <span className="status-chip status-chip--unknown">
        <span aria-hidden="true" style={{ fontWeight: 800, lineHeight: 1 }}>
          ?
        </span>
        <span>Unknown</span>
      </span>
    )
  }

  return <InquiryStatusChip status={status} />
}

const AVAILABILITY_LABEL_MAP: Record<AvailabilityStatus, string> = {
  IN_STOCK: 'Available in pharmacy inventory',
  LOW_STOCK: 'Low stock in pharmacy inventory',
  OUT_OF_STOCK: 'Currently unavailable in inventory',
  UNKNOWN: 'Unknown / needs physical confirmation',
}

interface InventoryAvailabilityMatchProps {
  matchedMedicine?: MedicineRecord
}

export function InventoryAvailabilityMatch({
  matchedMedicine,
}: InventoryAvailabilityMatchProps) {
  if (!matchedMedicine) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: '4px' }}>
        <span className="status-chip status-chip--unknown" style={{ alignSelf: 'flex-start' }}>
          <span>Not in Active Catalogue</span>
        </span>
        <span style={{ fontSize: '0.78rem', color: 'var(--pa-text-secondary)' }}>
          No matching active medicine listing found in current inventory records.
        </span>
      </div>
    )
  }

  if (matchedMedicine.isArchived) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: '4px' }}>
        <span className="status-chip status-chip--unknown" style={{ alignSelf: 'flex-start' }}>
          <span>Archived Listing</span>
        </span>
        <span style={{ fontSize: '0.78rem', color: 'var(--pa-text-secondary)' }}>
          This medicine is currently archived from the active pharmacy catalogue.
        </span>
      </div>
    )
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '6px' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
        <AvailabilityChip status={matchedMedicine.availabilityStatus} />
        <span style={{ fontSize: '0.78rem', color: 'var(--pa-text-secondary)', fontWeight: 500 }}>
          {AVAILABILITY_LABEL_MAP[matchedMedicine.availabilityStatus]}
        </span>
      </div>
      <span style={{ fontSize: '0.75rem', color: 'var(--pa-text-muted)' }}>
        {matchedMedicine.genericName} • {matchedMedicine.category} ({matchedMedicine.form}
        {matchedMedicine.strength ? ` • ${matchedMedicine.strength}` : ''}) • Updated {matchedMedicine.lastUpdated}
      </span>
    </div>
  )
}

