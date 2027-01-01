import { useEffect, useMemo, useRef, useState } from 'react'
import type {
  PharmacyNotification,
  PharmacyRoute,
} from '../types/pharmacy'
import {
  BellIcon,
  ChatRequestIcon,
  CheckCircleIcon,
  CheckIcon,
  ChevronDownIcon,
  ClipboardRxIcon,
  InventoryBoxIcon,
  ShieldCheckIcon,
} from './icons/PharmacyIcons'

interface NotificationDrawerPanelProps {
  isOpen: boolean
  notifications: PharmacyNotification[]
  unreadCount: number
  onClose: () => void
  onMarkAsRead: (notificationId: string) => { ok: boolean; message: string }
  onMarkAllRead: () => void
  onNavigate: (route: PharmacyRoute) => void
}

const CATEGORY_META: Record<
  PharmacyNotification['category'],
  { label: string; iconClass: string; defaultRoute?: PharmacyRoute }
> = {
  inquiry: {
    label: 'Farmer Requests',
    iconClass: 'is-inquiry',
    defaultRoute: 'farmer-requests',
  },
  prescription: {
    label: 'Vet Prescriptions',
    iconClass: 'is-inquiry',
    defaultRoute: 'prescriptions',
  },
  inventory: {
    label: 'Inventory',
    iconClass: 'is-inventory',
    defaultRoute: 'inventory',
  },
  verification: {
    label: 'Verification',
    iconClass: 'is-verification',
    defaultRoute: 'pharmacy-profile',
  },
  system: {
    label: 'System',
    iconClass: 'is-system',
  },
}

function getCategoryIcon(category: PharmacyNotification['category']) {
  switch (category) {
    case 'inquiry':
      return <ChatRequestIcon size={16} />
    case 'prescription':
      return <ClipboardRxIcon size={16} />
    case 'inventory':
      return <InventoryBoxIcon size={16} />
    case 'verification':
      return <ShieldCheckIcon size={16} />
    case 'system':
    default:
      return <BellIcon size={16} />
  }
}

function buildCalendarGrid(year: number, monthIndex: number) {
  const firstDay = new Date(year, monthIndex, 1).getDay()
  const daysInMonth = new Date(year, monthIndex + 1, 0).getDate()
  const daysInPrevMonth = new Date(year, monthIndex, 0).getDate()

  const cells: Array<{ day: number; isCurrentMonth: boolean; key: string }> = []

  for (let i = firstDay - 1; i >= 0; i -= 1) {
    const d = daysInPrevMonth - i
    cells.push({ day: d, isCurrentMonth: false, key: `prev-${d}` })
  }
  for (let d = 1; d <= daysInMonth; d += 1) {
    cells.push({ day: d, isCurrentMonth: true, key: `curr-${d}` })
  }
  const trailingCount = (7 - (cells.length % 7)) % 7
  for (let d = 1; d <= trailingCount; d += 1) {
    cells.push({ day: d, isCurrentMonth: false, key: `next-${d}` })
  }
  return cells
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
  const [calendarExpanded, setCalendarExpanded] = useState(true)
  const [viewDate, setViewDate] = useState(() => new Date())
  const panelRef = useRef<HTMLDivElement | null>(null)

  const [today] = useState(() => new Date())
  const todayFormatted = useMemo(
    () =>
      today.toLocaleDateString('en-IN', {
        weekday: 'long',
        day: 'numeric',
        month: 'long',
      }),
    [today],
  )

  const monthTitle = useMemo(
    () =>
      viewDate.toLocaleDateString('en-IN', {
        month: 'long',
        year: 'numeric',
      }),
    [viewDate],
  )

  const calendarCells = useMemo(
    () => buildCalendarGrid(viewDate.getFullYear(), viewDate.getMonth()),
    [viewDate],
  )

  useEffect(() => {
    if (!isOpen) return
    function handleOutsideClick(event: MouseEvent) {
      const target = event.target as HTMLElement
      if (target.closest('.topbar-bell-btn')) return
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
            {unreadCount > 0 && (
              <span className="notif-unread-pill">{unreadCount}</span>
            )}
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <button
              type="button"
              className={`notif-icon-toggle ${doNotDisturb ? 'is-active' : ''}`}
              onClick={() => setDoNotDisturb((p) => !p)}
              title={doNotDisturb ? 'Turn off Do not disturb' : 'Turn on Do not disturb'}
              aria-pressed={doNotDisturb}
              aria-label="Toggle Do not disturb"
            >
              <BellIcon size={15} />
            </button>

            {unreadCount > 0 && (
              <button
                type="button"
                className="notif-clear-btn"
                onClick={onMarkAllRead}
              >
                <CheckIcon size={13} />
                <span>Clear all</span>
              </button>
            )}
          </div>
        </header>

        {doNotDisturb && (
          <div className="notif-dnd-banner">
            <div style={{ fontWeight: 700, color: 'var(--pa-forest-ink)', fontSize: '0.82rem' }}>
              Do not disturb is on
            </div>
            <div style={{ fontSize: '0.75rem', color: 'var(--pa-text-secondary)', marginTop: '2px' }}>
              Non-urgent alerts stay quiet while you focus.
            </div>
          </div>
        )}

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
              <CheckCircleIcon size={24} style={{ color: 'var(--pa-secondary-ink)' }} />
              <div style={{ fontWeight: 700, color: 'var(--pa-text-main)', fontSize: '0.86rem' }}>
                {filterTab === 'unread' ? 'All caught up' : 'No notifications'}
              </div>
              <div style={{ fontSize: '0.76rem', color: 'var(--pa-text-muted)' }}>
                {filterTab === 'unread'
                  ? 'Every alert has been marked as read.'
                  : 'New pharmacy updates will appear here.'}
              </div>
            </div>
          ) : (
            visibleNotifications.map((note, idx) => {
              const meta = CATEGORY_META[note.category]
              const target = note.targetRoute ?? meta.defaultRoute
              return (
                <article
                  key={note.id}
                  className={`notif-slide-item ${note.read ? '' : 'is-unread'}`}
                  style={{ transitionDelay: isOpen ? `${80 + idx * 50}ms` : '0ms' }}
                >
                  <button
                    type="button"
                    className="notif-slide-item-btn"
                    onClick={() => {
                      if (!note.read) {
                        onMarkAsRead(note.id)
                      }
                      if (target) {
                        onClose()
                        onNavigate(target)
                      }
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
                        <span style={{ fontSize: '0.72rem', fontWeight: 700, color: 'var(--pa-secondary-ink)' }}>
                          {meta.label}
                        </span>
                        <span style={{ fontSize: '0.7rem', color: 'var(--pa-text-muted)', whiteSpace: 'nowrap' }}>
                          {note.createdAt}
                        </span>
                      </div>
                      <div className="notif-slide-item-title">
                        {!note.read && <span className="notif-unread-dot" />}
                        <span>{note.title}</span>
                      </div>
                      <p className="notif-slide-item-msg">{note.message}</p>
                    </div>
                  </button>

                  {!note.read && (
                    <button
                      type="button"
                      className="notif-mark-one-btn"
                      onClick={() => onMarkAsRead(note.id)}
                      title="Mark as read"
                      aria-label={`Mark ${note.title} as read`}
                    >
                      <CheckIcon size={13} />
                    </button>
                  )}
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
              onNavigate('notifications')
            }}
          >
            View all notifications
          </button>
        </footer>
      </section>

      {/* Bottom Card: Date & Quick Calendar Card */}
      <section className="notif-slide-card notif-calendar-card" aria-label="Calendar">
        <header className="notif-calendar-header">
          <span style={{ fontSize: '0.84rem', fontWeight: 700, color: 'var(--pa-forest-ink)' }}>
            {todayFormatted}
          </span>
          <button
            type="button"
            className="notif-icon-toggle"
            onClick={() => setCalendarExpanded((p) => !p)}
            aria-expanded={calendarExpanded}
            aria-label={calendarExpanded ? 'Collapse calendar' : 'Expand calendar'}
          >
            <ChevronDownIcon
              size={14}
              style={{
                transform: calendarExpanded ? 'rotate(180deg)' : 'rotate(0deg)',
                transition: 'transform 0.16s ease',
              }}
            />
          </button>
        </header>

        {calendarExpanded && (
          <div className="notif-calendar-body">
            <div className="notif-calendar-month-row">
              <span style={{ fontSize: '0.84rem', fontWeight: 700, color: 'var(--pa-text-main)' }}>
                {monthTitle}
              </span>
              <div style={{ display: 'inline-flex', gap: '4px' }}>
                <button
                  type="button"
                  className="notif-icon-toggle"
                  onClick={() =>
                    setViewDate((d) => new Date(d.getFullYear(), d.getMonth() - 1, 1))
                  }
                  aria-label="Previous month"
                >
                  <ChevronDownIcon size={13} style={{ transform: 'rotate(180deg)' }} />
                </button>
                <button
                  type="button"
                  className="notif-icon-toggle"
                  onClick={() =>
                    setViewDate((d) => new Date(d.getFullYear(), d.getMonth() + 1, 1))
                  }
                  aria-label="Next month"
                >
                  <ChevronDownIcon size={13} />
                </button>
              </div>
            </div>

            <div className="notif-calendar-weekdays">
              {['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'].map((wd) => (
                <span key={wd}>{wd}</span>
              ))}
            </div>

            <div className="notif-calendar-grid">
              {calendarCells.map((cell) => {
                const isToday =
                  cell.isCurrentMonth &&
                  cell.day === today.getDate() &&
                  viewDate.getMonth() === today.getMonth() &&
                  viewDate.getFullYear() === today.getFullYear()
                return (
                  <span
                    key={cell.key}
                    className={`notif-calendar-day ${cell.isCurrentMonth ? '' : 'is-muted'
                      } ${isToday ? 'is-today' : ''}`}
                  >
                    {cell.day}
                  </span>
                )
              })}
            </div>
          </div>
        )}
      </section>
    </div>
  )
}
