import type { InquiryStatus } from '../../types/pharmacy'
import { CalendarClockIcon, CloseIcon, RefreshIcon, SearchIcon } from '../icons/PharmacyIcons'
import { ThemedSelect } from '../ThemedSelect'

export type RequestSortOrder = 'newest' | 'oldest' | 'medicine_asc'
export type RequestDateRange = 'ALL' | 'TODAY' | 'LAST_7_DAYS' | 'LAST_30_DAYS'

export interface InquiryStatusCounts {
  ALL: number
  PENDING: number
  RESPONDED: number
  RESOLVED: number
}

interface RequestFiltersProps {
  searchQuery: string
  onSearchChange: (value: string) => void
  statusFilter: 'ALL' | InquiryStatus
  onStatusChange: (status: 'ALL' | InquiryStatus) => void
  statusCounts: InquiryStatusCounts
  dateRange: RequestDateRange
  onDateRangeChange: (range: RequestDateRange) => void
  sortOrder: RequestSortOrder
  onSortOrderChange: (sort: RequestSortOrder) => void
  hasDateSupport: boolean
  hasActiveFilters: boolean
  onClearFilters: () => void
  filteredCount: number
  totalCount: number
}

const STATUS_PILLS: Array<{
  value: 'ALL' | InquiryStatus
  label: string
  dotColor?: string
}> = [
  { value: 'ALL', label: 'All Requests' },
  { value: 'PENDING', label: 'Pending', dotColor: '#b45309' },
  { value: 'RESPONDED', label: 'Responded', dotColor: '#2563eb' },
  { value: 'RESOLVED', label: 'Resolved', dotColor: '#15803d' },
]

export function RequestFilters({
  searchQuery,
  onSearchChange,
  statusFilter,
  onStatusChange,
  statusCounts,
  dateRange,
  onDateRangeChange,
  sortOrder,
  onSortOrderChange,
  hasDateSupport,
  hasActiveFilters,
  onClearFilters,
  filteredCount,
  totalCount,
}: RequestFiltersProps) {
  return (
    <section
      className="medicines-toolbar-card"
      aria-label="Farmer Requests Search and Filter Controls"
    >
      {/* Row 1: Outside 1-Click Status Filter Tabs */}
      <div className="inquiry-status-filter-strip" role="tablist" aria-label="Filter inquiries by status">
        {STATUS_PILLS.map((pill) => {
          const isActive = statusFilter === pill.value
          const count = statusCounts[pill.value]
          return (
            <button
              key={pill.value}
              type="button"
              role="tab"
              aria-selected={isActive}
              className={`inquiry-status-tab ${isActive ? 'is-active' : ''}`}
              onClick={() => onStatusChange(pill.value)}
            >
              {pill.dotColor && (
                <span
                  aria-hidden="true"
                  style={{
                    width: '8px',
                    height: '8px',
                    borderRadius: '999px',
                    backgroundColor: pill.dotColor,
                    flexShrink: 0,
                  }}
                />
              )}
              <span>{pill.label}</span>
              <span className="catalogue-tab-badge">{count}</span>
            </button>
          )
        })}
      </div>

      {/* Row 2: Search, Date Range, and Sort Controls */}
      <div className="medicines-toolbar-row">
        <div className="medicines-filters-group">
          <div style={{ position: 'relative', flex: '1 1 250px', maxWidth: '400px' }}>
            <span
              style={{
                position: 'absolute',
                left: '12px',
                top: '50%',
                transform: 'translateY(-50%)',
                color: 'var(--pa-text-muted)',
                pointerEvents: 'none',
                display: 'flex',
              }}
            >
              <SearchIcon size={16} />
            </span>
            <input
              type="text"
              autoComplete="off"
              className="form-input"
              placeholder="Search by farmer name, village, medicine, or #INQ..."
              value={searchQuery}
              onChange={(e) => onSearchChange(e.target.value)}
              style={{
                width: '100%',
                paddingLeft: '36px',
                paddingRight: searchQuery ? '32px' : '12px',
                height: '38px',
                fontSize: '0.86rem',
              }}
              aria-label="Search farmer requests"
            />
            {searchQuery && (
              <button
                type="button"
                onClick={() => onSearchChange('')}
                aria-label="Clear search query"
                style={{
                  position: 'absolute',
                  right: '8px',
                  top: '50%',
                  transform: 'translateY(-50%)',
                  color: 'var(--pa-text-muted)',
                  padding: '4px',
                  display: 'flex',
                }}
              >
                <CloseIcon size={14} />
              </button>
            )}
          </div>

          {hasDateSupport && (
            <div style={{ minWidth: '155px' }}>
              <ThemedSelect<RequestDateRange>
                ariaLabel="Filter requests by date"
                height={38}
                value={dateRange}
                onChange={onDateRangeChange}
                leadingIcon={<CalendarClockIcon size={14} />}
                options={[
                  { value: 'ALL', label: 'All Dates', icon: <CalendarClockIcon size={14} /> },
                  { value: 'TODAY', label: 'Today', icon: <CalendarClockIcon size={14} /> },
                  { value: 'LAST_7_DAYS', label: 'Last 7 Days', icon: <CalendarClockIcon size={14} /> },
                  { value: 'LAST_30_DAYS', label: 'Last 30 Days', icon: <CalendarClockIcon size={14} /> },
                ]}
              />
            </div>
          )}

          <div style={{ minWidth: '160px' }}>
            <ThemedSelect<RequestSortOrder>
              ariaLabel="Sort farmer requests"
              height={38}
              value={sortOrder}
              onChange={onSortOrderChange}
              options={[
                { value: 'newest', label: 'Newest First' },
                { value: 'oldest', label: 'Oldest First' },
                { value: 'medicine_asc', label: 'Medicine (A → Z)' },
              ]}
            />
          </div>

          {hasActiveFilters && (
            <button
              type="button"
              className="btn-secondary"
              onClick={onClearFilters}
              style={{ height: '38px', padding: '0 12px', fontSize: '0.82rem' }}
              title="Clear all filters"
            >
              <RefreshIcon size={13} />
              <span>Clear Filters</span>
            </button>
          )}
        </div>
      </div>

      {/* Results Summary Sub-bar */}
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          flexWrap: 'wrap',
          gap: '8px',
          fontSize: '0.82rem',
          fontWeight: 500,
          color: 'var(--pa-text-secondary)',
          paddingTop: '8px',
          borderTop: '1px solid #edf3ee',
        }}
      >
        <span>
          Showing <strong>{filteredCount}</strong> of <strong>{totalCount}</strong>{' '}
          {totalCount === 1 ? 'request' : 'requests'} • Click any card to reply with medicine availability
        </span>
        {hasActiveFilters && (
          <span style={{ color: 'var(--pa-primary-ink)', fontWeight: 700 }}>Filtered view active</span>
        )}
      </div>
    </section>
  )
}
