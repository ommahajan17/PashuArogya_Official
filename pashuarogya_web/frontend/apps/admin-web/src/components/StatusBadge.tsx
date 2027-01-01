export type StatusBadgeVariant =
  | 'success'
  | 'warning'
  | 'danger'
  | 'info'
  | 'neutral'

export interface StatusBadgeProps {
  label: string
  variant?: StatusBadgeVariant
}

export function StatusBadge({
  label,
  variant = 'neutral',
}: StatusBadgeProps) {
  return (
    <span className={`status-badge status-badge--${variant}`}>
      <span className="status-badge__dot" aria-hidden="true" />
      <span className="status-badge__label">{label}</span>
    </span>
  )
}

