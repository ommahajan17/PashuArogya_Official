import { useEffect, type ReactNode } from 'react'
import type {
  DashboardSummary,
  PharmacyProfile,
  PharmacyRoute,
} from '../types/pharmacy'
import {
  ChatRequestIcon,
  ClipboardRxIcon,
  ClockIcon,
  CloseIcon,
  DashboardGridIcon,
  InventoryBoxIcon,
  PillIcon,
  SettingsGearIcon,
  TrendingUpIcon,
} from './icons/PharmacyIcons'

interface PharmacySidebarProps {
  activeRoute: PharmacyRoute
  unreadNotifications?: number
  summary?: DashboardSummary
  profile?: PharmacyProfile | null
  pendingInquiriesCount?: number
  pendingPrescriptionsCount?: number
  salesCount?: number
  isOpen: boolean
  onClose: () => void
  onNavigate: (route: PharmacyRoute) => void
  onToggleStoreOpen?: (nextOpen: boolean) => void
  onRequestLogout?: () => void
}

interface SidebarNavItem {
  id: PharmacyRoute
  label: string
  icon: ReactNode
}

const MAIN_NAV_ITEMS: SidebarNavItem[] = [
  { id: 'dashboard', label: 'Dashboard', icon: <DashboardGridIcon size={18} /> },
  { id: 'farmer-requests', label: 'Farmer Requests', icon: <ChatRequestIcon size={18} /> },
  { id: 'prescriptions', label: 'Vet Prescriptions', icon: <ClipboardRxIcon size={18} /> },
  { id: 'medicines', label: 'Medicines', icon: <PillIcon size={18} /> },
  { id: 'inventory', label: 'Inventory', icon: <InventoryBoxIcon size={18} /> },
  { id: 'sales', label: 'Sales', icon: <TrendingUpIcon size={18} /> },
]

export function PharmacySidebar({
  activeRoute,
  summary,
  profile,
  pendingInquiriesCount = 0,
  pendingPrescriptionsCount = 0,
  salesCount = 0,
  isOpen,
  onClose,
  onNavigate,
  onToggleStoreOpen,
}: PharmacySidebarProps) {
  useEffect(() => {
    if (!isOpen) return
    function handleKeyDown(event: KeyboardEvent) {
      if (event.key === 'Escape') {
        onClose()
      }
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [isOpen, onClose])

  function handleItemSelect(route: PharmacyRoute) {
    onNavigate(route)
    onClose()
  }

  const isSettingsActive =
    activeRoute === 'settings' || activeRoute === 'location-hours'

  const lowStockCount = summary?.lowStockCount ?? 0
  const outOfStockCount = summary?.outOfStockCount ?? 0
  const stockAlertsCount = lowStockCount + outOfStockCount
  const isTemporarilyClosed = Boolean(profile?.temporaryClosure?.isTemporarilyClosed)
  const storeLocation = [profile?.villageOrTown, profile?.district].filter(Boolean).join(', ')

  function getNavBadge(id: PharmacyRoute): { count: number; tone: 'neutral' | 'warn' | 'alert' } | null {
    if (id === 'medicines' && summary?.totalMedicines != null && summary.totalMedicines > 0) {
      return { count: summary.totalMedicines, tone: 'neutral' }
    }
    if (id === 'inventory' && stockAlertsCount > 0) {
      return { count: stockAlertsCount, tone: 'warn' }
    }
    if (id === 'farmer-requests' && pendingInquiriesCount > 0) {
      return { count: pendingInquiriesCount, tone: 'alert' }
    }
    if (id === 'prescriptions' && pendingPrescriptionsCount > 0) {
      return { count: pendingPrescriptionsCount, tone: 'alert' }
    }
    if (id === 'sales' && salesCount > 0) {
      return { count: salesCount, tone: 'neutral' }
    }
    return null
  }

  return (
    <>
      {isOpen && (
        <div
          className="sidebar-backdrop"
          onClick={onClose}
          aria-hidden="true"
        />
      )}

      <aside
        className={`pharmacy-sidebar ${isOpen ? 'is-open' : ''}`}
        aria-label="Veterinary Pharmacy Navigation"
      >
        <div className="sidebar-brand">
          <div className="sidebar-logo-ring">
            <img
              src="/images/logo-mark.png"
              alt="PashuArogya Official Logo"
              className="sidebar-logo-img"
            />
          </div>
          <div className="sidebar-brand-text">
            <span className="sidebar-brand-name">PashuArogya</span>
            <span className="sidebar-brand-role">Veterinary Pharmacy</span>
          </div>
          {isOpen && (
            <button
              type="button"
              onClick={onClose}
              aria-label="Close navigation menu"
              style={{
                marginLeft: 'auto',
                color: '#d8f3dc',
                padding: '4px',
                borderRadius: '6px',
              }}
            >
              <CloseIcon size={18} />
            </button>
          )}
        </div>

        <nav className="sidebar-scroll-area" aria-label="Main Menu">
          <div className="sidebar-section-label">Main Menu</div>
          <ul className="sidebar-nav-list">
            {MAIN_NAV_ITEMS.map((item) => {
              const isActive = activeRoute === item.id
              const badge = getNavBadge(item.id)
              return (
                <li key={item.id}>
                  <button
                    type="button"
                    className={`sidebar-nav-btn ${isActive ? 'is-active' : ''}`}
                    aria-current={isActive ? 'page' : undefined}
                    onClick={() => handleItemSelect(item.id)}
                  >
                    <span className="sidebar-nav-btn-left">
                      <span className="sidebar-nav-icon">{item.icon}</span>
                      <span>{item.label}</span>
                    </span>
                    {badge && (
                      <span className={`sidebar-nav-pill tone-${badge.tone}`}>
                        {badge.count}
                      </span>
                    )}
                  </button>
                </li>
              )
            })}
          </ul>

          {profile && (
            <div className="sidebar-widgets">
              <div className="sidebar-store-card">
                {onToggleStoreOpen && (
                  <div className="sidebar-open-toggle-row">
                    <span className="sidebar-open-toggle-label">Medical Status</span>
                    <button
                      type="button"
                      role="switch"
                      aria-checked={!isTemporarilyClosed}
                      aria-label={
                        isTemporarilyClosed
                          ? 'Medical is closed. Switch on to mark Open'
                          : 'Medical is open. Switch off to mark Closed'
                      }
                      className={`sidebar-open-switch ${!isTemporarilyClosed ? 'is-on' : ''}`}
                      onClick={() => onToggleStoreOpen(isTemporarilyClosed)}
                    >
                      <span className="sidebar-open-switch-thumb" />
                    </button>
                  </div>
                )}
                <div className="sidebar-store-status-row">
                  <span
                    className={`sidebar-live-dot ${isTemporarilyClosed ? 'is-closed' : ''}`}
                    aria-hidden="true"
                  />
                  <span
                    className={`sidebar-store-status-text ${isTemporarilyClosed ? 'is-closed' : ''}`}
                  >
                    {isTemporarilyClosed ? 'Closed Now' : 'Open Today'}
                  </span>
                  {profile.emergencyAvailable && (
                    <span className="sidebar-emergency-pill">24/7</span>
                  )}
                </div>
                <div className="sidebar-store-name">{profile.pharmacyName}</div>
                {storeLocation && (
                  <div className="sidebar-store-meta">{storeLocation}</div>
                )}
                {profile.operatingHours && (
                  <div className="sidebar-store-hours">
                    <span className="sidebar-store-hours-icon">
                      <ClockIcon size={12} />
                    </span>
                    <div className="sidebar-store-hours-list">
                      {profile.operatingHours
                        .split('|')
                        .map((segment) => segment.trim())
                        .filter(Boolean)
                        .map((segment) => {
                          const colonIdx = segment.indexOf(':')
                          if (colonIdx > 0) {
                            const day = segment.slice(0, colonIdx).trim()
                            const time = segment.slice(colonIdx + 1).trim()
                            return (
                              <div key={segment} className="sidebar-store-hour-row">
                                <span className="sidebar-store-hour-day">{day}</span>
                                <span className="sidebar-store-hour-time">{time}</span>
                              </div>
                            )
                          }
                          return (
                            <div key={segment} className="sidebar-store-hour-row">
                              <span>{segment}</span>
                            </div>
                          )
                        })}
                    </div>
                  </div>
                )}
              </div>
            </div>
          )}
        </nav>

        <div className="sidebar-footer">
          <button
            type="button"
            className={`sidebar-nav-btn ${isSettingsActive ? 'is-active' : ''}`}
            aria-current={isSettingsActive ? 'page' : undefined}
            onClick={() => handleItemSelect('settings')}
          >
            <span className="sidebar-nav-btn-left">
              <span className="sidebar-nav-icon">
                <SettingsGearIcon size={18} />
              </span>
              <span>Settings</span>
            </span>
          </button>
        </div>
      </aside>
    </>
  )
}
