import type { PharmacyNotification } from '../../types/pharmacy'
import { BellIcon, CloseIcon, RefreshIcon, SearchIcon, TagIcon } from '../icons/PharmacyIcons'
import { ThemedSelect } from '../ThemedSelect'
import type { NotificationReadFilter } from './NotificationSummary'

export type NotificationCategoryFilter = 'ALL' | PharmacyNotification['category']

interface NotificationFiltersProps {
  readFilter: NotificationReadFilter
  onReadFilterChange: (filter: NotificationReadFilter) => void
  categoryFilter: NotificationCategoryFilter
  onCategoryFilterChange: (category: NotificationCategoryFilter) => void
  searchQuery: string
  onSearchChange: (value: string) => void
  counts: { all: number; unread: number; read: number }
  filteredCount: number
  hasActiveFilters: boolean
  onClearFilters: () => void
}

export function NotificationFilters({
  readFilter,
  onReadFilterChange,
  categoryFilter,
  onCategoryFilterChange,
  searchQuery,
  onSearchChange,
  counts,
  filteredCount,
  hasActiveFilters,
  onClearFilters,
}: NotificationFiltersProps) {
  return (
    <section
      className="medicines-toolbar-card"
      aria-label="Notification Filter Controls"
    >
      <div className="medicines-toolbar-row">
        {/* All / Unread / Read Segmented Tabs */}
        <div className="catalogue-tabs" role="tablist" aria-label="Notification status filter">
          <button
            type="button"
            role="tab"
            aria-selected={readFilter === 'ALL'}
            className={`catalogue-tab-btn ${readFilter === 'ALL' ? 'is-active' : ''}`}
            onClick={() => onReadFilterChange('ALL')}
          >
            <span>All</span>
            <span className="catalogue-tab-badge">{counts.all}</span>
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={readFilter === 'UNREAD'}
            className={`catalogue-tab-btn ${readFilter === 'UNREAD' ? 'is-active' : ''}`}
            onClick={() => onReadFilterChange('UNREAD')}
          >
            <span>Unread</span>
            <span className="catalogue-tab-badge">{counts.unread}</span>
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={readFilter === 'READ'}
            className={`catalogue-tab-btn ${readFilter === 'READ' ? 'is-active' : ''}`}
            onClick={() => onReadFilterChange('READ')}
          >
            <span>Read</span>
            <span className="catalogue-tab-badge">{counts.read}</span>
          </button>
        </div>

        <div className="medicines-filters-group" style={{ justifyContent: 'flex-end' }}>
          {/* Search Field */}
          <div style={{ position: 'relative', flex: '1 1 220px', maxWidth: '340px' }}>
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
              className="form-input"
              placeholder="Search notifications by title or message..."
              value={searchQuery}
              onChange={(e) => onSearchChange(e.target.value)}
              style={{
                width: '100%',
                paddingLeft: '36px',
                paddingRight: searchQuery ? '32px' : '12px',
                height: '38px',
                fontSize: '0.86rem',
              }}
              aria-label="Search notifications by title or description"
            />
            {searchQuery && (
              <button
                type="button"
                onClick={() => onSearchChange('')}
                aria-label="Clear notification search"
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

          {/* Category Filter */}
          <div style={{ minWidth: '175px' }}>
            <ThemedSelect<NotificationCategoryFilter>
              ariaLabel="Filter notifications by category"
              height={38}
              value={categoryFilter}
              onChange={onCategoryFilterChange}
              options={[
                { value: 'ALL', label: 'All Categories', icon: <BellIcon size={14} /> },
                { value: 'inquiry', label: 'Farmer Requests', icon: <TagIcon size={14} /> },
                { value: 'inventory', label: 'Inventory & Stock', icon: <TagIcon size={14} /> },
                { value: 'verification', label: 'Verification', icon: <TagIcon size={14} /> },
                { value: 'system', label: 'System Alerts', icon: <TagIcon size={14} /> },
              ]}
            />
          </div>

          {hasActiveFilters && (
            <button
              type="button"
              className="btn-secondary"
              onClick={onClearFilters}
              style={{ height: '38px', padding: '0 12px', fontSize: '0.82rem' }}
            >
              <RefreshIcon size={13} />
              <span>Reset</span>
            </button>
          )}
        </div>
      </div>

      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          flexWrap: 'wrap',
          gap: '8px',
          fontSize: '0.8rem',
          color: 'var(--pa-text-secondary)',
          paddingTop: '6px',
          borderTop: '1px solid var(--pa-border-subtle)',
        }}
      >
        <span>
          Showing <strong>{filteredCount}</strong> of <strong>{counts.all}</strong>{' '}
          {counts.all === 1 ? 'notification' : 'notifications'}
        </span>
        {hasActiveFilters && (
          <span style={{ color: 'var(--pa-secondary-ink)', fontWeight: 600 }}>Filtered view active</span>
        )}
      </div>
    </section>
  )
}

