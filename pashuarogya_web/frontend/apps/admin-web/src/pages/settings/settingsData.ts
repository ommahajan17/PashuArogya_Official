export interface GeneralSettingsFormValues {
  platformName: string
  contactEmail: string
  supportPhone: string
  defaultLanguage: string
}

export interface NotificationPreferenceItem {
  id:
    | 'verificationAlerts'
    | 'animalHealthAlerts'
    | 'pharmacyUpdates'
    | 'goshalaUpdates'
    | 'emailDigest'
  label: string
  description: string
  defaultEnabled: boolean
}

export type NotificationPreferencesState = Record<
  NotificationPreferenceItem['id'],
  boolean
>

export const ADMIN_ACCOUNT_SUMMARY = {
  name: 'Admin',
  role: 'Platform Admin',
  email: 'admin@pashuarogya.in',
  totalAdmins: 1,
} as const

export const LANGUAGE_OPTIONS: readonly string[] = [
  'English (India)',
  'Hindi',
  'Marathi',
  'Gujarati',
]

export const DEFAULT_GENERAL_SETTINGS: GeneralSettingsFormValues = {
  platformName: 'PashuArogya',
  contactEmail: 'admin@pashuarogya.in',
  supportPhone: '+91 1800 202 4510',
  defaultLanguage: 'English (India)',
}

export const NOTIFICATION_PREFERENCE_ITEMS: readonly NotificationPreferenceItem[] =
  [
    {
      id: 'verificationAlerts',
      label: 'Verification Requests',
      description:
        'Notify when new Veterinarian or Goshala verification requests arrive.',
      defaultEnabled: true,
    },
    {
      id: 'animalHealthAlerts',
      label: 'Animal Health Alerts',
      description:
        'Highlight urgent livestock health cases needing attention.',
      defaultEnabled: true,
    },
    {
      id: 'goshalaUpdates',
      label: 'Goshala Updates',
      description:
        'Receive updates on shelter registrations and status changes.',
      defaultEnabled: true,
    },
    {
      id: 'pharmacyUpdates',
      label: 'Pharmacy Updates',
      description:
        'Receive updates on pharmacy license checks and listings.',
      defaultEnabled: false,
    },
    {
      id: 'emailDigest',
      label: 'Daily Email Summary',
      description:
        'Send a daily summary of pending reviews and activity to the admin email.',
      defaultEnabled: true,
    },
  ]

export const DEFAULT_NOTIFICATION_PREFERENCES: NotificationPreferencesState = {
  verificationAlerts: true,
  animalHealthAlerts: true,
  goshalaUpdates: true,
  pharmacyUpdates: false,
  emailDigest: true,
}
