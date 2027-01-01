import { useMemo, useState } from 'react'
import type {
  DataConnectionStatus,
  PharmacyNotification,
  PharmacyRoute,
} from '../../types/pharmacy'
import {
  AlertTriangleIcon,
  CheckCircleIcon,
  CloseIcon,
} from '../icons/PharmacyIcons'
import {
  NotificationFilters,
  type NotificationCategoryFilter,
} from './NotificationFilters'
import { NotificationList } from './NotificationList'
import {
  NotificationSummary,
  type NotificationReadFilter,
} from './NotificationSummary'

interface NotificationsViewProps {
  notifications: PharmacyNotification[]
  connectionStatus: DataConnectionStatus
  errorMessage?: string | null
  onRefresh?: () => void
  onMarkAsRead: (notificationId: string) => { ok: boolean; message: string }
  onNavigate?: (route: PharmacyRoute) => void
  actionFeedback?: { type: 'success' | 'error'; message: string } | null
  onDismissFeedback?: () => void
}

export function NotificationsView({
  notifications,
  connectionStatus,
  errorMessage = null,
  onRefresh,
  onMarkAsRead,
  onNavigate,
  actionFeedback = null,
  onDismissFeedback,
}: NotificationsViewProps) {
  const [readFilter, setReadFilter] = useState<NotificationReadFilter>('ALL')
  const [categoryFilter, setCategoryFilter] =
    useState<NotificationCategoryFilter>('ALL')
  const [searchQuery, setSearchQuery] = useState('')
  const [localFeedback, setLocalFeedback] = useState<{
    type: 'success' | 'error'
    message: string
  } | null>(null)

  const counts = useMemo(() => {
    const all = notifications.length
    const unread = notifications.filter((n) => !n.read).length
    const read = notifications.filter((n) => n.read).length
    return { all, unread, read }
  }, [notifications])

  const filteredNotifications = useMemo(() => {
    const q = searchQuery.trim().toLowerCase()
    return notifications.filter((note) => {
      const matchesRead =
        readFilter === 'ALL' ||
        (readFilter === 'UNREAD' && !note.read) ||
        (readFilter === 'READ' && note.read)

      const matchesCategory =
        categoryFilter === 'ALL' || note.category === categoryFilter

      const matchesSearch =
        !q ||
        note.title.toLowerCase().includes(q) ||
        note.message.toLowerCase().includes(q)

      return matchesRead && matchesCategory && matchesSearch
    })
  }, [notifications, readFilter, categoryFilter, searchQuery])

  const hasActiveFilters =
    readFilter !== 'ALL' ||
    categoryFilter !== 'ALL' ||
    searchQuery.trim().length > 0

  function handleResetFilters() {
    setReadFilter('ALL')
    setCategoryFilter('ALL')
    setSearchQuery('')
  }

  function handleMarkSingle(id: string) {
    const res = onMarkAsRead(id)
    setLocalFeedback({
      type: res.ok ? 'success' : 'error',
      message: res.message,
    })
  }

  const displayedFeedback = actionFeedback ?? localFeedback

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {displayedFeedback && (
        <div
          className={`toast-feedback ${
            displayedFeedback.type === 'error' ? 'toast-feedback--error' : ''
          }`}
          role={displayedFeedback.type === 'error' ? 'alert' : 'status'}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            {displayedFeedback.type === 'error' ? (
              <AlertTriangleIcon size={18} />
            ) : (
              <CheckCircleIcon size={18} />
            )}
            <span>{displayedFeedback.message}</span>
          </div>
          <button
            type="button"
            onClick={() => {
              setLocalFeedback(null)
              onDismissFeedback?.()
            }}
            aria-label="Dismiss notification feedback"
            style={{ color: 'inherit', padding: '2px 6px', borderRadius: '4px' }}
          >
            <CloseIcon size={14} />
          </button>
        </div>
      )}

      {/* Compact Summary Cards */}
      <NotificationSummary
        notifications={notifications}
        isLoading={connectionStatus === 'loading'}
      />

      {/* Filter & Search Toolbar */}
      <NotificationFilters
        readFilter={readFilter}
        onReadFilterChange={setReadFilter}
        categoryFilter={categoryFilter}
        onCategoryFilterChange={setCategoryFilter}
        searchQuery={searchQuery}
        onSearchChange={setSearchQuery}
        counts={counts}
        filteredCount={filteredNotifications.length}
        hasActiveFilters={hasActiveFilters}
        onClearFilters={handleResetFilters}
      />

      {/* Notification List */}
      <NotificationList
        notifications={filteredNotifications}
        totalCount={notifications.length}
        unreadCount={counts.unread}
        readFilter={readFilter}
        connectionStatus={connectionStatus}
        errorMessage={errorMessage}
        hasActiveFilters={hasActiveFilters}
        onResetFilters={handleResetFilters}
        onShowAll={() => setReadFilter('ALL')}
        onRetry={onRefresh}
        onMarkAsRead={handleMarkSingle}
        onNavigate={onNavigate}
      />
    </div>
  )
}

