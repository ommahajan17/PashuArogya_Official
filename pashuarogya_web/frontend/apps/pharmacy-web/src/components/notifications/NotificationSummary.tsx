import { useMemo } from 'react'
import type { PharmacyNotification } from '../../types/pharmacy'
import {
  AlertTriangleIcon,
  BellIcon,
  CheckCircleIcon,
} from '../icons/PharmacyIcons'
import { StatCard } from '../StatCard'

export type NotificationReadFilter = 'ALL' | 'UNREAD' | 'READ'

interface NotificationSummaryProps {
  notifications: PharmacyNotification[]
  isLoading: boolean
}

export function NotificationSummary({
  notifications,
  isLoading,
}: NotificationSummaryProps) {
  const stats = useMemo(() => {
    const total = notifications.length
    const unread = notifications.filter((n) => !n.read).length
    const read = notifications.filter((n) => n.read).length
    return { total, unread, read }
  }, [notifications])

  return (
    <section className="kpi-grid--three" aria-label="Notifications Summary">
      <StatCard
        title="Total Notifications"
        value={isLoading ? null : stats.total}
        description="All alerts"
        tone="total"
        icon={<BellIcon size={22} />}
        watermark={<BellIcon size={60} />}
        isLoading={isLoading}
      />
      <StatCard
        title="Unread Notifications"
        value={isLoading ? null : stats.unread}
        description="Needs review"
        tone="lowstock"
        icon={<AlertTriangleIcon size={22} />}
        watermark={<AlertTriangleIcon size={60} />}
        isLoading={isLoading}
      />
      <StatCard
        title="Read Notifications"
        value={isLoading ? null : stats.read}
        description="Reviewed"
        tone="instock"
        icon={<CheckCircleIcon size={22} />}
        watermark={<CheckCircleIcon size={60} />}
        isLoading={isLoading}
      />
    </section>
  )
}

