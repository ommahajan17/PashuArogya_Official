import { AmbientMotesCanvas } from './AmbientMotionLayer'

interface HeroProps {
  onNavigateHowItWorks?: () => void
  onNavigateAiHealth?: () => void
}

export function Hero({
  onNavigateHowItWorks,
  onNavigateAiHealth,
}: HeroProps) {
  return (
    <section
      aria-labelledby="hero-heading"
      className="hero-section"
      style={{
        position: 'relative',
        width: '100%',
        display: 'flex',
        flexDirection: 'column',
        justifyContent: 'center',
        alignItems: 'flex-start',
        backgroundColor: '#123324',
        overflow: 'hidden',
        boxSizing: 'border-box',
      }}
    >
      {/* Gentle Breathing Backdrop Photography (Cattle framed cleanly on right) */}
      <div className="hero-backdrop-wrap" aria-hidden="true">
        <img
          src="/images/hero-cattle.png"
          alt="Healthy Indian cattle grazing in an emerald green pasture"
          className="hero-backdrop-img"
        />
        <AmbientMotesCanvas />
        <div className="hero-backdrop-scrim" />
      </div>

      {/* Left-Aligned Hero Slogan, Subtext & Interactive Actions */}
      <div className="hero-text-container">
        <span className="hero-live-eyebrow">
          <span className="pa-hero-badge-dot" aria-hidden="true" />
          <span>AI-Powered Preventive Livestock Care</span>
        </span>

        <h1 id="hero-heading" className="hero-title">
          Healthy Livestock.
          <br />
          Prosperous Farmers
        </h1>

        <p className="hero-description">
          Instant AI-driven health insights, verified veterinary coordination, and local pharmacy
          discovery built for rural India.
        </p>

        <div className="hero-cta-row">
          <a
            href="#/how-it-works"
            className="hero-cta-primary"
            onClick={(e) => {
              if (onNavigateHowItWorks) {
                e.preventDefault()
                onNavigateHowItWorks()
              }
            }}
          >
            <span>See How It Works</span>
            <span aria-hidden="true">→</span>
          </a>

          <a
            href="#/ai-health"
            className="hero-cta-secondary"
            onClick={(e) => {
              if (onNavigateAiHealth) {
                e.preventDefault()
                onNavigateAiHealth()
              }
            }}
          >
            <span>Explore AI Support</span>
          </a>
        </div>
      </div>

      <style>{`
        .hero-section {
          min-height: clamp(490px, 72vh, 630px);
          padding: clamp(2.25rem, 5vh, 3.75rem) 0 5.25rem;
        }
        .hero-backdrop-wrap {
          position: absolute;
          inset: 0;
          z-index: 0;
          overflow: hidden;
          pointer-events: none;
        }
        .hero-backdrop-img {
          width: 100%;
          height: 100%;
          object-fit: cover;
          object-position: 64% 62%;
          display: block;
          animation: paHomeBreathe 16s ease-in-out infinite;
          will-change: transform;
        }
        .hero-backdrop-scrim {
          position: absolute;
          inset: 0;
          z-index: 3;
          background: linear-gradient(
            105deg,
            rgba(9, 30, 19, 0.84) 0%,
            rgba(9, 30, 19, 0.56) 36%,
            rgba(9, 30, 19, 0.14) 64%,
            transparent 88%
          );
        }
        .hero-text-container {
          width: 100%;
          max-width: 600px;
          margin: 0;
          padding-left: clamp(1.5rem, 3.2vw, 3.25rem);
          padding-right: 1.5rem;
          box-sizing: border-box;
          position: relative;
          z-index: 4;
          display: flex;
          flex-direction: column;
          align-items: flex-start;
          text-align: left;
          gap: 0.9rem;
        }
        .hero-live-eyebrow {
          display: inline-flex;
          align-items: center;
          gap: 0.5rem;
          padding: 0.34rem 0.9rem;
          border-radius: 9999px;
          background: rgba(11, 34, 22, 0.62);
          border: 1px solid rgba(216, 243, 220, 0.34);
          backdrop-filter: blur(8px);
          -webkit-backdrop-filter: blur(8px);
          color: #d8f3dc;
          font-family: var(--font-display);
          font-size: 0.74rem;
          font-weight: 700;
          letter-spacing: 0.05em;
          text-transform: uppercase;
        }
        .hero-title {
          font-family: var(--font-display);
          font-size: clamp(2rem, 3.2vw, 2.9rem);
          font-weight: 800;
          line-height: 1.14;
          letter-spacing: -0.025em;
          color: #ffffff;
          margin: 0;
          text-shadow: 0 2px 16px rgba(0, 0, 0, 0.45);
        }
        .hero-description {
          font-size: clamp(0.96rem, 1.15vw, 1.08rem);
          font-weight: 500;
          line-height: 1.58;
          color: rgba(244, 251, 246, 0.94);
          margin: 0;
          max-width: 470px;
          text-shadow: 0 1px 10px rgba(0, 0, 0, 0.42);
        }
        .hero-cta-row {
          display: flex;
          align-items: center;
          flex-wrap: wrap;
          gap: 0.75rem;
          margin-top: 0.35rem;
        }
        .hero-cta-primary {
          display: inline-flex;
          align-items: center;
          gap: 0.45rem;
          padding: 0.7rem 1.3rem;
          border-radius: 9999px;
          background-color: #ffffff;
          color: #123324;
          font-family: var(--font-display);
          font-size: 0.9rem;
          font-weight: 700;
          box-shadow: 0 8px 22px rgba(0, 0, 0, 0.22);
          transition: transform 0.18s ease, background-color 0.18s ease, box-shadow 0.18s ease;
        }
        .hero-cta-primary:hover {
          background-color: #d8f3dc;
          transform: translateY(-2px);
          box-shadow: 0 12px 26px rgba(0, 0, 0, 0.28);
        }
        .hero-cta-secondary {
          display: inline-flex;
          align-items: center;
          padding: 0.68rem 1.25rem;
          border-radius: 9999px;
          background: rgba(15, 45, 30, 0.56);
          border: 1px solid rgba(255, 255, 255, 0.36);
          backdrop-filter: blur(8px);
          -webkit-backdrop-filter: blur(8px);
          color: #ffffff;
          font-family: var(--font-display);
          font-size: 0.9rem;
          font-weight: 600;
          transition: background-color 0.18s ease, border-color 0.18s ease, transform 0.18s ease;
        }
        .hero-cta-secondary:hover {
          background: rgba(255, 255, 255, 0.18);
          border-color: rgba(255, 255, 255, 0.6);
          transform: translateY(-2px);
        }
        @media (max-width: 1023px) and (min-width: 768px) {
          .hero-section {
            min-height: 460px;
            padding: 2.25rem 0 4.5rem;
          }
          .hero-text-container {
            max-width: 520px;
          }
          .hero-title {
            font-size: 2.1rem;
          }
        }
        @media (max-width: 767px) {
          .hero-section {
            min-height: 420px;
            padding: 2rem 0 4rem;
            justify-content: flex-start;
          }
          .hero-backdrop-img {
            object-position: 68% 68%;
          }
          .hero-backdrop-scrim {
            background: linear-gradient(
              180deg,
              rgba(9, 30, 19, 0.86) 0%,
              rgba(9, 30, 19, 0.58) 48%,
              rgba(9, 30, 19, 0.28) 100%
            );
          }
          .hero-text-container {
            max-width: 100%;
            gap: 0.7rem;
          }
          .hero-title {
            font-size: 1.7rem;
          }
          .hero-description {
            font-size: 0.92rem;
            max-width: 400px;
          }
        }
      `}</style>
    </section>
  )
}
