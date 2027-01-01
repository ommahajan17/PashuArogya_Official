import { useEffect, useMemo, useRef, useState } from 'react'
import type {
  AdminNotificationRecord,
  NotificationCategory,
} from '../pages/notifications/notificationsData'

export interface DrawerNotificationItem extends AdminNotificationRecord {
  read: boolean
}

export interface NotificationDrawerPanelProps {
  isOpen: boolean
  notifications: readonly DrawerNotificationItem[]
  unreadCount: number
  onClose: () => void
  onMarkAsRead: (id: string) => void
  onMarkAllRead: () => void
  onNavigate: (path: string) => void
}

const CATEGORY_META: Record<
  NotificationCategory,
  { label: string; iconClass: string; defaultRoute: string }
> = {
  'Animal Health Alerts': {
    label: 'Health Cases',
    iconClass: 'is-inquiry',
    defaultRoute: '/health-cases',
  },
  'Veterinary Updates': {
    label: 'Veterinary',
    iconClass: 'is-verification',
    defaultRoute: '/veterinarians',
  },
  'Pharmacy Updates': {
    label: 'Pharmacy',
    iconClass: 'is-inventory',
    defaultRoute: '/pharmacies',
  },
  'Goshala Updates': {
    label: 'Goshala',
    iconClass: 'is-verification',
    defaultRoute: '/goshalas',
  },
  'Community Alerts': {
    label: 'Community',
    iconClass: 'is-inventory',
    defaultRoute: '/health-cases',
  },
  'System Notifications': {
    label: 'System',
    iconClass: 'is-system',
    defaultRoute: '/settings',
  },
  'General Announcements': {
    label: 'Announcements',
    iconClass: 'is-system',
    defaultRoute: '/alerts',
  },
}

function getCategoryIcon(category: NotificationCategory) {
  switch (category) {
    case 'Animal Health Alerts':
    case 'Community Alerts':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <path d="M22 12h-4l-3 9L9 3l-3 9H2" />
        </svg>
      )
    case 'Veterinary Updates':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10Z" />
          <path d="m9 12 2 2 4-4" />
        </svg>
      )
    case 'Pharmacy Updates':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <rect x="4" y="5" width="16" height="16" rx="2" />
          <path d="M12 10v6" />
          <path d="M9 13h6" />
        </svg>
      )
    case 'Goshala Updates':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <path d="M3 21h18" />
          <path d="M5 21V10l7-6 7 6v11" />
        </svg>
      )
    case 'System Notifications':
    case 'General Announcements':
    default:
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
          <path d="M13.73 21a2 2 0 0 1-3.46 0" />
        </svg>
      )
  }
}

export function NotificationDrawerPanel({
  isOpen,
  notifications,
  unreadCount,
  onClose,
  onMarkAsRead,
  onMarkAllRead,
  onNavigate,
}: NotificationDrawerPanelProps) {
  const [filterTab, setFilterTab] = useState<'all' | 'unread'>('all')
  const [doNotDisturb, setDoNotDisturb] = useState(false)
  const panelRef = useRef<HTMLDivElement | null>(null)

  useEffect(() => {
    if (!isOpen) return
    function handleOutsideClick(event: MouseEvent) {
      const target = event.target as HTMLElement
      if (target.closest('.admin-topbar-notification-btn')) return
      if (panelRef.current && !panelRef.current.contains(target)) {
        onClose()
      }
    }
    function handleEscape(event: KeyboardEvent) {
      if (event.key === 'Escape') {
        onClose()
      }
    }
    document.addEventListener('mousedown', handleOutsideClick)
    window.addEventListener('keydown', handleEscape)
    return () => {
      document.removeEventListener('mousedown', handleOutsideClick)
      window.removeEventListener('keydown', handleEscape)
    }
  }, [isOpen, onClose])

  const visibleNotifications = useMemo(() => {
    if (filterTab === 'unread') {
      return notifications.filter((n) => !n.read)
    }
    return notifications
  }, [notifications, filterTab])

  return (
    <div
      ref={panelRef}
      className={`notif-slide-stack ${isOpen ? 'is-open' : ''}`}
      role="dialog"
      aria-modal="false"
      aria-hidden={!isOpen}
      aria-label="Notifications Center"
    >
      {/* Top Card: Notifications Feed */}
      <section className="notif-slide-card">
        <header className="notif-slide-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <h2 className="notif-slide-title">Notifications</h2>
            {unreadCount > 0 ? (
              <span className="notif-unread-pill">{unreadCount}</span>
            ) : null}
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <button
              type="button"
              className={`notif-icon-toggle ${doNotDisturb ? 'is-active' : ''}`}
              onClick={() => setDoNotDisturb((prev) => !prev)}
              title={
                doNotDisturb
                  ? 'Turn off Do not disturb'
                  : 'Turn on Do not disturb'
              }
              aria-pressed={doNotDisturb}
              aria-label="Toggle Do not disturb"
            >
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
                <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
                <path d="M13.73 21a2 2 0 0 1-3.46 0" />
              </svg>
            </button>

            {unreadCount > 0 ? (
              <button
                type="button"
                className="notif-clear-btn"
                onClick={onMarkAllRead}
              >
                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.4" aria-hidden="true">
                  <polyline points="20 6 9 17 4 12" />
                </svg>
                <span>Clear all</span>
              </button>
            ) : null}
          </div>
        </header>

        {doNotDisturb ? (
          <div className="notif-dnd-banner">
            <div style={{ fontWeight: 700, color: 'var(--pa-forest)', fontSize: '0.82rem' }}>
              Do not disturb is on
            </div>
            <div style={{ fontSize: '0.75rem', color: 'var(--pa-text-secondary)', marginTop: '2px' }}>
              Non-urgent alerts stay quiet while you focus.
            </div>
          </div>
        ) : null}

        <div className="notif-slide-toolbar">
          <div className="catalogue-tabs" role="tablist" aria-label="Filter notifications">
            <button
              type="button"
              role="tab"
              aria-selected={filterTab === 'all'}
              className={`catalogue-tab-btn ${filterTab === 'all' ? 'is-active' : ''}`}
              style={{ padding: '4px 12px', fontSize: '0.76rem' }}
              onClick={() => setFilterTab('all')}
            >
              All ({notifications.length})
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={filterTab === 'unread'}
              className={`catalogue-tab-btn ${filterTab === 'unread' ? 'is-active' : ''}`}
              style={{ padding: '4px 12px', fontSize: '0.76rem' }}
              onClick={() => setFilterTab('unread')}
            >
              Unread ({unreadCount})
            </button>
          </div>
        </div>

        <div className="notif-slide-list">
          {visibleNotifications.length === 0 ? (
            <div className="notif-slide-empty">
              <svg
                width="24"
                height="24"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                style={{ color: 'var(--pa-secondary)' }}
                aria-hidden="true"
              >
                <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" />
                <polyline points="22 4 12 14.01 9 11.01" />
              </svg>
              <div style={{ fontWeight: 700, color: 'var(--pa-text-main)', fontSize: '0.86rem' }}>
                {filterTab === 'unread' ? 'All caught up' : 'No notifications'}
              </div>
              <div style={{ fontSize: '0.76rem', color: 'var(--pa-text-muted)' }}>
                {filterTab === 'unread'
                  ? 'Every alert has been marked as read.'
                  : 'New platform alerts will appear here.'}
              </div>
            </div>
          ) : (
            visibleNotifications.map((note, idx) => {
              const meta = CATEGORY_META[note.category]
              return (
                <article
                  key={note.id}
                  className={`notif-slide-item ${note.read ? '' : 'is-unread'}`}
                  style={{ transitionDelay: isOpen ? `${80 + idx * 45}ms` : '0ms' }}
                >
                  <button
                    type="button"
                    className="notif-slide-item-btn"
                    onClick={() => {
                      if (!note.read) {
                        onMarkAsRead(note.id)
                      }
                      onClose()
                      onNavigate(meta.defaultRoute)
                    }}
                  >
                    <span
                      className={`notification-icon-box ${meta.iconClass}`}
                      style={{ width: 34, height: 34, borderRadius: 9 }}
                    >
                      {getCategoryIcon(note.category)}
                    </span>
                    <div style={{ flex: 1, minWidth: 0, textAlign: 'left' }}>
                      <div
                        style={{
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'space-between',
                          gap: '6px',
                        }}
                      >
                        <span style={{ fontSize: '0.72rem', fontWeight: 700, color: 'var(--pa-secondary)' }}>
                          {meta.label}
                        </span>
                        <span style={{ fontSize: '0.7rem', color: 'var(--pa-text-muted)', whiteSpace: 'nowrap' }}>
                          {note.sentDate}
                        </span>
                      </div>
                      <div className="notif-slide-item-title">
                        {!note.read ? <span className="notif-unread-dot" /> : null}
                        <span>{note.title}</span>
                      </div>
                      <p className="notif-slide-item-msg">{note.fullMessagePreview}</p>
                    </div>
                  </button>

                  {!note.read ? (
                    <button
                      type="button"
                      className="notif-mark-one-btn"
                      onClick={() => onMarkAsRead(note.id)}
                      title="Mark as read"
                      aria-label={`Mark ${note.title} as read`}
                    >
                      <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.4" aria-hidden="true">
                        <polyline points="20 6 9 17 4 12" />
                      </svg>
                    </button>
                  ) : null}
                </article>
              )
            })
          )}
        </div>

        <footer className="notif-slide-footer">
          <button
            type="button"
            className="notif-settings-link"
            onClick={() => {
              onClose()
              onNavigate('/alerts')
            }}
          >
            View all notifications
          </button>
        </footer>
      </section>
    </div>
  )
}
