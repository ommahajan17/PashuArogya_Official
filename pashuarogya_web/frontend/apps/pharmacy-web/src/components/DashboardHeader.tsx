import type { ReactNode } from 'react'
import type { PharmacyProfile } from '../types/pharmacy'

interface DashboardHeaderProps {
  title: string
  profile: PharmacyProfile | null
  subtitle?: string
  action?: ReactNode
}

export function DashboardHeader({
  title,
  profile,
  subtitle,
  action,
}: DashboardHeaderProps) {
  const pharmacyName = profile?.pharmacyName || 'Rural Vet Pharmacy'

  return (
    <section className="dashboard-heading-row" aria-labelledby="page-heading">
      <div>
        <h1 id="page-heading" className="dashboard-title">
          {title}
        </h1>
        <p className="dashboard-subtitle">
          {subtitle ?? `Welcome, ${pharmacyName}.`}
        </p>
      </div>
      {action ? <div style={{ flexShrink: 0 }}>{action}</div> : null}
    </section>
  )
}
