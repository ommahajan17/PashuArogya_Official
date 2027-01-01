interface FooterProps {
  onNavigateHome?: (sectionId?: string) => void
  onNavigateAbout?: () => void
  onNavigateHowItWorks?: () => void
  onNavigateAiHealth?: () => void
  onNavigateForFarmers?: () => void
  onNavigateForVeterinarians?: () => void
  onNavigateForGoshalas?: () => void
  onNavigateForPharmacies?: () => void
  onNavigateCommunityHealth?: () => void
  onNavigateContact?: () => void
}

const CURRENT_YEAR = new Date().getFullYear()

export function Footer({ onNavigateHome }: FooterProps) {
  return (
    <footer
      id="footer-contact"
      className="site-footer"
      style={{
        backgroundColor: 'var(--color-primary-dark)',
        color: 'var(--color-text-on-dark)',
        paddingTop: '2.25rem',
        paddingBottom: '1.75rem',
        marginTop: 'auto',
        borderTop: '1px solid rgba(255, 255, 255, 0.08)',
      }}
    >
      <div
        className="footer-inner"
        style={{
          width: '100%',
          padding: '0 clamp(1.5rem, 3.2vw, 3.25rem)',
          boxSizing: 'border-box',
        }}
      >
        {/* Top Row: Brand */}
        <div className="footer-top">
          <div className="footer-brand">
            <a
              href="#home"
              onClick={(e) => {
                if (onNavigateHome) {
                  e.preventDefault()
                  onNavigateHome()
                }
              }}
              className="footer-logo-link"
              aria-label="PashuArogya Home"
            >
              <span className="footer-logo-ring">
                <img
                  src="/images/logo-mark.png"
                  alt="PashuArogya Symbol"
                  className="footer-logo-mark"
                />
              </span>
              <span className="footer-logo-text">
                <span className="footer-logo-name">PashuArogya</span>
                <span className="footer-logo-sub">
                  AI-Powered Preventive Animal Healthcare
                </span>
              </span>
            </a>
            <p className="footer-tagline">
              Connecting farmers, veterinarians, pharmacies, and goshalas across India.
            </p>
          </div>
        </div>

        {/* Bottom Bar: Copyright & Concise Veterinary Guidance Note */}
        <div className="footer-bottom">
          <span>© {CURRENT_YEAR} PashuArogya. All rights reserved.</span>
          <span id="safety-notice" className="footer-disclaimer">
            AI guidance is preliminary decision support only — consult a licensed veterinarian for urgent care.
          </span>
        </div>
      </div>

      <style>{`
        .footer-top {
          display: flex;
          align-items: center;
          justify-content: space-between;
          flex-wrap: wrap;
          gap: 1.25rem;
          padding-bottom: 1.5rem;
        }
        .footer-brand {
          display: flex;
          flex-direction: column;
          gap: 0.6rem;
          max-width: 480px;
        }
        .footer-logo-link {
          display: inline-flex;
          align-items: center;
          gap: 0.85rem;
          width: fit-content;
          text-decoration: none;
          transition: opacity 0.15s ease;
        }
        .footer-logo-link:hover {
          opacity: 0.92;
        }
        .footer-logo-ring {
          width: 50px;
          height: 50px;
          border-radius: 50%;
          background-color: #ffffff;
          padding: 4px;
          display: inline-flex;
          align-items: center;
          justify-content: center;
          flex-shrink: 0;
          box-shadow: 0 3px 10px rgba(0, 0, 0, 0.22);
        }
        .footer-logo-mark {
          width: 100%;
          height: 100%;
          object-fit: contain;
          display: block;
        }
        .footer-logo-text {
          display: flex;
          flex-direction: column;
          gap: 2px;
        }
        .footer-logo-name {
          font-size: 1.25rem;
          font-weight: 800;
          color: #ffffff;
          letter-spacing: -0.02em;
          line-height: 1.15;
        }
        .footer-logo-sub {
          font-size: 0.78rem;
          font-weight: 500;
          color: rgba(234, 245, 238, 0.85);
          line-height: 1.25;
        }
        .footer-tagline {
          font-size: 0.875rem;
          color: rgba(255, 255, 255, 0.72);
          line-height: 1.5;
        }
        .footer-bottom {
          padding-top: 1.25rem;
          border-top: 1px solid rgba(255, 255, 255, 0.1);
          display: flex;
          flex-wrap: wrap;
          justify-content: space-between;
          align-items: center;
          gap: 0.75rem 1.5rem;
          font-size: 0.8rem;
          color: rgba(255, 255, 255, 0.62);
          line-height: 1.5;
        }
        .footer-disclaimer {
          color: rgba(255, 255, 255, 0.56);
        }
        @media (max-width: 768px) {
          .footer-inner {
            padding: 0 1.25rem !important;
          }
          .footer-bottom {
            flex-direction: column;
            align-items: flex-start;
          }
        }
      `}</style>
    </footer>
  )
}
