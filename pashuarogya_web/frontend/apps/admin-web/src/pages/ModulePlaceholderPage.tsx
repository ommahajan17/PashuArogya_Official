import { EmptyState } from '../components/EmptyState'
import { PageHeader } from '../components/PageHeader'
import { StatusBadge } from '../components/StatusBadge'

export interface ModulePlaceholderPageProps {
  title: string
  description: string
}

export function ModulePlaceholderPage({
  title,
  description,
}: ModulePlaceholderPageProps) {
  return (
    <div className="dashboard-page">
      <PageHeader
        title={title}
        description={description}
        actions={<StatusBadge label="Coming Soon" variant="warning" />}
      />

      <EmptyState
        title={`${title} module coming soon`}
        description="This administrative module is scheduled for an upcoming development phase. No live records or backend services are connected yet."
        icon={
          <svg
            width="22"
            height="22"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="1.8"
            strokeLinecap="round"
            strokeLinejoin="round"
          >
            <circle cx="12" cy="12" r="10" />
            <polyline points="12 6 12 12 16 14" />
          </svg>
        }
      />
    </div>
  )
}

