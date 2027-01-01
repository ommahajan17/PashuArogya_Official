import type { AvailabilityStatus, InquiryStatus } from '../types/pharmacy'

interface AvailabilityChipProps {
  status: AvailabilityStatus
}

const AVAILABILITY_META: Record<
  AvailabilityStatus,
  { label: string; className: string; dotColor: string; symbol: string }
> = {
  IN_STOCK: {
    label: 'In Stock',
    className: 'status-chip status-chip--instock',
    dotColor: '#1f8a4c',
    symbol: '✓',
  },
  LOW_STOCK: {
    label: 'Low Stock',
    className: 'status-chip status-chip--lowstock',
    dotColor: '#d97706',
    symbol: '!',
  },
  OUT_OF_STOCK: {
    label: 'Out of Stock',
    className: 'status-chip status-chip--outstock',
    dotColor: '#dc2626',
    symbol: '×',
  },
  UNKNOWN: {
    label: 'Unknown',
    className: 'status-chip status-chip--unknown',
    dotColor: '#64748b',
    symbol: '?',
  },
}

export function AvailabilityChip({ status }: AvailabilityChipProps) {
  const meta = AVAILABILITY_META[status]
  return (
    <span className={meta.className}>
      <span aria-hidden="true" style={{ fontWeight: 800, lineHeight: 1 }}>
        {meta.symbol}
      </span>
      <span>{meta.label}</span>
    </span>
  )
}

interface InquiryChipProps {
  status: InquiryStatus
}

const INQUIRY_META: Record<InquiryStatus, { label: string; className: string; symbol: string }> = {
  PENDING: {
    label: 'Pending',
    className: 'status-chip status-chip--lowstock',
    symbol: '•',
  },
  RESPONDED: {
    label: 'Responded',
    className: 'status-chip status-chip--responded',
    symbol: '→',
  },
  RESOLVED: {
    label: 'Resolved',
    className: 'status-chip status-chip--instock',
    symbol: '✓',
  },
}

export function InquiryStatusChip({ status }: InquiryChipProps) {
  const meta = INQUIRY_META[status]
  return (
    <span className={meta.className}>
      <span aria-hidden="true" style={{ fontWeight: 800, lineHeight: 1 }}>
        {meta.symbol}
      </span>
      <span>{meta.label}</span>
    </span>
  )
}

