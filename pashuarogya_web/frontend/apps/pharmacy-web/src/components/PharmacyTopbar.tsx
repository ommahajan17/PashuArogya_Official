import { useEffect, useRef, useState } from 'react'
import type { PharmacyProfile, PharmacyRoute } from '../types/pharmacy'
import {
  BellIcon,
  ChevronDownIcon,
  CloseIcon,
  HelpCircleIcon,
  LogoutIcon,
  MenuIcon,
  MoonIcon,
  SearchIcon,
  SettingsGearIcon,
  StoreIcon,
  SunIcon,
} from './icons/PharmacyIcons'

export type AppThemeMode = 'light' | 'dark'

interface PharmacyTopbarProps {
  profile: PharmacyProfile | null
  activeRoute?: PharmacyRoute
  theme?: AppThemeMode
  notificationsOpen?: boolean
  unreadNotifications: number
  searchQuery: string
  onSetTheme?: (mode: AppThemeMode) => void
  onSearchChange: (value: string) => void
  onSearchSubmit: (value: string) => void
  onToggleSidebar: () => void
  onToggleNotifications?: () => void
  onNavigate: (route: PharmacyRoute) => void
  onRequestLogout: () => void
}

export function PharmacyTopbar({
  profile,
  activeRoute,
  theme = 'light',
  notificationsOpen = false,
  unreadNotifications,
  searchQuery,
  onSetTheme,
  onSearchChange,
  onSearchSubmit,
  onToggleSidebar,
  onToggleNotifications,
  onNavigate,
  onRequestLogout,
}: PharmacyTopbarProps) {
  const [dropdownOpen, setDropdownOpen] = useState(false)
  const dropdownRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (!dropdownOpen) return
    function handleOutsideClick(event: MouseEvent) {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target as Node)) {
        setDropdownOpen(false)
      }
    }
    function handleEscape(event: KeyboardEvent) {
      if (event.key === 'Escape') {
        setDropdownOpen(false)
      }
    }
    document.addEventListener('mousedown', handleOutsideClick)
    window.addEventListener('keydown', handleEscape)
    return () => {
      document.removeEventListener('mousedown', handleOutsideClick)
      window.removeEventListener('keydown', handleEscape)
    }
  }, [dropdownOpen])

  const displayName = profile?.pharmacyName || 'Pharmacy Account'
  const displayRole = profile?.accountRole || 'Veterinary Pharmacy'
  const isStoreClosed = Boolean(profile?.temporaryClosure?.isTemporarilyClosed)

  return (
    <header className="pharmacy-topbar">
      <div className="topbar-left">
        <button
          type="button"
          className="topbar-menu-btn"
          onClick={onToggleSidebar}
          aria-label="Open navigation menu"
        >
          <MenuIcon size={20} />
        </button>

        <form
          className="topbar-search-form"
          role="search"
          onSubmit={(e) => {
            e.preventDefault()
            onSearchSubmit(searchQuery)
          }}
        >
          <span className="topbar-search-icon">
            <SearchIcon size={17} />
          </span>
          <input
            type="search"
            className="topbar-search-input"
            placeholder="Search medicines..."
            aria-label="Search medicines"
            value={searchQuery}
            onChange={(e) => onSearchChange(e.target.value)}
          />
          {searchQuery && (
            <button
              type="button"
              className="topbar-search-clear"
              aria-label="Clear medicine search"
              onClick={() => onSearchChange('')}
            >
              <CloseIcon size={13} />
            </button>
          )}
        </form>
      </div>

      <div className="topbar-right">
        {onSetTheme && (
          <button
            type="button"
            className={`topbar-theme-icon-btn ${theme === 'dark' ? 'is-dark' : ''}`}
            onClick={() => onSetTheme(theme === 'dark' ? 'light' : 'dark')}
            aria-pressed={theme === 'dark'}
            title={theme === 'dark' ? 'Dark Mode — Click for Light Mode' : 'Light Mode — Click for Dark Mode'}
            aria-label={
              theme === 'dark' ? 'Dark mode active, switch to light mode' : 'Light mode active, switch to dark mode'
            }
          >
            <span className="topbar-theme-icon-wrap" aria-hidden="true">
              {theme === 'dark' ? <MoonIcon size={19} /> : <SunIcon size={19} />}
            </span>
          </button>
        )}

        <button
          type="button"
          className={`topbar-bell-btn ${
            notificationsOpen || activeRoute === 'notifications' ? 'is-active' : ''
          } ${unreadNotifications > 0 ? 'has-unread' : ''}`}
          title="Notifications"
          aria-expanded={notificationsOpen}
          aria-label={
            unreadNotifications > 0
              ? `Notifications (${unreadNotifications} unread)`
              : 'Notifications'
          }
          onClick={() => {
            setDropdownOpen(false)
            if (onToggleNotifications) {
              onToggleNotifications()
            } else {
              onNavigate('notifications')
            }
          }}
        >
          <span className="topbar-bell-icon-wrap" aria-hidden="true">
            <BellIcon size={19} />
          </span>
          {unreadNotifications > 0 && (
            <span className="topbar-bell-badge" aria-hidden="true">
              {unreadNotifications > 99 ? '99+' : unreadNotifications}
            </span>
          )}
        </button>

        <div className="topbar-profile-wrapper" ref={dropdownRef}>
          <button
            type="button"
            className={`topbar-profile-btn ${dropdownOpen ? 'is-open' : ''}`}
            aria-expanded={dropdownOpen}
            aria-haspopup="menu"
            onClick={() => setDropdownOpen((prev) => !prev)}
          >
            <span className="topbar-avatar" aria-hidden="true">
              <StoreIcon size={17} />
              <span
                className={`topbar-avatar-status ${isStoreClosed ? 'is-closed' : ''}`}
              />
            </span>
            <span className="topbar-profile-info">
              <span className="topbar-profile-name">{displayName}</span>
              <span className="topbar-profile-role">{displayRole}</span>
            </span>
            <span
              className={`topbar-profile-chevron ${dropdownOpen ? 'is-open' : ''}`}
              aria-hidden="true"
            >
              <ChevronDownIcon size={15} />
            </span>
          </button>

          {dropdownOpen && (
            <div className="topbar-dropdown-menu" role="menu">
              <div className="topbar-dropdown-header">
                <span className="topbar-dropdown-avatar" aria-hidden="true">
                  <StoreIcon size={16} />
                </span>
                <div style={{ minWidth: 0 }}>
                  <div className="topbar-dropdown-name">{displayName}</div>
                  <div className="topbar-dropdown-role">
                    {profile?.email || displayRole}
                  </div>
                </div>
              </div>
              <button
                type="button"
                role="menuitem"
                className="topbar-dropdown-item"
                onClick={() => {
                  setDropdownOpen(false)
                  onNavigate('pharmacy-profile')
                }}
              >
                <span className="topbar-dropdown-item-icon" aria-hidden="true">
                  <StoreIcon size={15} />
                </span>
                <span>Pharmacy Profile</span>
              </button>
              <button
                type="button"
                role="menuitem"
                className="topbar-dropdown-item"
                onClick={() => {
                  setDropdownOpen(false)
                  onNavigate('settings')
                }}
              >
                <span className="topbar-dropdown-item-icon" aria-hidden="true">
                  <SettingsGearIcon size={15} />
                </span>
                <span>Settings</span>
              </button>
              <button
                type="button"
                role="menuitem"
                className="topbar-dropdown-item"
                onClick={() => {
                  setDropdownOpen(false)
                  onNavigate('help-support')
                }}
              >
                <span className="topbar-dropdown-item-icon" aria-hidden="true">
                  <HelpCircleIcon size={15} />
                </span>
                <span>Help &amp; Support</span>
              </button>
              <div className="topbar-dropdown-divider" role="separator" />
              <button
                type="button"
                role="menuitem"
                className="topbar-dropdown-item is-danger"
                onClick={() => {
                  setDropdownOpen(false)
                  onRequestLogout()
                }}
              >
                <span className="topbar-dropdown-item-icon is-danger" aria-hidden="true">
                  <LogoutIcon size={15} />
                </span>
                <span>Logout</span>
              </button>
            </div>
          )}
        </div>
      </div>
    </header>
  )
}

