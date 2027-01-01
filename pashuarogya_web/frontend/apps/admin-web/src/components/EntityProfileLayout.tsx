import type { ReactNode } from 'react'

export interface EntityProfileLayoutProps {
  sectionLabel: string
  backLabel: string
  onBack: () => void
  title: string
  subtitle: string
  photoSrc: string
  photoAlt: string
  badges?: ReactNode
  topActions?: ReactNode
  children: ReactNode
}

export function EntityProfileLayout({
  sectionLabel,
  backLabel,
  onBack,
  title,
  subtitle,
  photoSrc,
  photoAlt,
  badges,
  topActions,
  children,
}: EntityProfileLayoutProps) {
  return (
    <section className="profile-detail-page" aria-label={`Profile details for ${title}`}>
      <div className="profile-detail-topbar">
        <div className="profile-detail-breadcrumb-row">
          <button
            type="button"
            className="btn btn-secondary profile-detail-back-btn"
            onClick={onBack}
          >
            <svg
              width="15"
              height="15"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2.2"
              strokeLinecap="round"
              strokeLinejoin="round"
              aria-hidden="true"
            >
              <line x1="19" y1="12" x2="5" y2="12" />
              <polyline points="12 19 5 12 12 5" />
            </svg>
            <span>{backLabel}</span>
          </button>

          <span className="profile-detail-breadcrumb">
            {sectionLabel} <span>/</span> <strong>{title}</strong>
          </span>
        </div>

        {topActions ? (
          <div className="profile-detail-top-actions">{topActions}</div>
        ) : null}
      </div>

      <div className="profile-detail-grid">
        {/* Clean Profile Summary Card */}
        <aside className="profile-detail-aside">
          <div className="profile-summary-card">
            <div className="profile-photo-frame">
              <img src={photoSrc} alt={photoAlt} className="profile-photo-img" />
            </div>

            <div className="profile-summary-identity">
              <h2 className="profile-summary-name">{title}</h2>
              <p className="profile-summary-subtitle">{subtitle}</p>
              {badges ? <div className="profile-summary-badges">{badges}</div> : null}
            </div>
          </div>
        </aside>

        {/* Clean Structured Details Column */}
        <div className="profile-detail-main">{children}</div>
      </div>
    </section>
  )
}

export interface ProfileSectionCardProps {
  title: string
  badge?: ReactNode
  icon?: ReactNode
  children: ReactNode
}

export function ProfileSectionCard({
  title,
  badge,
  icon,
  children,
}: ProfileSectionCardProps) {
  return (
    <section className="dash-card profile-section-card">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          {icon ? (
            <span className="dash-card-icon" aria-hidden="true">
              {icon}
            </span>
          ) : null}
          <h3 className="dash-card-title">{title}</h3>
        </div>
        {badge ?? null}
      </div>
      {children}
    </section>
  )
}

export interface ProfileDetailFieldProps {
  label: string
  value: ReactNode
  full?: boolean
  mono?: boolean
}

export function ProfileDetailField({
  label,
  value,
  full = false,
  mono = false,
}: ProfileDetailFieldProps) {
  return (
    <div
      className={`profile-spec-item${full ? ' profile-spec-item--full' : ''}`}
    >
      <dt className="profile-spec-label">{label}</dt>
      <dd
        className={`profile-spec-value${mono ? ' data-table__mono-text' : ''}`}
      >
        {value}
      </dd>
    </div>
  )
}
