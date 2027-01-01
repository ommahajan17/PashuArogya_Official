import type { ReactNode } from 'react'

export interface PageHeaderProps {
  title: string
  description?: string
  actions?: ReactNode
}

export function PageHeader({ title, actions }: PageHeaderProps) {
  return (
    <header className="admin-page-header">
      <div className="admin-page-header-content">
        <h1 className="admin-page-title">{title}</h1>
      </div>
      {actions ? (
        <div className="admin-page-header-actions">{actions}</div>
      ) : null}
    </header>
  )
}

