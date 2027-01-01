import type { ReactNode } from 'react'

export interface EmptyStateProps {
  title: string
  description?: string
  icon?: ReactNode
  actionLabel?: string
  onAction?: () => void
}

export function EmptyState({
  title,
  description,
  icon,
  actionLabel,
  onAction,
}: EmptyStateProps) {
  return (
    <div className="empty-state" role="status" aria-live="polite">
      {icon ? (
        <span className="empty-state__icon" aria-hidden="true">
          {icon}
        </span>
      ) : null}

      <div className="empty-state__content">
        <h2 className="empty-state__title">{title}</h2>
        {description ? (
          <p className="empty-state__description">{description}</p>
        ) : null}
      </div>

      {actionLabel && onAction ? (
        <div className="empty-state__actions">
          <button
            type="button"
            className="btn btn-secondary"
            onClick={onAction}
          >
            {actionLabel}
          </button>
        </div>
      ) : null}
    </div>
  )
}

