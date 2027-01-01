import {
  EntityProfileLayout,
  ProfileDetailField,
  ProfileSectionCard,
} from '../../components/EntityProfileLayout'
import { StatusBadge } from '../../components/StatusBadge'
import { NOTIFICATION_DISPATCH_MEDIA } from '../../data/moduleMediaData'
import {
  type AdminNotificationRecord,
  getNotificationCategoryBadgeVariant,
  getNotificationStatusBadgeVariant,
} from './notificationsData'

export interface NotificationDetailsModalProps {
  notification: AdminNotificationRecord | null
  onClose: () => void
  onResend?: (id: string) => void
}

export function NotificationDetailsModal({
  notification,
  onClose,
  onResend,
}: NotificationDetailsModalProps) {
  if (!notification) {
    return null
  }

  return (
    <EntityProfileLayout
      sectionLabel="Notifications"
      backLabel="Back to Notifications"
      onBack={onClose}
      title={notification.title}
      subtitle={`${notification.id} · ${notification.notificationType}`}
      photoSrc={NOTIFICATION_DISPATCH_MEDIA.src}
      photoAlt={NOTIFICATION_DISPATCH_MEDIA.alt}
      topActions={
        onResend && notification.deliveryStatus !== 'Delivered' ? (
          <button
            type="button"
            className="btn btn-primary btn-sm"
            onClick={() => onResend(notification.id)}
          >
            Resend Notification
          </button>
        ) : undefined
      }
      badges={
        <>
          <StatusBadge
            label={notification.category}
            variant={getNotificationCategoryBadgeVariant(notification.category)}
          />
          <StatusBadge
            label={notification.deliveryStatus}
            variant={getNotificationStatusBadgeVariant(
              notification.deliveryStatus
            )}
          />
        </>
      }
    >
      <ProfileSectionCard title="Dispatch Details">
        <dl className="profile-spec-grid">
          <ProfileDetailField label="Recipient" value={notification.recipientName} />
          <ProfileDetailField label="Role" value={notification.recipientType} />
          <ProfileDetailField label="Channel" value={notification.notificationType} />
          <ProfileDetailField label="Sent" value={notification.sentDate} mono />
          <ProfileDetailField
            label="Message"
            value={notification.fullMessagePreview}
            full
          />
          <ProfileDetailField
            label="Delivery Receipt"
            value={notification.deliveryInformation}
            full
          />
          {notification.failureReason && notification.failureReason !== 'None' ? (
            <ProfileDetailField
              label="Failure Reason"
              value={notification.failureReason}
              full
            />
          ) : null}
        </dl>
      </ProfileSectionCard>
    </EntityProfileLayout>
  )
}
