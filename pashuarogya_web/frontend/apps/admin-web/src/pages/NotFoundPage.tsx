import { useNavigate } from 'react-router-dom'
import { EmptyState } from '../components/EmptyState'
import { PageHeader } from '../components/PageHeader'
import { StatusBadge } from '../components/StatusBadge'

export function NotFoundPage() {
  const navigate = useNavigate()

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Page Not Found"
        description="The requested administrative route does not exist."
        actions={<StatusBadge label="404 Not Found" variant="danger" />}
      />

      <EmptyState
        title="Route not found"
        description="Check the URL address or use the navigation menu to return to the Admin Dashboard."
        actionLabel="Return to Dashboard"
        onAction={() => navigate('/')}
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
            <line x1="12" y1="8" x2="12" y2="12" />
            <line x1="12" y1="16" x2="12.01" y2="16" />
          </svg>
        }
      />
    </div>
  )
}

