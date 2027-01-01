import { useState } from 'react'

export interface DonutSegmentItem {
  key: string
  label: string
  value: number
  color: string
  meta?: string
}

export interface AnimatedDonutChartProps {
  segments: readonly DonutSegmentItem[]
  centerLabel?: string
  ariaLabel: string
  onSelectSegment?: (segment: DonutSegmentItem) => void
}

export function AnimatedDonutChart({
  segments,
  centerLabel = 'Total',
  ariaLabel,
  onSelectSegment,
}: AnimatedDonutChartProps) {
  const [hoveredKey, setHoveredKey] = useState<string | null>(null)

  const total = segments.reduce((sum, item) => sum + item.value, 0)
  const activeSegment =
    hoveredKey !== null
      ? segments.find((seg) => seg.key === hoveredKey) ?? null
      : null

  const radius = 56
  const circumference = 2 * Math.PI * radius
  let cumulativeOffset = 0

  return (
    <div className="admin-donut-layout">
      <div className="admin-donut-stage">
        <svg
          width="164"
          height="164"
          viewBox="0 0 164 164"
          role="img"
          aria-label={ariaLabel}
        >
          <circle
            cx="82"
            cy="82"
            r={radius}
            fill="none"
            stroke="var(--pa-border)"
            strokeWidth="22"
          />
          {total > 0 &&
            segments.map((seg) => {
              if (seg.value <= 0) return null
              const fraction = seg.value / total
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
                    cursor: onSelectSegment ? 'pointer' : 'default',
                    transition:
                      'stroke-width 0.2s ease, opacity 0.2s ease, stroke-dasharray 0.5s ease',
                  }}
                  onMouseEnter={() => setHoveredKey(seg.key)}
                  onMouseLeave={() => setHoveredKey(null)}
                  onClick={() => onSelectSegment?.(seg)}
                />
              )
            })}
        </svg>

        <div className="admin-donut-center">
          <span
            className="admin-donut-center-value"
            style={activeSegment ? { color: activeSegment.color } : undefined}
          >
            {activeSegment
              ? activeSegment.value.toLocaleString()
              : total.toLocaleString()}
          </span>
          <span className="admin-donut-center-label">
            {activeSegment ? activeSegment.label : centerLabel}
          </span>
        </div>
      </div>

      <div className="admin-donut-legend">
        {segments.map((seg) => {
          const pct = total > 0 ? Math.round((seg.value / total) * 100) : 0
          const isHovered = hoveredKey === seg.key
          return (
            <button
              key={seg.key}
              type="button"
              className={`admin-donut-legend-row${isHovered ? ' is-hovered' : ''}`}
              onMouseEnter={() => setHoveredKey(seg.key)}
              onMouseLeave={() => setHoveredKey(null)}
              onClick={() => onSelectSegment?.(seg)}
            >
              <span className="admin-donut-legend-left">
                <i
                  className="admin-donut-dot"
                  style={{ backgroundColor: seg.color }}
                  aria-hidden="true"
                />
                <span className="admin-donut-legend-label">{seg.label}</span>
              </span>
              <span className="admin-donut-legend-right">
                <strong>{seg.value.toLocaleString()}</strong>
                <span className="admin-donut-legend-pct">({pct}%)</span>
              </span>
            </button>
          )
        })}
      </div>
    </div>
  )
}
