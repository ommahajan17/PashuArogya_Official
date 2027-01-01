import { type ReactNode } from 'react'
import type {
  DataConnectionStatus,
  PharmacyProfile,
  PharmacyRoute,
  VerificationStatus,
} from '../../types/pharmacy'
import {
  BellIcon,
  GlobeIcon,
  LockIcon,
  MapPinIcon,
  UserIcon,
} from '../icons/PharmacyIcons'
import {
  LocationHoursView,
  type LocationHoursUpdateValues,
} from '../location-hours/LocationHours'
import { AccountSettingsSection } from './AccountSettingsSection'
import { NotificationPrefsSection } from './NotificationPrefsSection'
import { RegionalSettingsSection } from './RegionalSettingsSection'
import { SecuritySettingsSection } from './SecuritySettingsSection'

export type SettingsTab =
  | 'account'
  | 'location-hours'
  | 'security'
  | 'notifications'
  | 'regional'

interface SettingsViewProps {
  profile: PharmacyProfile | null
  authMode?: 'backend' | 'demo_local'
  username?: string
  verificationStatus: VerificationStatus
  connectionStatus: DataConnectionStatus
  activeTab: SettingsTab
  onTabChange: (tab: SettingsTab) => void
  onSaveLocationHours: (
    updates: LocationHoursUpdateValues,
  ) => Promise<{ ok: boolean; message: string }>
  onUpdateDemoCredentials?: (params: {
    currentPassword: string
    nextUsername?: string
    nextPassword?: string
  }) => Promise<{ ok: boolean; message: string }>
  onRefresh?: () => void
  onNavigate: (route: PharmacyRoute) => void
  onRequestLogout: () => void
}

const SETTINGS_GROUPS: Array<{
  title: string
  items: Array<{ id: SettingsTab; label: string; icon: ReactNode }>
}> = [
  {
    title: 'Pharmacy & Account',
    items: [
      { id: 'account', label: 'Account Settings', icon: <UserIcon size={16} /> },
      { id: 'location-hours', label: 'Location & Hours', icon: <MapPinIcon size={16} /> },
      { id: 'security', label: 'Security & Password', icon: <LockIcon size={16} /> },
    ],
  },
  {
    title: 'Preferences',
    items: [
      { id: 'notifications', label: 'Notifications', icon: <BellIcon size={16} /> },
      { id: 'regional', label: 'Language & Regional', icon: <GlobeIcon size={16} /> },
    ],
  },
]

export function SettingsView({
  profile,
  authMode,
  username,
  verificationStatus,
  connectionStatus,
  activeTab,
  onTabChange,
  onSaveLocationHours,
  onUpdateDemoCredentials,
  onRefresh,
  onNavigate,
  onRequestLogout,
}: SettingsViewProps) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      <div className="settings-layout">
        {/* Grouped Settings Navigation */}
        <nav className="settings-nav-card" aria-label="Settings Categories">
          {SETTINGS_GROUPS.map((group) => (
            <div key={group.title} className="settings-nav-group">
              <div className="settings-nav-group-label">{group.title}</div>
              {group.items.map((tab) => {
                const isActive = activeTab === tab.id
                return (
                  <button
                    key={tab.id}
                    type="button"
                    className={`settings-nav-btn ${isActive ? 'is-active' : ''}`}
                    aria-current={isActive ? 'page' : undefined}
                    onClick={() => onTabChange(tab.id)}
                  >
                    <span className="settings-nav-icon" aria-hidden="true">
                      {tab.icon}
                    </span>
                    <span>{tab.label}</span>
                  </button>
                )
              })}
            </div>
          ))}
        </nav>

        {/* Active Settings Content Area */}
        <div>
          {activeTab === 'account' && (
            <AccountSettingsSection
              profile={profile}
              username={username}
              verificationStatus={verificationStatus}
              onNavigate={onNavigate}
            />
          )}

          {activeTab === 'location-hours' && (
            <LocationHoursView
              profile={profile}
              connectionStatus={connectionStatus}
              onSaveLocationHours={onSaveLocationHours}
              onRefresh={onRefresh}
            />
          )}

          {activeTab === 'security' && (
            <SecuritySettingsSection
              authMode={authMode}
              currentUsername={username}
              onUpdateDemoCredentials={onUpdateDemoCredentials}
              onRequestLogout={onRequestLogout}
            />
          )}

          {activeTab === 'notifications' && (
            <NotificationPrefsSection
              connectionStatus={connectionStatus}
              onNavigate={onNavigate}
            />
          )}

          {activeTab === 'regional' && (
            <RegionalSettingsSection connectionStatus={connectionStatus} />
          )}
        </div>
      </div>
    </div>
  )
}
