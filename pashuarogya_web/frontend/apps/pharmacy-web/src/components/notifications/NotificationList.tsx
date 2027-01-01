import type {
  DataConnectionStatus,
  PharmacyNotification,
  PharmacyRoute,
} from '../../types/pharmacy'
import {
  AlertTriangleIcon,
  BellIcon,
  CheckCircleIcon,
  FilterIcon,
  RefreshIcon,
} from '../icons/PharmacyIcons'
import { NotificationItem } from './NotificationItem'
import type { NotificationReadFilter } from './NotificationSummary'

interface NotificationListProps {
  notifications: PharmacyNotification[]
  totalCount: number
  unreadCount: number
  readFilter: NotificationReadFilter
  connectionStatus: DataConnectionStatus
  errorMessage: string | null
  hasActiveFilters: boolean
  onResetFilters: () => void
  onShowAll: () => void
  onRetry?: () => void
  onMarkAsRead: (notificationId: string) => void
  onNavigate?: (route: PharmacyRoute) => void
}

export function NotificationList({
  notifications,
  totalCount,
  unreadCount,
  readFilter,
  connectionStatus,
  errorMessage,
  hasActiveFilters,
  onResetFilters,
  onShowAll,
  onRetry,
  onMarkAsRead,
  onNavigate,
}: NotificationListProps) {
  const isLoading = connectionStatus === 'loading'
  const isError =
    (connectionStatus === 'error' || connectionStatus === 'backend_unavailable') &&
    totalCount === 0

  return (
    <section className="dash-card" aria-labelledby="notifications-list-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <BellIcon size={18} />
          </span>
          <h2 id="notifications-list-heading" className="dash-card-title">
            Notification Feed
          </h2>
        </div>
        <span style={{ fontSize: '0.8rem', color: 'var(--pa-text-secondary)' }}>
          {unreadCount > 0 ? `${unreadCount} unread` : 'All caught up'}
        </span>
      </div>

      {isLoading ? (
        <div className="table-empty-state" role="status">
          <div className="table-empty-title">Loading notifications…</div>
          <div>Retrieving verification notices, inventory alerts, and farmer inquiry updates.</div>
        </div>
      ) : isError ? (
        <div className="table-empty-state" role="alert">
          <div
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
              width: 40,
              height: 40,
              borderRadius: '50%',
              backgroundColor: '#fee2e2',
              color: '#991b1b',
              marginBottom: '8px',
            }}
          >
            <AlertTriangleIcon size={20} />
          </div>
          <div className="table-empty-title">Unable to load notifications</div>
          <div style={{ maxWidth: '460px', margin: '4px auto 0' }}>
            {errorMessage ||
              'Could not reach the pharmacy backend notification service. Verify connectivity and retry.'}
          </div>
          {onRetry && (
            <div style={{ marginTop: '14px' }}>
              <button type="button" className="btn-secondary" onClick={onRetry}>
                <RefreshIcon size={14} />
                <span>Retry</span>
              </button>
            </div>
          )}
        </div>
      ) : totalCount === 0 ? (
        <div className="table-empty-state">
          <div
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
              width: 42,
              height: 42,
              borderRadius: '50%',
              backgroundColor: 'var(--pa-surface-tint)',
              color: 'var(--pa-primary-ink)',
              marginBottom: '8px',
            }}
          >
            <BellIcon size={20} />
          </div>
          <div className="table-empty-title">No notifications yet</div>
          <div>
            Verification updates, inventory alerts, and farmer availability inquiry notices will appear here.
          </div>
        </div>
      ) : notifications.length === 0 && readFilter === 'UNREAD' && unreadCount === 0 ? (
        <div className="table-empty-state">
          <div
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
              width: 42,
              height: 42,
              borderRadius: '50%',
              backgroundColor: 'var(--status-instock-bg)',
              color: 'var(--status-instock-fg)',
              marginBottom: '8px',
            }}
          >
            <CheckCircleIcon size={20} />
          </div>
          <div className="table-empty-title">No unread notifications</div>
          <div>You have reviewed all current notifications for your pharmacy.</div>
          <div style={{ marginTop: '14px' }}>
            <button type="button" className="btn-secondary" onClick={onShowAll}>
              <span>View All Notifications</span>
            </button>
          </div>
        </div>
      ) : notifications.length === 0 ? (
        <div className="table-empty-state">
          <div className="table-empty-title">No notifications match your filters</div>
          <div style={{ marginTop: '4px' }}>
            Try adjusting your search keywords, category, or read-status filter.
          </div>
          {hasActiveFilters && (
            <div style={{ marginTop: '14px' }}>
              <button type="button" className="btn-secondary" onClick={onResetFilters}>
                <FilterIcon size={14} />
                <span>Clear All Filters</span>
              </button>
            </div>
          )}
        </div>
      ) : (
        <ul className="notification-list">
          {notifications.map((item) => (
            <NotificationItem
              key={item.id}
              notification={item}
              onMarkAsRead={onMarkAsRead}
              onNavigate={onNavigate}
            />
          ))}
        </ul>
      )}
    </section>
  )
}

