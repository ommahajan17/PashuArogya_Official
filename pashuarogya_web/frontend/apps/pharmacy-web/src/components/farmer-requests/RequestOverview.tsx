import { useMemo } from 'react'
import type { FarmerInquiryRecord } from '../../types/pharmacy'
import {
  ChatRequestIcon,
  CheckCircleIcon,
  ClockIcon,
  SendIcon,
} from '../icons/PharmacyIcons'
import { StatCard } from '../StatCard'

interface RequestOverviewProps {
  inquiries: FarmerInquiryRecord[]
  isLoading: boolean
}

export function RequestOverview({
  inquiries,
  isLoading,
}: RequestOverviewProps) {
  const stats = useMemo(() => {
    const total = inquiries.length
    const pending = inquiries.filter((item) => item.status === 'PENDING').length
    const responded = inquiries.filter((item) => item.status === 'RESPONDED').length
    const resolved = inquiries.filter((item) => item.status === 'RESOLVED').length
    return { total, pending, responded, resolved }
  }, [inquiries])

  return (
    <section className="kpi-grid" aria-label="Farmer Requests Summary">
      <StatCard
        title="Total Requests"
        value={isLoading ? null : stats.total}
        tone="total"
        icon={<ChatRequestIcon size={28} />}
        isLoading={isLoading}
      />
      <StatCard
        title="Pending"
        value={isLoading ? null : stats.pending}
        tone="lowstock"
        icon={<ClockIcon size={28} />}
        isLoading={isLoading}
      />
      <StatCard
        title="Responded"
        value={isLoading ? null : stats.responded}
        tone="inquiry"
        icon={<SendIcon size={26} />}
        isLoading={isLoading}
      />
      <StatCard
        title="Resolved"
        value={isLoading ? null : stats.resolved}
        tone="instock"
        icon={<CheckCircleIcon size={28} />}
        isLoading={isLoading}
      />
    </section>
  )
}
