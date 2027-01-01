import { type FormEvent, type KeyboardEvent, type ReactNode, useState } from 'react'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import {
  ADMIN_ACCOUNT_SUMMARY,
  DEFAULT_GENERAL_SETTINGS,
  DEFAULT_NOTIFICATION_PREFERENCES,
  type GeneralSettingsFormValues,
  LANGUAGE_OPTIONS,
  NOTIFICATION_PREFERENCE_ITEMS,
  type NotificationPreferencesState,
} from './settingsData'

type SettingsTabId = 'general' | 'notifications'

interface SettingsTabConfig {
  id: SettingsTabId
  label: string
  subtitle: string
  icon: ReactNode
}

const SETTINGS_TABS: readonly SettingsTabConfig[] = [
  {
    id: 'general',
    label: 'Account',
    subtitle: 'Contact details & language',
    icon: (
      <svg
        width="17"
        height="17"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
      >
        <circle cx="12" cy="12" r="3" />
        <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z" />
      </svg>
    ),
  },
  {
    id: 'notifications',
    label: 'Notifications',
    subtitle: 'Alerts & daily summary toggles',
    icon: (
      <svg
        width="17"
        height="17"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
      >
        <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
        <path d="M13.73 21a2 2 0 0 1-3.46 0" />
      </svg>
    ),
  },
]

interface GeneralSettingsErrors {
  platformName?: string
  contactEmail?: string
  supportPhone?: string
}

export function AdminSettingsPage() {
  const [activeTab, setActiveTab] = useState<SettingsTabId>('general')
  const [generalSettings, setGeneralSettings] =
    useState<GeneralSettingsFormValues>(DEFAULT_GENERAL_SETTINGS)
  const [notificationPrefs, setNotificationPrefs] =
    useState<NotificationPreferencesState>(DEFAULT_NOTIFICATION_PREFERENCES)
  const [errors, setErrors] = useState<GeneralSettingsErrors>({})
  const [savedNotice, setSavedNotice] = useState<string | null>(null)

  function validateForm(
    values: GeneralSettingsFormValues
  ): GeneralSettingsErrors {
    const nextErrors: GeneralSettingsErrors = {}

    if (!values.platformName.trim()) {
      nextErrors.platformName = 'Platform Name is required.'
    }

    const trimmedEmail = values.contactEmail.trim()
    if (!trimmedEmail) {
      nextErrors.contactEmail = 'Admin Email is required.'
    } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmedEmail)) {
      nextErrors.contactEmail = 'Please enter a valid email address.'
    }

    if (!values.supportPhone.trim()) {
      nextErrors.supportPhone = 'Support Phone is required.'
    }

    return nextErrors
  }

  function handleSaveGeneral(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const validationErrors = validateForm(generalSettings)
    setErrors(validationErrors)

    if (Object.keys(validationErrors).length > 0) {
      setSavedNotice(null)
      return
    }

    setSavedNotice('Settings saved.')
  }

  function handleResetGeneral() {
    setGeneralSettings(DEFAULT_GENERAL_SETTINGS)
    setErrors({})
    setSavedNotice('Settings restored to defaults.')
  }

  function handleTogglePreference(key: keyof NotificationPreferencesState) {
    setNotificationPrefs((prev) => ({
      ...prev,
      [key]: !prev[key],
    }))
    setSavedNotice(null)
  }

  function handleSaveNotifications() {
    setSavedNotice('Notification preferences saved.')
  }

  function handleResetNotifications() {
    setNotificationPrefs(DEFAULT_NOTIFICATION_PREFERENCES)
    setSavedNotice('Notification preferences restored to defaults.')
  }

  function handleTabKeyDown(
    event: KeyboardEvent<HTMLButtonElement>,
    index: number
  ) {
    let targetTab: SettingsTabConfig | null = null
    if (event.key === 'ArrowDown' || event.key === 'ArrowRight') {
      targetTab = SETTINGS_TABS[(index + 1) % SETTINGS_TABS.length]
    } else if (event.key === 'ArrowUp' || event.key === 'ArrowLeft') {
      targetTab =
        SETTINGS_TABS[
          (index - 1 + SETTINGS_TABS.length) % SETTINGS_TABS.length
        ]
    } else if (event.key === 'Home') {
      targetTab = SETTINGS_TABS[0]
    } else if (event.key === 'End') {
      targetTab = SETTINGS_TABS[SETTINGS_TABS.length - 1]
    }

    if (targetTab) {
      event.preventDefault()
      setActiveTab(targetTab.id)
      setSavedNotice(null)
      document.getElementById(`settings-tab-${targetTab.id}`)?.focus()
    }
  }

  const enabledNotificationsCount =
    Object.values(notificationPrefs).filter(Boolean).length

  return (
    <div className="dashboard-page">
      <PageHeader title="Admin Settings" />

      <div className="settings-shell">
        {/* Left Sidebar: Single Admin Profile + Neat Section Tabs */}
        <aside className="settings-sidebar" aria-label="Settings navigation">
          <div className="settings-profile-card">
            <div className="settings-profile-card__banner" aria-hidden="true" />
            <div className="settings-profile-card__body">
              <div className="settings-profile-card__avatar-row">
                <div
                  className="settings-profile-card__avatar"
                  aria-hidden="true"
                >
                  AD
                </div>
                <StatusBadge
                  label={`${ADMIN_ACCOUNT_SUMMARY.totalAdmins} Admin`}
                  variant="success"
                />
              </div>
              <h2 className="settings-profile-card__name">
                {ADMIN_ACCOUNT_SUMMARY.name}
              </h2>
              <p className="settings-profile-card__role">
                {ADMIN_ACCOUNT_SUMMARY.role}
              </p>
              <p className="settings-profile-card__email">
                {generalSettings.contactEmail}
              </p>
            </div>
          </div>

          <nav
            className="settings-nav-card"
            role="tablist"
            aria-label="Settings categories"
          >
            {SETTINGS_TABS.map((tab, index) => {
              const isActive = activeTab === tab.id
              return (
                <button
                  key={tab.id}
                  id={`settings-tab-${tab.id}`}
                  type="button"
                  role="tab"
                  aria-selected={isActive}
                  aria-controls={`settings-panel-${tab.id}`}
                  tabIndex={isActive ? 0 : -1}
                  className={`settings-nav-btn${isActive ? ' is-active' : ''}`}
                  onClick={() => {
                    setActiveTab(tab.id)
                    setSavedNotice(null)
                  }}
                  onKeyDown={(event) => handleTabKeyDown(event, index)}
                >
                  <span className="settings-nav-btn__icon">{tab.icon}</span>
                  <span className="settings-nav-btn__text">
                    <span className="settings-nav-btn__label">{tab.label}</span>
                    <span className="settings-nav-btn__sub">{tab.subtitle}</span>
                  </span>
                </button>
              )
            })}
          </nav>
        </aside>

        {/* Right Main Settings Panel */}
        <div className="settings-content">
          {savedNotice ? (
            <div
              className="settings-toast"
              role="status"
              aria-live="polite"
            >
              <span className="settings-toast__dot" aria-hidden="true" />
              <span className="settings-toast__text">{savedNotice}</span>
              <button
                type="button"
                className="settings-toast__close"
                aria-label="Dismiss notification"
                onClick={() => setSavedNotice(null)}
              >
                ×
              </button>
            </div>
          ) : null}

          {/* Tab 1: General Settings */}
          {activeTab === 'general' ? (
            <section
              id="settings-panel-general"
              role="tabpanel"
              aria-labelledby="settings-tab-general"
              className="settings-panel-card"
            >
              <div className="settings-panel-card__header">
                <span className="settings-panel-card__icon" aria-hidden="true">
                  {SETTINGS_TABS[0].icon}
                </span>
                <div>
                  <h2 className="settings-panel-card__title">
                    Account &amp; Contact
                  </h2>
                  <p className="settings-panel-card__subtitle">
                    Manage portal identity, admin contact details, and display language.
                  </p>
                </div>
              </div>

              <form onSubmit={handleSaveGeneral} noValidate>
                <div className="settings-panel-card__body">
                  <div className="settings-form-grid">
                    <div className="form-field">
                      <label
                        htmlFor="settings-platform-name"
                        className="form-label"
                      >
                        Platform Name
                      </label>
                      <input
                        id="settings-platform-name"
                        type="text"
                        className="form-input"
                        value={generalSettings.platformName}
                        aria-required="true"
                        aria-invalid={errors.platformName ? 'true' : 'false'}
                        onChange={(event) => {
                          setGeneralSettings((prev) => ({
                            ...prev,
                            platformName: event.target.value,
                          }))
                        }}
                      />
                      {errors.platformName ? (
                        <span className="form-error" role="alert">
                          {errors.platformName}
                        </span>
                      ) : null}
                    </div>

                    <div className="form-field">
                      <label
                        htmlFor="settings-contact-email"
                        className="form-label"
                      >
                        Admin Email
                      </label>
                      <input
                        id="settings-contact-email"
                        type="email"
                        className="form-input"
                        value={generalSettings.contactEmail}
                        aria-required="true"
                        aria-invalid={errors.contactEmail ? 'true' : 'false'}
                        onChange={(event) => {
                          setGeneralSettings((prev) => ({
                            ...prev,
                            contactEmail: event.target.value,
                          }))
                        }}
                      />
                      {errors.contactEmail ? (
                        <span className="form-error" role="alert">
                          {errors.contactEmail}
                        </span>
                      ) : null}
                    </div>

                    <div className="form-field">
                      <label
                        htmlFor="settings-support-phone"
                        className="form-label"
                      >
                        Support Phone
                      </label>
                      <input
                        id="settings-support-phone"
                        type="tel"
                        className="form-input"
                        value={generalSettings.supportPhone}
                        aria-required="true"
                        aria-invalid={errors.supportPhone ? 'true' : 'false'}
                        onChange={(event) => {
                          setGeneralSettings((prev) => ({
                            ...prev,
                            supportPhone: event.target.value,
                          }))
                        }}
                      />
                      {errors.supportPhone ? (
                        <span className="form-error" role="alert">
                          {errors.supportPhone}
                        </span>
                      ) : null}
                    </div>

                    <div className="form-field">
                      <label
                        htmlFor="settings-default-language"
                        className="form-label"
                      >
                        Default Language
                      </label>
                      <select
                        id="settings-default-language"
                        className="form-select"
                        value={generalSettings.defaultLanguage}
                        onChange={(event) => {
                          setGeneralSettings((prev) => ({
                            ...prev,
                            defaultLanguage: event.target.value,
                          }))
                        }}
                      >
                        {LANGUAGE_OPTIONS.map((language) => (
                          <option key={language} value={language}>
                            {language}
                          </option>
                        ))}
                      </select>
                    </div>
                  </div>
                </div>

                <div className="settings-panel-card__footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={handleResetGeneral}
                  >
                    Reset
                  </button>
                  <button type="submit" className="btn btn-primary">
                    Save Changes
                  </button>
                </div>
              </form>
            </section>
          ) : null}

          {/* Tab 2: Notifications */}
          {activeTab === 'notifications' ? (
            <section
              id="settings-panel-notifications"
              role="tabpanel"
              aria-labelledby="settings-tab-notifications"
              className="settings-panel-card"
            >
              <div className="settings-panel-card__header settings-panel-card__header--split">
                <div className="settings-panel-card__header-left">
                  <span
                    className="settings-panel-card__icon"
                    aria-hidden="true"
                  >
                    {SETTINGS_TABS[1].icon}
                  </span>
                  <div>
                    <h2 className="settings-panel-card__title">
                      Notification Preferences
                    </h2>
                    <p className="settings-panel-card__subtitle">
                      Choose which platform alerts appear for the admin account.
                    </p>
                  </div>
                </div>
                <StatusBadge
                  label={`${enabledNotificationsCount} of ${NOTIFICATION_PREFERENCE_ITEMS.length} On`}
                  variant="success"
                />
              </div>

              <ul className="settings-list">
                {NOTIFICATION_PREFERENCE_ITEMS.map((pref) => {
                  const isEnabled = notificationPrefs[pref.id]
                  return (
                    <li key={pref.id} className="settings-list-row">
                      <div className="settings-list-row__content">
                        <h3 className="settings-list-row__title">
                          {pref.label}
                        </h3>
                        <p className="settings-list-row__desc">
                          {pref.description}
                        </p>
                      </div>
                      <button
                        type="button"
                        role="switch"
                        aria-checked={isEnabled}
                        aria-label={`Toggle ${pref.label}`}
                        className={`settings-switch${isEnabled ? ' is-on' : ''}`}
                        onClick={() => handleTogglePreference(pref.id)}
                      >
                        <span className="settings-switch__thumb" />
                      </button>
                    </li>
                  )
                })}
              </ul>

              <div className="settings-panel-card__footer">
                <button
                  type="button"
                  className="btn btn-secondary"
                  onClick={handleResetNotifications}
                >
                  Reset
                </button>
                <button
                  type="button"
                  className="btn btn-primary"
                  onClick={handleSaveNotifications}
                >
                  Save Changes
                </button>
              </div>
            </section>
          ) : null}
        </div>
      </div>
    </div>
  )
}
