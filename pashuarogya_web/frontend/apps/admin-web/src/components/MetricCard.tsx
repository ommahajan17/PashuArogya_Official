import type { ReactNode } from 'react'

export interface MetricCardProps {
  title: string
  value: string | number
  description?: string
  icon?: ReactNode
  trend?: string
  onClick?: () => void
  isActive?: boolean
}

export function MetricCard({
  title,
  value,
  icon,
  onClick,
  isActive = false,
}: MetricCardProps) {
  const content = (
    <div className="metric-card__main">
      {icon ? (
        <span className="metric-card__icon" aria-hidden="true">
          {icon}
        </span>
      ) : null}
      <div className="metric-card__text">
        <h2 className="metric-card__title">{title}</h2>
        <p className="metric-card__value">{value}</p>
      </div>
    </div>
  )

  if (onClick) {
    return (
      <button
        type="button"
        className={`metric-card metric-card--interactive${isActive ? ' is-active' : ''}`}
        onClick={onClick}
        aria-pressed={isActive}
      >
        {content}
      </button>
    )
  }

  return <article className="metric-card">{content}</article>
}
