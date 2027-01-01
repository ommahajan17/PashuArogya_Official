import type { ReactNode } from 'react'
import { NavLink, useLocation } from 'react-router-dom'

export type SidebarItemId =
  | 'dashboard'
  | 'users'
  | 'animals'
  | 'health-cases'
  | 'veterinary'
  | 'goshala'
  | 'pharmacy'
  | 'verification'
  | 'inquiries'
  | 'settings'

export interface SidebarNavItem {
  id: SidebarItemId
  label: string
  to: string
  aliasPaths?: readonly string[]
  icon: ReactNode
}

export interface SidebarNavSection {
  title: string
  items: SidebarNavItem[]
}

export interface SidebarProps {
  isMobileOpen?: boolean
  onCloseMobile?: () => void
}

const SIDEBAR_SECTIONS: readonly SidebarNavSection[] = [
  {
    title: 'Overview',
    items: [
      {
        id: 'dashboard',
        label: 'Dashboard',
        to: '/',
        aliasPaths: ['/dashboard'],
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <rect x="3" y="3" width="7" height="7" rx="1.5" />
            <rect x="14" y="3" width="7" height="7" rx="1.5" />
            <rect x="14" y="14" width="7" height="7" rx="1.5" />
            <rect x="3" y="14" width="7" height="7" rx="1.5" />
          </svg>
        ),
      },
      {
        id: 'verification',
        label: 'Verification Center',
        to: '/verification',
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
            <path d="m9 12 2 2 4-4" />
          </svg>
        ),
      },
      {
        id: 'inquiries',
        label: 'Inquiries',
        to: '/inquiries',
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z" />
          </svg>
        ),
      },
    ],
  },
  {
    title: 'Management',
    items: [
      {
        id: 'users',
        label: 'Farmers',
        to: '/farmers',
        aliasPaths: ['/users'],
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
            <circle cx="9" cy="7" r="4" />
            <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
            <path d="M16 3.13a4 4 0 0 1 0 7.75" />
          </svg>
        ),
      },
      {
        id: 'animals',
        label: 'Animals',
        to: '/animals',
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <path d="M10 5.172C10 3.782 8.423 2.679 6.5 3c-2.823.47-4.113 6.006-4 7 .08.703 1.725 1.722 3.656 1 1.261-.472 1.96-1.45 2.344-2.5" />
            <path d="M14.267 5.172c0-1.39 1.577-2.493 3.5-2.172 2.823.47 4.113 6.006 4 7-.08.703-1.725 1.722-3.656 1-1.261-.472-1.855-1.45-2.239-2.5" />
            <path d="M8 14v.5" />
            <path d="M16 14v.5" />
            <path d="M11.25 16.25h1.5L12 17l-.75-.75Z" />
            <path d="M4.42 11.247A13.152 13.152 0 0 0 4 14.556C4 18.728 7.582 21 12 21s8-2.272 8-6.444c0-1.061-.162-2.2-.493-3.309" />
          </svg>
        ),
      },
      {
        id: 'health-cases',
        label: 'Health Cases',
        to: '/health-cases',
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <path d="M22 12h-4l-3 9L9 3l-3 9H2" />
          </svg>
        ),
      },
      {
        id: 'veterinary',
        label: 'Veterinary',
        to: '/veterinarians',
        aliasPaths: ['/veterinary'],
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <path d="M4.8 2.3A.3.3 0 1 0 5 2H4a2 2 0 0 0-2 2v5a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6V4a2 2 0 0 0-2-2h-1a.2.2 0 1 0 .3.3" />
            <path d="M8 15v1a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6v-4" />
            <circle cx="20" cy="10" r="2" />
          </svg>
        ),
      },
      {
        id: 'goshala',
        label: 'Goshala',
        to: '/goshalas',
        aliasPaths: ['/goshala'],
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <path d="M3 21h18" />
            <path d="M5 21V10l7-6 7 6v11" />
            <path d="M9 21v-6a3 3 0 0 1 6 0v6" />
          </svg>
        ),
      },
      {
        id: 'pharmacy',
        label: 'Pharmacy',
        to: '/pharmacies',
        aliasPaths: ['/pharmacy'],
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <rect x="4" y="5" width="16" height="16" rx="2" />
            <path d="M9 2h6v3H9z" />
            <path d="M12 10v6" />
            <path d="M9 13h6" />
          </svg>
        ),
      },
    ],
  },
  {
    title: 'System',
    items: [
      {
        id: 'settings',
        label: 'Settings',
        to: '/settings',
        icon: (
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <circle cx="12" cy="12" r="3" />
            <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z" />
          </svg>
        ),
      },
    ],
  },
]

export function Sidebar({
  isMobileOpen = false,
  onCloseMobile,
}: SidebarProps) {
  const location = useLocation()
  const normalizedPathname =
    location.pathname.length > 1 && location.pathname.endsWith('/')
      ? location.pathname.slice(0, -1)
      : location.pathname

  return (
    <aside
      id="admin-sidebar-drawer"
      aria-label="Primary sidebar"
      className={`admin-sidebar${isMobileOpen ? ' is-mobile-open' : ''}`}
    >
      <div className="admin-sidebar-brand">
        <div className="admin-sidebar-brand-group">
          <div className="admin-sidebar-logo-ring">
            <img
              src="/images/logo-mark.png"
              alt="PashuArogya Official Logo"
              className="admin-sidebar-logo-img"
            />
          </div>
          <div className="admin-sidebar-brand-text">
            <span className="admin-sidebar-brand-name">PashuArogya</span>
            <span className="admin-sidebar-brand-role">Platform Admin</span>
          </div>
        </div>

        <button
          type="button"
          className="admin-sidebar-close-btn"
          aria-label="Close navigation menu"
          onClick={onCloseMobile}
        >
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <line x1="18" y1="6" x2="6" y2="18" />
            <line x1="6" y1="6" x2="18" y2="18" />
          </svg>
        </button>
      </div>

      <nav className="admin-sidebar-nav" aria-label="Admin navigation">
        {SIDEBAR_SECTIONS.map((section) => (
          <div key={section.title} className="admin-sidebar-section">
            <div className="admin-sidebar-section-title">
              {section.title}
            </div>
            <ul className="admin-sidebar-list">
              {section.items.map((item) => {
                const isAliasActive = Boolean(
                  item.aliasPaths?.includes(normalizedPathname),
                )
                return (
                  <li key={item.id} className="admin-sidebar-item">
                    <NavLink
                      to={item.to}
                      end={item.to === '/'}
                      aria-current={isAliasActive ? 'page' : undefined}
                      className={({ isActive }) =>
                        `admin-sidebar-link${isActive || isAliasActive ? ' is-active' : ''}`
                      }
                      onClick={() => {
                        if (onCloseMobile) {
                          onCloseMobile()
                        }
                      }}
                    >
                      <span className="admin-sidebar-icon">{item.icon}</span>
                      <span className="admin-sidebar-label">{item.label}</span>
                    </NavLink>
                  </li>
                )
              })}
            </ul>
          </div>
        ))}
      </nav>
    </aside>
  )
}
