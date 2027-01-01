import type { PharmacyNotification, PharmacyRoute } from '../../types/pharmacy'
import {
  ArrowRightIcon,
  BellIcon,
  ChatRequestIcon,
  CheckCircleIcon,
  ClipboardRxIcon,
  InventoryBoxIcon,
  ShieldCheckIcon,
} from '../icons/PharmacyIcons'

interface NotificationItemProps {
  notification: PharmacyNotification
  onMarkAsRead: (notificationId: string) => void
  onNavigate?: (route: PharmacyRoute) => void
}

const CATEGORY_META: Record<
  PharmacyNotification['category'],
  { label: string; iconClass: string; defaultRoute?: PharmacyRoute; actionLabel?: string }
> = {
  inquiry: {
    label: 'Farmer Requests',
    iconClass: 'is-inquiry',
    defaultRoute: 'farmer-requests',
    actionLabel: 'Open Farmer Requests',
  },
  prescription: {
    label: 'Vet Prescriptions',
    iconClass: 'is-inquiry',
    defaultRoute: 'prescriptions',
    actionLabel: 'Open Vet Prescriptions',
  },
  inventory: {
    label: 'Inventory & Stock',
    iconClass: 'is-inventory',
    defaultRoute: 'inventory',
    actionLabel: 'Review Inventory',
  },
  verification: {
    label: 'Verification & Profile',
    iconClass: 'is-verification',
    defaultRoute: 'pharmacy-profile',
    actionLabel: 'View Profile',
  },
  system: {
    label: 'System Alert',
    iconClass: 'is-system',
  },
}

const ROUTE_ACTION_LABELS: Partial<Record<PharmacyRoute, string>> = {
  inventory: 'Review Inventory',
  'farmer-requests': 'Open Farmer Requests',
  prescriptions: 'Open Vet Prescriptions',
  'pharmacy-profile': 'View Profile',
  'location-hours': 'View Location & Hours',
  medicines: 'View Medicines',
  settings: 'Open Settings',
}

function getCategoryIcon(category: PharmacyNotification['category']) {
  switch (category) {
    case 'inquiry':
      return <ChatRequestIcon size={18} />
    case 'prescription':
      return <ClipboardRxIcon size={18} />
    case 'inventory':
      return <InventoryBoxIcon size={18} />
    case 'verification':
      return <ShieldCheckIcon size={18} />
    case 'system':
    default:
      return <BellIcon size={18} />
  }
}

export function NotificationItem({
  notification,
  onMarkAsRead,
  onNavigate,
}: NotificationItemProps) {
  const meta = CATEGORY_META[notification.category]
  const destination = notification.targetRoute ?? meta.defaultRoute
  const destinationLabel = destination
    ? ROUTE_ACTION_LABELS[destination] ?? meta.actionLabel ?? 'Open'
    : null

  return (
    <li className={`notification-row ${notification.read ? '' : 'is-unread'}`}>
      <div className="notification-main">
        <div
          className={`notification-icon-box ${meta.iconClass}`}
          aria-hidden="true"
        >
          {getCategoryIcon(notification.category)}
        </div>

        <div style={{ minWidth: 0, flex: 1 }}>
          <div className="notification-title-row">
            {!notification.read && (
              <span
                className="notification-unread-dot"
                title="Unread notification"
                aria-label="Unread"
              />
            )}
            <span className="notification-title">{notification.title}</span>
            <span
              style={{
                fontSize: '0.72rem',
                fontWeight: 600,
                padding: '2px 8px',
                borderRadius: '999px',
                backgroundColor: 'var(--pa-surface-tint)',
                color: 'var(--pa-secondary-ink)',
              }}
            >
              {meta.label}
            </span>
          </div>

          <p className="notification-message">{notification.message}</p>

          <div className="notification-meta">
            <span>{notification.createdAt}</span>
          </div>
        </div>
      </div>

      <div className="notification-actions">
        {destination && destinationLabel && onNavigate && (
          <button
            type="button"
            className="btn-action btn-action-view"
            onClick={() => onNavigate(destination)}
          >
            <span>{destinationLabel}</span>
            <ArrowRightIcon size={13} />
          </button>
        )}

        {!notification.read && (
          <button
            type="button"
            className="btn-action btn-action-edit"
            onClick={() => onMarkAsRead(notification.id)}
            aria-label={`Mark "${notification.title}" as read`}
          >
            <CheckCircleIcon size={13} />
            <span>Mark as Read</span>
          </button>
        )}
      </div>
    </li>
  )
}

