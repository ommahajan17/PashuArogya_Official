import type { ReactNode } from 'react'
import type { TrendMetric } from '../types/pharmacy'

export type StatCardTone = 'total' | 'instock' | 'lowstock' | 'inquiry' | 'outstock'

interface StatCardProps {
  title: string
  value: number | string | null
  description?: string
  tone: StatCardTone
  icon: ReactNode
  watermark?: ReactNode
  trend?: TrendMetric
  isLoading?: boolean
}

export function StatCard({
  title,
  value,
  tone,
  icon,
  isLoading = false,
}: StatCardProps) {
  const displayValue = isLoading
    ? '…'
    : value === null
      ? '—'
      : typeof value === 'number'
        ? value.toLocaleString()
        : value

  return (
    <article className={`kpi-card kpi-card--${tone}`}>
      <div className="kpi-card-top">
        <div className="kpi-card-main">
          <div className="kpi-icon-box" aria-hidden="true">
            {icon}
          </div>
          <div className="kpi-text-group">
            <h2 className="kpi-title">{title}</h2>
            <div
              className="kpi-value"
              aria-label={`${title}: ${value === null ? 'unavailable' : value}`}
            >
              {displayValue}
            </div>
          </div>
        </div>
      </div>
    </article>
  )
}
