export function AnnouncementStrip() {
  return (
    <aside
      aria-label="Platform Announcement"
      style={{
        backgroundColor: 'var(--color-primary-dark)',
        color: 'var(--color-text-on-dark)',
        padding: '0.625rem 1rem',
        fontSize: '0.875rem',
        fontWeight: 500,
        letterSpacing: '0.02em',
        textAlign: 'center',
        borderBottom: '1px solid rgba(255, 255, 255, 0.08)',
      }}
    >
      <div
        className="container"
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          gap: '0.5rem',
          flexWrap: 'wrap',
        }}
      >
        <span
          style={{
            display: 'inline-block',
            backgroundColor: 'var(--color-primary-mid)',
            color: 'var(--color-primary-tint)',
            padding: '0.125rem 0.5rem',
            borderRadius: 'var(--radius-full)',
            fontSize: '0.75rem',
            fontWeight: 600,
            textTransform: 'uppercase',
            letterSpacing: '0.05em',
          }}
        >
          Mission
        </span>
        <span>Healthier Animals, Stronger Farmers, Happier Communities</span>
      </div>
    </aside>
  )
}
