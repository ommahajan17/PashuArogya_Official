import { useState } from 'react'

export interface ColumnChartDatum {
  key: string
  label: string
  shortLabel?: string
  primary: number
  secondary?: number
  footnote?: string
}

export interface VerticalColumnChartProps {
  data: readonly ColumnChartDatum[]
  primaryLabel: string
  secondaryLabel?: string
  primaryColor?: string
  secondaryColor?: string
  ariaLabel: string
}

export function VerticalColumnChart({
  data,
  primaryLabel,
  secondaryLabel,
  primaryColor = '#1b4332',
  secondaryColor = '#52b788',
  ariaLabel,
}: VerticalColumnChartProps) {
  const [hoveredKey, setHoveredKey] = useState<string | null>(null)

  const maxVal = Math.max(
    1,
    ...data.map((d) => Math.max(d.primary, d.secondary ?? 0))
  )

  const hoveredItem =
    hoveredKey !== null ? data.find((d) => d.key === hoveredKey) ?? null : null

  return (
    <div className="admin-vchart-wrap" role="region" aria-label={ariaLabel}>
      <div className="admin-vchart-columns">
        {data.map((item, idx) => {
          const primaryPct = Math.round((item.primary / maxVal) * 100)
          const secondaryPct =
            item.secondary !== undefined
              ? Math.round((item.secondary / maxVal) * 100)
              : 0
          const isHovered = hoveredKey === item.key

          return (
            <div
              key={item.key}
              className={`admin-vchart-col${isHovered ? ' is-hovered' : ''}`}
              onMouseEnter={() => setHoveredKey(item.key)}
              onMouseLeave={() => setHoveredKey(null)}
            >
              <span className="admin-vchart-top-val">
                {item.primary.toLocaleString()}
                {item.secondary !== undefined
                  ? ` / ${item.secondary.toLocaleString()}`
                  : ''}
              </span>

              <div className="admin-vchart-bars">
                <div
                  className="admin-vchart-bar"
                  style={{
                    height: `${Math.max(primaryPct, item.primary > 0 ? 10 : 0)}%`,
                    backgroundColor: primaryColor,
                    animationDelay: `${idx * 70}ms`,
                  }}
                  title={`${item.label} • ${primaryLabel}: ${item.primary.toLocaleString()}`}
                />
                {item.secondary !== undefined && (
                  <div
                    className="admin-vchart-bar"
                    style={{
                      height: `${Math.max(secondaryPct, item.secondary > 0 ? 10 : 0)}%`,
                      backgroundColor: secondaryColor,
                      animationDelay: `${idx * 70 + 40}ms`,
                    }}
                    title={`${item.label} • ${secondaryLabel ?? 'Secondary'}: ${item.secondary.toLocaleString()}`}
                  />
                )}
              </div>

              <span className="admin-vchart-label">
                {item.shortLabel ?? item.label}
              </span>
            </div>
          )
        })}
      </div>

      <div className="admin-vchart-footer">
        <div className="admin-vchart-legend">
          <span>
            <i style={{ backgroundColor: primaryColor }} aria-hidden="true" />
            {primaryLabel}
          </span>
          {secondaryLabel ? (
            <span>
              <i
                style={{ backgroundColor: secondaryColor }}
                aria-hidden="true"
              />
              {secondaryLabel}
            </span>
          ) : null}
        </div>

        <span className="admin-vchart-hover-info">
          {hoveredItem
            ? `${hoveredItem.label}: ${hoveredItem.primary.toLocaleString()} ${primaryLabel}${
                hoveredItem.secondary !== undefined && secondaryLabel
                  ? ` • ${hoveredItem.secondary.toLocaleString()} ${secondaryLabel}`
                  : ''
              }`
            : 'Hover a column for period breakdown'}
        </span>
      </div>
    </div>
  )
}

export interface HorizontalBarDatum {
  key: string
  label: string
  value: number
  secondaryText?: string
  color?: string
}

export interface HorizontalBarChartProps {
  items: readonly HorizontalBarDatum[]
  maxValue?: number
  onSelectItem?: (item: HorizontalBarDatum) => void
  ariaLabel: string
}

const DEFAULT_GREEN_SHADES = [
  '#1b4332',
  '#2d6a4f',
  '#40916c',
  '#52b788',
  '#74c69d',
]

export function HorizontalBarChart({
  items,
  maxValue,
  onSelectItem,
  ariaLabel,
}: HorizontalBarChartProps) {
  const [hoveredKey, setHoveredKey] = useState<string | null>(null)
  const resolvedMax = Math.max(
    1,
    maxValue ?? Math.max(...items.map((item) => item.value), 1)
  )

  return (
    <div className="admin-hbar-list" role="region" aria-label={ariaLabel}>
      {items.map((item, idx) => {
        const widthPct = Math.min(
          100,
          Math.round((item.value / resolvedMax) * 100)
        )
        const isHovered = hoveredKey === item.key
        const barColor =
          item.color ?? DEFAULT_GREEN_SHADES[idx % DEFAULT_GREEN_SHADES.length]

        return (
          <button
            key={item.key}
            type="button"
            className={`admin-hbar-row${isHovered ? ' is-hovered' : ''}`}
            style={{ cursor: onSelectItem ? 'pointer' : 'default' }}
            onMouseEnter={() => setHoveredKey(item.key)}
            onMouseLeave={() => setHoveredKey(null)}
            onClick={() => onSelectItem?.(item)}
          >
            <div className="admin-hbar-head">
              <span className="admin-hbar-label">{item.label}</span>
              <span className="admin-hbar-value">
                <strong>{item.value.toLocaleString()}</strong>
                {item.secondaryText ? (
                  <span className="admin-hbar-sub"> ({item.secondaryText})</span>
                ) : null}
              </span>
            </div>
            <div className="admin-hbar-track" aria-hidden="true">
              <div
                className="admin-hbar-fill"
                style={{
                  width: `${item.value > 0 ? Math.max(widthPct, 5) : 0}%`,
                  backgroundColor: barColor,
                  animationDelay: `${idx * 65}ms`,
                }}
              />
            </div>
          </button>
        )
      })}
    </div>
  )
}
