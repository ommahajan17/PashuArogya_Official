import { ArrowRightIcon } from './icons/PharmacyIcons'

interface PharmacyBannerProps {
  onBrowseMedicines?: () => void
  onUpdateStock?: () => void
}

export function PharmacyBanner({
  onBrowseMedicines,
  onUpdateStock,
}: PharmacyBannerProps) {
  return (
    <section
      className="dash-hero-banner"
      aria-labelledby="promo-banner-heading"
    >
      <div className="dash-hero-text">
        <span className="dash-hero-badge">
          <img
            src="/images/logo-mark.png"
            alt=""
            style={{ width: 16, height: 16, borderRadius: '50%', objectFit: 'cover' }}
          />
          <span>PashuArogya Care</span>
        </span>
        <h2 id="promo-banner-heading" className="dash-hero-title">
          Healthy Animals, Healthy Tomorrow
        </h2>
        <p className="dash-hero-desc">
          Keep veterinary medicine stock accurate so local farmers can quickly locate essential livestock care nearby.
        </p>

        {(onBrowseMedicines || onUpdateStock) && (
          <div className="dash-hero-actions">
            {onBrowseMedicines && (
              <button
                type="button"
                className="btn-primary"
                style={{ height: '36px', fontSize: '0.82rem', padding: '0 14px' }}
                onClick={onBrowseMedicines}
              >
                <span>Browse Medicines</span>
                <ArrowRightIcon size={14} />
              </button>
            )}
            {onUpdateStock && (
              <button
                type="button"
                className="btn-secondary"
                style={{ height: '36px', fontSize: '0.82rem', padding: '0 14px' }}
                onClick={onUpdateStock}
              >
                <span>Manage Stock</span>
              </button>
            )}
          </div>
        )}
      </div>

      <div className="dash-hero-media">
        <img
          src="/images/pashuarogya-care-banner.jpg"
          alt="Healthy dairy cow and calf in green pasture outside a PashuArogya veterinary care center"
          className="dash-hero-img"
        />
      </div>
    </section>
  )
}
