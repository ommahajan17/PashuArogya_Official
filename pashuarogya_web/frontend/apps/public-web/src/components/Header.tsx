import { useState, useEffect } from 'react'
import { getPharmacyPortalUrl } from '../config/portalLinks'
import { MenuIcon, CloseIcon } from './icons/FeatureIcons'

export type AppNavRoute =
  | 'home'
  | 'about'
  | 'how-it-works'
  | 'ai-health'
  | 'for-farmers'
  | 'for-veterinarians'
  | 'for-goshalas'
  | 'for-pharmacies'
  | 'community-health'
  | 'contact'

interface HeaderProps {
  currentRoute?: AppNavRoute
  onNavigate?: (route: AppNavRoute, sectionId?: string) => void
}

interface NavItem {
  label: string
  href: string
  route: AppNavRoute
  sectionId?: string
}

interface AuthNavItem {
  label: string
  mode: 'register' | 'login'
}

const primaryLinks: readonly NavItem[] = [
  { label: 'Home', href: '#home', route: 'home', sectionId: 'home' },
  { label: 'Community', href: '#/community-health', route: 'community-health' },
  { label: 'About', href: '#/about', route: 'about' },
  { label: 'Contact', href: '#/contact', route: 'contact' },
]

const authLinks: readonly AuthNavItem[] = [
  { label: 'Sign In', mode: 'register' },
  { label: 'Login', mode: 'login' },
]

const mobileExploreLinks: readonly NavItem[] = [
  { label: 'How It Works', href: '#/how-it-works', route: 'how-it-works' },
  { label: 'Capabilities', href: '#services', route: 'home', sectionId: 'services' },
  { label: 'AI Health', href: '#/ai-health', route: 'ai-health' },
  { label: 'For Farmers', href: '#/for-farmers', route: 'for-farmers' },
  { label: 'For Veterinarians', href: '#/for-veterinarians', route: 'for-veterinarians' },
  { label: 'For Goshalas', href: '#/for-goshalas', route: 'for-goshalas' },
  { label: 'For Pharmacies', href: '#/for-pharmacies', route: 'for-pharmacies' },
]

const ICON_SHARED_PROPS = {
  width: 15,
  height: 15,
  viewBox: '0 0 24 24',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 2.1,
  strokeLinecap: 'round' as const,
  strokeLinejoin: 'round' as const,
  'aria-hidden': true as const,
  className: 'header-nav-icon',
}

function NavTabIcon({ route }: { route: AppNavRoute }) {
  if (route === 'home') {
    return (
      <svg {...ICON_SHARED_PROPS}>
        <path d="M3 10.5 12 3l9 7.5" />
        <path d="M5 9.5V20a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V9.5" />
        <path d="M9.5 21v-6h5v6" />
      </svg>
    )
  }
  if (route === 'community-health') {
    return (
      <svg {...ICON_SHARED_PROPS}>
        <circle cx="12" cy="12" r="9" />
        <path d="M3.6 9h16.8" />
        <path d="M3.6 15h16.8" />
        <path d="M12 3a13.5 13.5 0 0 0 0 18 13.5 13.5 0 0 0 0-18" />
      </svg>
    )
  }
  if (route === 'about') {
    return (
      <svg {...ICON_SHARED_PROPS}>
        <path d="M12 22c4-4 8-7.5 8-12a8 8 0 1 0-16 0c0 4.5 4 8 8 12Z" />
        <circle cx="12" cy="10" r="2.5" />
      </svg>
    )
  }
  return (
    <svg {...ICON_SHARED_PROPS}>
      <rect x="3" y="5" width="18" height="14" rx="2.5" />
      <path d="m4 7 8 6 8-6" />
    </svg>
  )
}

function AuthTabIcon({ mode }: { mode: 'register' | 'login' }) {
  if (mode === 'register') {
    return (
      <svg {...ICON_SHARED_PROPS}>
        <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
        <circle cx="8.5" cy="7" r="4" />
        <line x1="20" y1="8" x2="20" y2="14" />
        <line x1="23" y1="11" x2="17" y2="11" />
      </svg>
    )
  }
  return (
    <svg {...ICON_SHARED_PROPS}>
      <path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4" />
      <polyline points="10 17 15 12 10 7" />
      <line x1="15" y1="12" x2="3" y2="12" />
    </svg>
  )
}

export function Header({ currentRoute = 'home', onNavigate }: HeaderProps) {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false)

  useEffect(() => {
    function handleKeyDown(e: KeyboardEvent) {
      if (e.key === 'Escape' && mobileMenuOpen) {
        setMobileMenuOpen(false)
      }
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => {
      window.removeEventListener('keydown', handleKeyDown)
    }
  }, [mobileMenuOpen])

  function handleLinkClick(e: React.MouseEvent<HTMLAnchorElement>, link: NavItem) {
    if (onNavigate) {
      e.preventDefault()
      onNavigate(link.route, link.sectionId)
    }
    setMobileMenuOpen(false)
  }

  function handleBrandClick(e: React.MouseEvent<HTMLAnchorElement>) {
    if (onNavigate) {
      e.preventDefault()
      onNavigate('home')
    }
    setMobileMenuOpen(false)
  }

  const isLinkActive = (link: NavItem) => {
    if (link.sectionId === 'services') {
      return false
    }
    return currentRoute === link.route
  }

  const activePrimaryIndex = primaryLinks.findIndex((link) => isLinkActive(link))

  return (
    <header
      className="site-header"
      style={{
        backgroundColor: 'rgba(255, 255, 255, 0.96)',
        backdropFilter: 'blur(12px)',
        WebkitBackdropFilter: 'blur(12px)',
        borderBottom: '1px solid #E2EEE6',
        position: 'sticky',
        top: 0,
        zIndex: 100,
        boxShadow: '0 4px 16px rgba(18, 51, 36, 0.05)',
        width: '100%',
      }}
    >
      <div
        className="header-inner"
        style={{
          width: '100%',
          padding: '0.6rem clamp(1.5rem, 3.2vw, 3.25rem)',
          boxSizing: 'border-box',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          gap: 'clamp(1.25rem, 3vw, 3rem)',
        }}
      >
        {/* Brand Area - Horizontal Lockup with logo & tagline on the left */}
        <a
          href="#home"
          onClick={handleBrandClick}
          style={{
            display: 'flex',
            alignItems: 'center',
            textDecoration: 'none',
            flexShrink: 0,
          }}
          aria-label="PashuArogya — AI Powered Rural Animal Health & Care Platform"
        >
          <img
            src="/images/logo-horizontal.png"
            alt="PashuArogya — AI-Powered Preventive Animal Healthcare"
            className="header-brand-logo"
            style={{
              height: '50px',
              width: 'auto',
              maxHeight: '52px',
              objectFit: 'contain',
              display: 'block',
              transition: 'transform 0.15s ease',
            }}
            onMouseEnter={(e) => (e.currentTarget.style.transform = 'scale(1.02)')}
            onMouseLeave={(e) => (e.currentTarget.style.transform = 'scale(1)')}
          />
        </a>

        {/* Consistent 6-Tab Navigation Dock Across All Pages */}
        <nav
          aria-label="Main Navigation"
          className="desktop-nav"
          style={{
            display: 'none',
            flex: '0 1 clamp(560px, 62vw, 800px)',
            marginLeft: 'auto',
            minWidth: 0,
          }}
        >
          <div className="desktop-nav-dock">
            <span
              className="desktop-nav-slider"
              aria-hidden="true"
              style={{
                opacity: activePrimaryIndex >= 0 ? 1 : 0,
                transform: `translateX(${Math.max(0, activePrimaryIndex) * 100}%)`,
              }}
            />
            {primaryLinks.map((link) => {
              const active = isLinkActive(link)
              return (
                <a
                  key={link.label}
                  href={link.href}
                  onClick={(e) => handleLinkClick(e, link)}
                  className={`header-nav-link${active ? ' is-active' : ''}`}
                  aria-current={active ? 'page' : undefined}
                >
                  <NavTabIcon route={link.route} />
                  <span>{link.label}</span>
                </a>
              )
            })}
            {authLinks.map((item) => (
              <a
                key={item.label}
                href={getPharmacyPortalUrl(item.mode)}
                className="header-nav-link"
              >
                <AuthTabIcon mode={item.mode} />
                <span>{item.label}</span>
              </a>
            ))}
          </div>
        </nav>

        {/* Mobile menu toggle button */}
        <button
          type="button"
          className="mobile-toggle"
          aria-label={mobileMenuOpen ? 'Close navigation menu' : 'Open navigation menu'}
          aria-expanded={mobileMenuOpen}
          aria-controls="mobile-navigation-drawer"
          onClick={() => setMobileMenuOpen((prev) => !prev)}
          style={{
            display: 'inline-flex',
            alignItems: 'center',
            justifyContent: 'center',
            padding: '0.5rem',
            borderRadius: '8px',
            color: '#1E5336',
            backgroundColor: '#F0F6F2',
            border: '1px solid #D2E4D7',
            cursor: 'pointer',
            flexShrink: 0,
          }}
        >
          {mobileMenuOpen ? <CloseIcon size={22} /> : <MenuIcon size={22} />}
        </button>
      </div>

      {/* Mobile Drawer Menu (< 768px) */}
      {mobileMenuOpen && (
        <nav
          id="mobile-navigation-drawer"
          aria-label="Mobile Navigation"
          className="mobile-nav-drawer"
          style={{
            position: 'absolute',
            top: '100%',
            left: 0,
            right: 0,
            backgroundColor: '#FFFFFF',
            borderBottom: '1px solid #D2E4D7',
            boxShadow: '0 14px 30px rgba(18, 51, 36, 0.12)',
            padding: '1rem 1.25rem 1.35rem',
            display: 'flex',
            flexDirection: 'column',
            gap: '0.75rem',
            zIndex: 90,
            maxHeight: 'calc(100vh - 64px)',
            overflowY: 'auto',
          }}
        >
          <div>
            <div className="mobile-nav-section-label">Navigation</div>
            <div className="mobile-nav-list">
              {primaryLinks.map((link) => {
                const active = isLinkActive(link)
                return (
                  <a
                    key={link.label}
                    href={link.href}
                    onClick={(e) => handleLinkClick(e, link)}
                    className={`mobile-nav-link${active ? ' is-active' : ''}`}
                    aria-current={active ? 'page' : undefined}
                  >
                    {link.label}
                  </a>
                )
              })}
            </div>
          </div>

          <div className="mobile-nav-divider" />

          <div>
            <div className="mobile-nav-section-label">Account</div>
            <div className="mobile-nav-info-grid">
              {authLinks.map((item) => (
                <a
                  key={item.label}
                  href={getPharmacyPortalUrl(item.mode)}
                  className="mobile-nav-sublink"
                  onClick={() => setMobileMenuOpen(false)}
                >
                  {item.label}
                </a>
              ))}
            </div>
          </div>

          <div className="mobile-nav-divider" />

          <div>
            <div className="mobile-nav-section-label">Explore Platform</div>
            <div className="mobile-nav-info-grid">
              {mobileExploreLinks.map((item) => {
                const active = isLinkActive(item)
                return (
                  <a
                    key={item.label}
                    href={item.href}
                    onClick={(e) => handleLinkClick(e, item)}
                    className={`mobile-nav-sublink${active ? ' is-active' : ''}`}
                    aria-current={active ? 'page' : undefined}
                  >
                    {item.label}
                  </a>
                )
              })}
            </div>
          </div>
        </nav>
      )}

      <style>{`
        .desktop-nav {
          align-items: center;
          justify-content: flex-end;
        }
        .desktop-nav-dock {
          position: relative;
          display: grid;
          grid-template-columns: repeat(6, minmax(0, 1fr));
          align-items: center;
          width: 100%;
          padding: 0;
          background: transparent;
          border: none;
          box-shadow: none;
          box-sizing: border-box;
        }
        .desktop-nav-slider {
          position: absolute;
          bottom: 0;
          left: 0;
          width: calc(100% / 6);
          height: 3px;
          border-radius: 2px;
          background: linear-gradient(90deg, #1B4332 0%, #40916C 100%);
          transition:
            transform 0.3s cubic-bezier(0.22, 1, 0.36, 1),
            opacity 0.2s ease;
          pointer-events: none;
          z-index: 1;
        }
        .header-nav-link {
          position: relative;
          z-index: 1;
          display: inline-flex;
          align-items: center;
          justify-content: center;
          gap: 0.42rem;
          width: 100%;
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, -apple-system, sans-serif;
          font-size: clamp(0.84rem, 0.92vw, 0.94rem);
          font-weight: 600;
          letter-spacing: 0.01em;
          color: #2B4939;
          padding: 0.6rem 0.45rem;
          border-radius: 0;
          transition: color 0.2s ease;
          cursor: pointer;
          text-decoration: none;
          white-space: nowrap;
          line-height: 1.3;
          box-sizing: border-box;
        }
        .header-nav-icon {
          flex-shrink: 0;
          transition: transform 0.2s ease, color 0.2s ease;
        }
        .header-nav-link:hover,
        .header-nav-link:focus-visible {
          color: #123324;
        }
        .header-nav-link:hover .header-nav-icon {
          transform: translateY(-1px);
          color: #1B4332;
        }
        .header-nav-link.is-active {
          color: #123324;
          font-weight: 700;
        }
        .header-nav-link.is-active .header-nav-icon {
          color: #1B4332;
        }
        .header-nav-link.is-active:hover,
        .header-nav-link.is-active:focus-visible {
          color: #123324;
        }
        @media (prefers-reduced-motion: reduce) {
          .desktop-nav-slider,
          .header-nav-link,
          .header-nav-icon {
            transition: none !important;
          }
        }
        .mobile-nav-section-label {
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: 0.72rem;
          font-weight: 700;
          text-transform: uppercase;
          letter-spacing: 0.07em;
          color: #5C7A6B;
          padding: 0 0.5rem 0.45rem;
        }
        .mobile-nav-list {
          display: flex;
          flex-direction: column;
          gap: 0.2rem;
        }
        .mobile-nav-divider {
          height: 1px;
          background-color: #E4EFE8;
          width: 100%;
        }
        .mobile-nav-link {
          display: flex;
          align-items: center;
          padding: 0.68rem 0.75rem;
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, -apple-system, sans-serif;
          font-size: 0.94rem;
          font-weight: 600;
          color: #1F3B2C;
          border-radius: 10px;
          text-decoration: none;
          transition: background-color 0.15s ease, color 0.15s ease;
        }
        .mobile-nav-link:hover {
          background-color: #F0F7F2;
          color: #123324;
        }
        .mobile-nav-link.is-active {
          font-weight: 700;
          color: #123324;
          background-color: #E6F4EA;
        }
        .mobile-nav-info-grid {
          display: grid;
          grid-template-columns: repeat(2, minmax(0, 1fr));
          gap: 0.4rem;
        }
        .mobile-nav-sublink {
          padding: 0.6rem 0.75rem;
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, -apple-system, sans-serif;
          font-size: 0.86rem;
          font-weight: 600;
          color: #214030;
          background-color: #F5FAF7;
          border: 1px solid #E1EFE6;
          text-decoration: none;
          border-radius: 10px;
          text-align: center;
          transition: background-color 0.15s ease, color 0.15s ease, border-color 0.15s ease;
        }
        .mobile-nav-sublink:hover {
          background-color: #E6F4EA;
          border-color: #B7DEC3;
          color: #123324;
        }
        .mobile-nav-sublink.is-active {
          background-color: #1B4332;
          border-color: #1B4332;
          color: #FFFFFF;
          font-weight: 700;
        }
        @media (min-width: 900px) {
          .desktop-nav {
            display: flex !important;
          }
          .mobile-toggle {
            display: none !important;
          }
          .mobile-nav-drawer {
            display: none !important;
          }
        }
        @media (max-width: 899px) {
          .desktop-nav {
            display: none !important;
          }
          .mobile-toggle {
            display: inline-flex !important;
          }
          .header-inner {
            padding: 0.55rem 1.15rem !important;
          }
          .header-brand-logo {
            height: 44px !important;
          }
        }
        @media (max-width: 420px) {
          .mobile-nav-info-grid {
            grid-template-columns: 1fr;
          }
        }
      `}</style>
    </header>
  )
}
