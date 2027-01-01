import { useMemo, useState } from 'react'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { MetricCard } from '../../components/MetricCard'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import { NotificationDetailsModal } from './NotificationDetailsModal'
import {
  type AdminNotificationRecord,
  getNotificationCategoryBadgeVariant,
  getNotificationStatusBadgeVariant,
  NOTIFICATION_RECIPIENT_TYPE_OPTIONS,
  NOTIFICATION_STATUS_OPTIONS,
  NOTIFICATION_TYPE_OPTIONS,
  type NotificationChannelType,
  type NotificationDeliveryStatus,
  type NotificationRecipientType,
  SAMPLE_NOTIFICATIONS_DATA,
} from './notificationsData'

const PAGE_SIZE = 6

export function NotificationsPage() {
  const [notifications, setNotifications] = useState<
    readonly AdminNotificationRecord[]
  >(SAMPLE_NOTIFICATIONS_DATA)
  const [searchQuery, setSearchQuery] = useState('')
  const [typeFilter, setTypeFilter] = useState<NotificationChannelType | 'All'>(
    'All'
  )
  const [statusFilter, setStatusFilter] = useState<
    NotificationDeliveryStatus | 'All'
  >('All')
  const [recipientTypeFilter, setRecipientTypeFilter] = useState<
    NotificationRecipientType | 'All'
  >('All')
  const [currentPage, setCurrentPage] = useState(1)
  const [selectedNotificationId, setSelectedNotificationId] = useState<
    string | null
  >(null)

  const summaryCounts = useMemo(() => {
    const total = notifications.length
    const delivered = notifications.filter(
      (item) => item.deliveryStatus === 'Delivered'
    ).length
    const pending = notifications.filter(
      (item) => item.deliveryStatus === 'Pending'
    ).length
    const failed = notifications.filter(
      (item) => item.deliveryStatus === 'Failed'
    ).length

    return { total, delivered, pending, failed }
  }, [notifications])

  const filteredNotifications = useMemo(() => {
    const normalizedQuery = searchQuery.trim().toLowerCase()

    return notifications.filter((item) => {
      const matchesType =
        typeFilter === 'All' || item.notificationType === typeFilter
      const matchesStatus =
        statusFilter === 'All' || item.deliveryStatus === statusFilter
      const matchesRecipientType =
        recipientTypeFilter === 'All' ||
        item.recipientType === recipientTypeFilter

      if (!matchesType || !matchesStatus || !matchesRecipientType) {
        return false
      }

      if (!normalizedQuery) {
        return true
      }

      return (
        item.id.toLowerCase().includes(normalizedQuery) ||
        item.title.toLowerCase().includes(normalizedQuery) ||
        item.recipientName.toLowerCase().includes(normalizedQuery) ||
        item.category.toLowerCase().includes(normalizedQuery) ||
        item.recipientType.toLowerCase().includes(normalizedQuery)
      )
    })
  }, [
    notifications,
    searchQuery,
    typeFilter,
    statusFilter,
    recipientTypeFilter,
  ])

  const totalPages = Math.max(
    1,
    Math.ceil(filteredNotifications.length / PAGE_SIZE)
  )
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedNotifications = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredNotifications.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredNotifications, safeCurrentPage])

  const hasActiveFilters =
    searchQuery.trim().length > 0 ||
    typeFilter !== 'All' ||
    statusFilter !== 'All' ||
    recipientTypeFilter !== 'All'

  function handleClearFilters() {
    setSearchQuery('')
    setTypeFilter('All')
    setStatusFilter('All')
    setRecipientTypeFilter('All')
    setCurrentPage(1)
  }

  const notificationColumns: readonly DataTableColumn<AdminNotificationRecord>[] =
    useMemo(
      () => [
        {
          key: 'notificationTitle',
          header: 'Notification',
          render: (row) => (
            <div className="users-table-cell-user__meta">
              <span className="data-table__primary-text">{row.title}</span>
              <span className="users-table-cell-user__id">
                {row.id} · {row.notificationType}
              </span>
            </div>
          ),
        },
        {
          key: 'category',
          header: 'Category',
          render: (row) => (
            <StatusBadge
              label={row.category}
              variant={getNotificationCategoryBadgeVariant(row.category)}
            />
          ),
        },
        {
          key: 'recipient',
          header: 'Recipient',
          render: (row) => (
            <div className="users-table-cell-user__meta">
              <span className="data-table__primary-text">{row.recipientName}</span>
              <span className="users-table-cell-user__id">{row.recipientType}</span>
            </div>
          ),
        },
        {
          key: 'sentDate',
          header: 'Sent',
          render: (row) => (
            <span className="data-table__mono-text">{row.sentDate}</span>
          ),
        },
        {
          key: 'deliveryStatus',
          header: 'Status',
          render: (row) => (
            <StatusBadge
              label={row.deliveryStatus}
              variant={getNotificationStatusBadgeVariant(row.deliveryStatus)}
            />
          ),
        },
        {
          key: 'actions',
          header: 'Details',
          align: 'right',
          render: (row) => (
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              onClick={(event) => {
                event.stopPropagation()
                setSelectedNotificationId(row.id)
              }}
              aria-label={`View log for notification ${row.id}`}
            >
              View
            </button>
          ),
        },
      ],
      []
    )

  const selectedNotification = useMemo(
    () =>
      notifications.find((item) => item.id === selectedNotificationId) ?? null,
    [notifications, selectedNotificationId]
  )

  function handleResendNotification(id: string) {
    const todayLabel = new Date().toLocaleDateString('en-GB', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
    })
    setNotifications((prev) =>
      prev.map((item) =>
        item.id === id
          ? {
              ...item,
              deliveryStatus: 'Delivered',
              sentDate: todayLabel,
              deliveryInformation: `Resent and marked Delivered on ${todayLabel}.`,
              failureReason: 'None',
            }
          : item
      )
    )
  }

  if (selectedNotification) {
    return (
      <NotificationDetailsModal
        notification={selectedNotification}
        onClose={() => setSelectedNotificationId(null)}
        onResend={handleResendNotification}
      />
    )
  }

  const showingFrom =
    filteredNotifications.length === 0
      ? 0
      : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const showingTo = Math.min(
    safeCurrentPage * PAGE_SIZE,
    filteredNotifications.length
  )

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Notifications"
        description="View platform alerts and notification delivery logs."
      />

      <section className="metric-card-grid" aria-label="Notification Delivery Overview">
        <MetricCard
          title="Total"
          value={summaryCounts.total.toLocaleString()}
          isActive={statusFilter === 'All'}
          onClick={() => {
            setStatusFilter('All')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
              <path d="M13.73 21a2 2 0 0 1-3.46 0" />
            </svg>
          }
        />
        <MetricCard
          title="Delivered"
          value={summaryCounts.delivered.toLocaleString()}
          isActive={statusFilter === 'Delivered'}
          onClick={() => {
            setStatusFilter('Delivered')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" />
              <polyline points="22 4 12 14.01 9 11.01" />
            </svg>
          }
        />
        <MetricCard
          title="Pending"
          value={summaryCounts.pending.toLocaleString()}
          isActive={statusFilter === 'Pending'}
          onClick={() => {
            setStatusFilter('Pending')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <circle cx="12" cy="12" r="10" />
              <polyline points="12 6 12 12 16 14" />
            </svg>
          }
        />
        <MetricCard
          title="Failed"
          value={summaryCounts.failed.toLocaleString()}
          isActive={statusFilter === 'Failed'}
          onClick={() => {
            setStatusFilter('Failed')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <circle cx="12" cy="12" r="10" />
              <line x1="15" y1="9" x2="9" y2="15" />
              <line x1="9" y1="9" x2="15" y2="15" />
            </svg>
          }
        />
      </section>

      <div
        className="users-filters-bar"
        role="search"
        aria-label="Filter notification records"
      >
        <div className="form-field users-filters-bar__search">
          <label htmlFor="notifications-search-input" className="form-label">
            Search
          </label>
          <div className="users-search-input-wrapper">
            <span className="users-search-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            </span>
            <input
              id="notifications-search-input"
              type="search"
              className="form-input users-search-input"
              placeholder="Search notification, recipient, or ID..."
              value={searchQuery}
              onChange={(event) => {
                setSearchQuery(event.target.value)
                setCurrentPage(1)
              }}
            />
          </div>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="notifications-type-filter" className="form-label">
            Channel
          </label>
          <select
            id="notifications-type-filter"
            className="form-select"
            value={typeFilter}
            onChange={(event) => {
              setTypeFilter(event.target.value as NotificationChannelType | 'All')
              setCurrentPage(1)
            }}
          >
            <option value="All">All Channels</option>
            {NOTIFICATION_TYPE_OPTIONS.map((type) => (
              <option key={type} value={type}>
                {type}
              </option>
            ))}
          </select>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="notifications-status-filter" className="form-label">
            Status
          </label>
          <select
            id="notifications-status-filter"
            className="form-select"
            value={statusFilter}
            onChange={(event) => {
              setStatusFilter(
                event.target.value as NotificationDeliveryStatus | 'All'
              )
              setCurrentPage(1)
            }}
          >
            <option value="All">All Statuses</option>
            {NOTIFICATION_STATUS_OPTIONS.map((status) => (
              <option key={status} value={status}>
                {status}
              </option>
            ))}
          </select>
        </div>

        <div className="form-field users-filters-bar__select">
          <label
            htmlFor="notifications-recipient-filter"
            className="form-label"
          >
            Recipient
          </label>
          <select
            id="notifications-recipient-filter"
            className="form-select"
            value={recipientTypeFilter}
            onChange={(event) => {
              setRecipientTypeFilter(
                event.target.value as NotificationRecipientType | 'All'
              )
              setCurrentPage(1)
            }}
          >
            <option value="All">All Recipients</option>
            {NOTIFICATION_RECIPIENT_TYPE_OPTIONS.map((recipientType) => (
              <option key={recipientType} value={recipientType}>
                {recipientType}
              </option>
            ))}
          </select>
        </div>

        <div className="users-filters-bar__actions">
          <button
            type="button"
            className="btn btn-secondary"
            onClick={handleClearFilters}
            disabled={!hasActiveFilters}
          >
            Clear
          </button>
        </div>
      </div>

      <section
        className="dash-card"
        aria-labelledby="notifications-directory-heading"
      >
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
                <path d="M13.73 21a2 2 0 0 1-3.46 0" />
              </svg>
            </span>
            <h2
              id="notifications-directory-heading"
              className="dash-card-title"
            >
              Notification Logs
            </h2>
          </div>
          <StatusBadge
            label={`${filteredNotifications.length} of ${SAMPLE_NOTIFICATIONS_DATA.length}`}
            variant="info"
          />
        </div>

        {filteredNotifications.length > 0 ? (
          <>
            <DataTable
              columns={notificationColumns}
              data={paginatedNotifications}
              getRowKey={(row) => row.id}
              onRowClick={(row) => setSelectedNotificationId(row.id)}
              ariaLabel="Platform notifications log table"
            />

            <nav
              className="users-pagination"
              aria-label="Notifications pagination"
            >
              <p className="users-pagination__summary">
                Showing <strong>{showingFrom}</strong>–<strong>{showingTo}</strong> of{' '}
                <strong>{filteredNotifications.length}</strong> notifications
              </p>

              <div className="users-pagination__controls">
                <button
                  type="button"
                  className="btn btn-secondary btn-sm"
                  onClick={() => setCurrentPage((prev) => Math.max(1, prev - 1))}
                  disabled={safeCurrentPage <= 1}
                >
                  Previous
                </button>
                <span className="users-pagination__page-indicator" aria-live="polite">
                  Page {safeCurrentPage} of {totalPages}
                </span>
                <button
                  type="button"
                  className="btn btn-secondary btn-sm"
                  onClick={() =>
                    setCurrentPage((prev) => Math.min(totalPages, prev + 1))
                  }
                  disabled={safeCurrentPage >= totalPages}
                >
                  Next
                </button>
              </div>
            </nav>
          </>
        ) : (
          <EmptyState
            title="No matching notifications"
            description="No notifications match the selected filters."
            actionLabel="Clear Filters"
            onAction={handleClearFilters}
            icon={
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            }
          />
        )}
      </section>
    </div>
  )
}
