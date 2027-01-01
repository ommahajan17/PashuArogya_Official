import { useState } from 'react'
import type { DataConnectionStatus, DashboardSummary } from '../types/pharmacy'
import { ArrowRightIcon, BarChartIcon } from './icons/PharmacyIcons'

interface StockOverviewProps {
  summary: DashboardSummary
  connectionStatus: DataConnectionStatus
  onViewDetails: () => void
}

interface StockSegment {
  key: string
  label: string
  count: number | null
  color: string
}

export function StockOverview({
  summary,
  connectionStatus,
  onViewDetails,
}: StockOverviewProps) {
  const [hoveredKey, setHoveredKey] = useState<string | null>(null)

  const inStock = summary.inStockCount ?? 0
  const lowStock = summary.lowStockCount ?? 0
  const outOfStock = summary.outOfStockCount ?? 0
  const unknownStock = summary.unknownStockCount ?? 0

  const hasBackendCounts =
    (connectionStatus === 'ready' || connectionStatus === 'demo') &&
    summary.inStockCount !== null &&
    summary.lowStockCount !== null &&
    summary.outOfStockCount !== null

  const computedTotal = inStock + lowStock + outOfStock + unknownStock
  const hasChartData = hasBackendCounts && computedTotal > 0

  const allSegments: StockSegment[] = [
    { key: 'IN_STOCK', label: 'In Stock', count: hasBackendCounts ? inStock : null, color: '#1F8A4C' },
    { key: 'LOW_STOCK', label: 'Low Stock', count: hasBackendCounts ? lowStock : null, color: '#D97706' },
    { key: 'OUT_OF_STOCK', label: 'Out of Stock', count: hasBackendCounts ? outOfStock : null, color: '#DC2626' },
    { key: 'UNKNOWN', label: 'Unknown', count: hasBackendCounts ? unknownStock : null, color: '#64748B' },
  ]

  const segments =
    hasChartData && unknownStock === 0
      ? allSegments.filter((seg) => seg.key !== 'UNKNOWN')
      : allSegments

  const activeSegment =
    hoveredKey && hasChartData
      ? segments.find((seg) => seg.key === hoveredKey) ?? null
      : null

  const radius = 58
  const circumference = 2 * Math.PI * radius
  let cumulativeOffset = 0

  return (
    <section className="dash-card" aria-labelledby="stock-overview-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <BarChartIcon size={18} />
          </span>
          <h2 id="stock-overview-heading" className="dash-card-title">
            Stock Overview
          </h2>
        </div>

        <button type="button" className="dash-card-link" onClick={onViewDetails}>
          <span>View Details</span>
          <ArrowRightIcon size={14} />
        </button>
      </div>

      <div className="stock-overview-body">
        <div className="donut-wrapper donut-animated">
          <svg
            width="164"
            height="164"
            viewBox="0 0 164 164"
            role="img"
            aria-label={
              hasChartData
                ? `Stock distribution donut chart showing ${computedTotal} total medicines`
                : 'Stock distribution donut chart awaiting backend inventory data'
            }
          >
            <circle
              cx="82"
              cy="82"
              r={radius}
              fill="none"
              stroke="var(--pa-border)"
              strokeWidth="22"
            />
            {hasChartData &&
              segments.map((seg) => {
                const countVal = seg.count ?? 0
                if (countVal <= 0) return null
                const fraction = countVal / computedTotal
                const dashLength = fraction * circumference
                const dashOffset = -cumulativeOffset
                cumulativeOffset += dashLength
                const isHovered = hoveredKey === seg.key
                const isDimmed = hoveredKey !== null && !isHovered

                return (
                  <circle
                    key={seg.key}
                    cx="82"
                    cy="82"
                    r={radius}
                    fill="none"
                    stroke={seg.color}
                    strokeWidth={isHovered ? 26 : 22}
                    strokeDasharray={`${dashLength} ${circumference - dashLength}`}
                    strokeDashoffset={dashOffset}
                    transform="rotate(-90 82 82)"
                    opacity={isDimmed ? 0.35 : 1}
                    style={{
                      cursor: 'pointer',
                      transition: 'stroke-width 0.2s ease, opacity 0.2s ease, stroke-dasharray 0.55s ease',
                    }}
                    onMouseEnter={() => setHoveredKey(seg.key)}
                    onMouseLeave={() => setHoveredKey(null)}
                    onClick={onViewDetails}
                  />
                )
              })}
          </svg>

          <div className="donut-center">
            <span
              className="donut-center-value"
              style={activeSegment ? { color: activeSegment.color } : undefined}
            >
              {connectionStatus === 'loading'
                ? '…'
                : activeSegment
                  ? (activeSegment.count ?? 0).toLocaleString()
                  : hasBackendCounts
                    ? computedTotal.toLocaleString()
                    : '0'}
            </span>
            <span className="donut-center-label">
              {activeSegment
                ? activeSegment.label
                : hasChartData
                  ? 'Total'
                  : 'No Data'}
            </span>
          </div>
        </div>

        <div className="stock-legend">
          {segments.map((seg) => {
            const pct =
              hasChartData && seg.count !== null
                ? `${Math.round((seg.count / computedTotal) * 100)}%`
                : '—'
            const isHovered = hoveredKey === seg.key
            return (
              <button
                key={seg.key}
                type="button"
                className={`stock-legend-row stock-legend-interactive ${isHovered ? 'is-active' : ''}`}
                onMouseEnter={() => setHoveredKey(seg.key)}
                onMouseLeave={() => setHoveredKey(null)}
                onClick={onViewDetails}
              >
                <span className="stock-legend-left">
                  <span
                    className="stock-dot"
                    style={{ backgroundColor: seg.color }}
                    aria-hidden="true"
                  />
                  <span>{seg.label}</span>
                </span>
                <span className="stock-legend-right">
                  {seg.count === null ? '—' : seg.count.toLocaleString()}
                  <span className="stock-legend-pct">({pct})</span>
                </span>
              </button>
            )
          })}
        </div>
      </div>

      {!hasChartData && (
        <div className="stock-empty-note" role="status">
          {connectionStatus === 'loading'
            ? 'Loading authoritative inventory distribution…'
            : connectionStatus === 'ready'
              ? 'No medicines listed yet. Add medicines to see real stock distribution.'
              : 'Backend inventory service unavailable. Live stock chart will render once connected.'}
        </div>
      )}
    </section>
  )
}
