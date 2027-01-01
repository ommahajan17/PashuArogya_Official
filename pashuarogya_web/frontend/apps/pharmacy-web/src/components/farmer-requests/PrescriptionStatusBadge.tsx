import type { PrescriptionStatus } from '../../types/pharmacy'

interface PrescriptionStatusBadgeProps {
  status: PrescriptionStatus
}

const PRESCRIPTION_STATUS_META: Record<
  PrescriptionStatus,
  { label: string; className: string; dotColor: string }
> = {
  PENDING_REVIEW: {
    label: 'Pending',
    className: 'rx-chip--pending',
    dotColor: '#b45309',
  },
  ACCEPTED: {
    label: 'Responded',
    className: 'rx-chip--ready',
    dotColor: '#1d4ed8',
  },
  PARTIALLY_AVAILABLE: {
    label: 'Responded',
    className: 'rx-chip--ready',
    dotColor: '#1d4ed8',
  },
  READY_FOR_PICKUP: {
    label: 'Responded',
    className: 'rx-chip--ready',
    dotColor: '#1d4ed8',
  },
  DISPENSED: {
    label: 'Resolved',
    className: 'rx-chip--dispensed',
    dotColor: '#15803d',
  },
  REJECTED: {
    label: 'Not Available',
    className: 'rx-chip--rejected',
    dotColor: '#b91c1c',
  },
}

export function PrescriptionStatusBadge({ status }: PrescriptionStatusBadgeProps) {
  const meta = PRESCRIPTION_STATUS_META[status]
  return (
    <span className={`status-chip ${meta.className}`}>
      <span
        aria-hidden="true"
        style={{
          width: 7,
          height: 7,
          borderRadius: '50%',
          backgroundColor: meta.dotColor,
          flexShrink: 0,
        }}
      />
      <span>{meta.label}</span>
    </span>
  )
}
