import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'

export interface TopbarProps {
  pageTitle?: string
  breadcrumbLabel?: string
  theme?: 'light' | 'dark'
  onToggleTheme?: () => void
  isMobileMenuOpen?: boolean
  onToggleMobileMenu?: () => void
  notificationsOpen?: boolean
  unreadNotifications?: number
  onToggleNotifications?: () => void
  isAlertsActive?: boolean
}

export function Topbar({
  pageTitle = 'Dashboard',
  breadcrumbLabel = 'Overview',
  theme = 'light',
  onToggleTheme,
  isMobileMenuOpen = false,
  onToggleMobileMenu,
  notificationsOpen = false,
  unreadNotifications = 0,
  onToggleNotifications,
  isAlertsActive = false,
}: TopbarProps) {
  const navigate = useNavigate()
  const [isProfileMenuOpen, setIsProfileMenuOpen] = useState(false)
  const profileMenuRef = useRef<HTMLDivElement>(null)
  const profileButtonRef = useRef<HTMLButtonElement>(null)

  useEffect(() => {
    if (!isProfileMenuOpen) {
      return
    }

    function handleMouseDown(event: MouseEvent) {
      const target = event.target as Node
      if (
        profileMenuRef.current &&
        !profileMenuRef.current.contains(target)
      ) {
        setIsProfileMenuOpen(false)
      }
    }

    function handleKeyDown(event: KeyboardEvent) {
      if (event.key === 'Escape') {
        setIsProfileMenuOpen(false)
        profileButtonRef.current?.focus()
      }
    }

    document.addEventListener('mousedown', handleMouseDown)
    document.addEventListener('keydown', handleKeyDown)
    return () => {
      document.removeEventListener('mousedown', handleMouseDown)
      document.removeEventListener('keydown', handleKeyDown)
    }
  }, [isProfileMenuOpen])

  function handleProfileNavigate(path: string) {
    setIsProfileMenuOpen(false)
    navigate(path)
  }

  return (
    <header className="admin-topbar">
      <div className="admin-topbar-inner">
        {/* Left: Mobile Menu Toggle + Breadcrumb & Page Title */}
        <div className="admin-topbar-start">
          <button
            type="button"
            className="admin-topbar-menu-btn"
            aria-label={isMobileMenuOpen ? 'Close navigation menu' : 'Open navigation menu'}
            aria-expanded={isMobileMenuOpen}
            aria-controls="admin-sidebar-drawer"
            onClick={onToggleMobileMenu}
          >
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
              <line x1="3" y1="6" x2="21" y2="6" />
              <line x1="3" y1="12" x2="21" y2="12" />
              <line x1="3" y1="18" x2="21" y2="18" />
            </svg>
          </button>

          <div className="admin-topbar-heading-group">
            <span className="admin-topbar-breadcrumb admin-topbar-breadcrumb-label">
              {breadcrumbLabel}
            </span>
            <div className="admin-topbar-title">{pageTitle}</div>
          </div>
        </div>

        {/* Right: Theme Toggle, Bell & Profile Dropdown */}
        <div className="admin-topbar-actions">
          {onToggleTheme && (
            <button
              type="button"
              className={`topbar-theme-icon-btn ${theme === 'dark' ? 'is-dark' : ''}`}
              onClick={onToggleTheme}
              aria-pressed={theme === 'dark'}
              title={
                theme === 'dark'
                  ? 'Dark Mode — Click for Light Mode'
                  : 'Light Mode — Click for Dark Mode'
              }
              aria-label={
                theme === 'dark'
                  ? 'Dark mode active, switch to light mode'
                  : 'Light mode active, switch to dark mode'
              }
            >
              <span className="topbar-theme-icon-wrap" aria-hidden="true">
                {theme === 'dark' ? (
                  <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
                  </svg>
                ) : (
                  <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <circle cx="12" cy="12" r="4" />
                    <path d="M12 2v2" />
                    <path d="M12 20v2" />
                    <path d="m4.93 4.93 1.41 1.41" />
                    <path d="m17.66 17.66 1.41 1.41" />
                    <path d="M2 12h2" />
                    <path d="M20 12h2" />
                    <path d="m6.34 17.66-1.41 1.41" />
                    <path d="m19.07 4.93-1.41 1.41" />
                  </svg>
                )}
              </span>
            </button>
          )}

          <button
            type="button"
            className={`admin-topbar-notification-btn${
              notificationsOpen || isAlertsActive ? ' is-active' : ''
            }${unreadNotifications > 0 ? ' has-unread' : ''}`}
            aria-expanded={notificationsOpen}
            aria-label={
              unreadNotifications > 0
                ? `Notifications (${unreadNotifications} unread)`
                : 'Notifications'
            }
            title="Notifications"
            onClick={() => {
              setIsProfileMenuOpen(false)
              if (onToggleNotifications) {
                onToggleNotifications()
              } else {
                navigate('/alerts')
              }
            }}
          >
            <span className="admin-topbar-bell-icon-wrap" aria-hidden="true">
              <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
                <path d="M13.73 21a2 2 0 0 1-3.46 0" />
              </svg>
            </span>
            {unreadNotifications > 0 ? (
              <span className="topbar-bell-badge" aria-hidden="true">
                {unreadNotifications > 99 ? '99+' : unreadNotifications}
              </span>
            ) : null}
          </button>

          <div className="admin-topbar-profile-wrapper" ref={profileMenuRef}>
            <button
              ref={profileButtonRef}
              type="button"
              className={`admin-topbar-profile${isProfileMenuOpen ? ' admin-topbar-profile--open' : ''}`}
              aria-label="Administrator profile menu"
              aria-haspopup="menu"
              aria-expanded={isProfileMenuOpen}
              aria-controls="admin-topbar-profile-menu"
              onClick={() => setIsProfileMenuOpen((prev) => !prev)}
            >
              <div className="admin-topbar-avatar" aria-hidden="true">
                AD
                <span className="admin-topbar-avatar-status" />
              </div>
              <div className="admin-topbar-profile-meta">
                <span className="admin-topbar-profile-name">Admin</span>
                <span className="admin-topbar-profile-role">Platform Admin</span>
              </div>
              <svg
                className="admin-topbar-profile-chevron"
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                aria-hidden="true"
              >
                <polyline points="6 9 12 15 18 9" />
              </svg>
            </button>

            {isProfileMenuOpen ? (
              <div
                id="admin-topbar-profile-menu"
                className="admin-topbar-profile-menu"
                role="menu"
                aria-label="Administrator account options"
              >
                <div className="admin-topbar-profile-menu-header">
                  <div className="admin-topbar-avatar" aria-hidden="true">
                    AD
                  </div>
                  <div className="admin-topbar-profile-menu-identity">
                    <span className="admin-topbar-profile-name">Admin</span>
                    <span className="admin-topbar-profile-role">
                      Platform Administrator
                    </span>
                    <span className="admin-topbar-profile-email">
                      admin@pashuarogya.in
                    </span>
                  </div>
                </div>

                <div className="admin-topbar-profile-menu-divider" role="separator" />

                <div className="admin-topbar-profile-menu-list">
                  <button
                    type="button"
                    role="menuitem"
                    className="admin-topbar-profile-menu-item"
                    onClick={() => handleProfileNavigate('/settings')}
                  >
                    <span className="admin-topbar-profile-menu-item-icon" aria-hidden="true">
                      <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <circle cx="12" cy="12" r="3" />
                        <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z" />
                      </svg>
                    </span>
                    <span>Admin Settings</span>
                  </button>
                </div>
              </div>
            ) : null}
          </div>
        </div>
      </div>
    </header>
  )
}
