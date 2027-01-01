export interface VisualPhotoCardProps {
  title: string
  description: string
  badge?: string
  imageUrl: string
  alt: string
  onClick?: () => void
  href?: string
}

export function VisualPhotoCard({
  title,
  description,
  badge,
  imageUrl,
  alt,
  onClick,
  href,
}: VisualPhotoCardProps) {
  const inner = (
    <>
      <div className="pa-photo-card-media">
        <img
          src={imageUrl}
          alt={alt}
          className="pa-photo-card-img"
          loading="lazy"
        />
        <div className="pa-photo-card-sheen" aria-hidden="true" />
        {badge ? <span className="pa-photo-card-badge">{badge}</span> : null}
      </div>

      <div className="pa-photo-card-body">
        <h3 className="pa-photo-card-title">{title}</h3>
        <p className="pa-photo-card-desc">{description}</p>
        {(onClick || href) ? (
          <span className="pa-photo-card-cta">
            <span>Explore</span>
            <span aria-hidden="true">→</span>
          </span>
        ) : null}
      </div>
    </>
  )

  if (href || onClick) {
    return (
      <a
        href={href ?? '#'}
        className="pa-photo-card is-interactive"
        onClick={(e) => {
          if (onClick) {
            e.preventDefault()
            onClick()
          }
        }}
      >
        {inner}
      </a>
    )
  }

  return <article className="pa-photo-card">{inner}</article>
}
