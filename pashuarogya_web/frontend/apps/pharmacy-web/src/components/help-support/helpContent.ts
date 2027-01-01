import type { PharmacyRoute } from '../../types/pharmacy'

export type HelpCategoryId =
  | 'dashboard'
  | 'medicines'
  | 'inventory'
  | 'farmer-requests'
  | 'pharmacy-profile'
  | 'location-hours'
  | 'notifications'
  | 'settings'

export interface HelpArticleGuide {
  id: string
  categoryId: HelpCategoryId
  title: string
  steps: string[]
}

export interface HelpCategoryMeta {
  id: HelpCategoryId
  title: string
  route: PharmacyRoute
  supportIssueCategory: string
  articles: HelpArticleGuide[]
}

export interface HelpFaqItem {
  id: string
  categoryId: HelpCategoryId
  categoryLabel: string
  route: PharmacyRoute
  question: string
  answer: string
}

export interface SupportTicketRecord {
  id: string
  subject: string
  category: string
  urgency: 'Normal' | 'High'
  description: string
  attachmentName?: string
  status: 'OPEN' | 'RESOLVED'
  createdAt: string
  updatedAt: string
  followUpNote?: string
  isDemo: boolean
}

export const QUICK_HELP_TOPICS: string[] = [
  'Add medicine',
  'Stock status',
  'Farmer inquiry',
  'Operating hours',
  'Password',
]

export const HELP_CATEGORIES: HelpCategoryMeta[] = [
  {
    id: 'dashboard',
    title: 'Dashboard',
    route: 'dashboard',
    supportIssueCategory: 'Technical Issue',
    articles: [
      {
        id: 'guide-dashboard-overview',
        categoryId: 'dashboard',
        title: 'Using the Dashboard',
        steps: [
          'View Total Medicines, In Stock, Low Stock, and Farmer Inquiries at the top.',
          'Check the Stock Overview chart for your availability breakdown.',
          'Use Quick Actions to add a medicine or jump to Inventory.',
        ],
      },
    ],
  },
  {
    id: 'medicines',
    title: 'Medicines',
    route: 'medicines',
    supportIssueCategory: 'Medicines Catalogue',
    articles: [
      {
        id: 'guide-medicines-add-edit',
        categoryId: 'medicines',
        title: 'Managing Medicines',
        steps: [
          'Click "+ Add Medicine" to add a listing with Name, Generic Name, Category, Form, and Status.',
          'Search by name or filter by Category and Availability.',
          'Use View or Edit on any row to inspect or update details.',
          'Click Archive to remove a medicine safely; restore anytime from the Archived tab.',
        ],
      },
    ],
  },
  {
    id: 'inventory',
    title: 'Inventory',
    route: 'inventory',
    supportIssueCategory: 'Inventory & Stock Status',
    articles: [
      {
        id: 'guide-inventory-status',
        categoryId: 'inventory',
        title: 'Updating Stock Availability',
        steps: [
          'Review Total, In Stock, Low Stock, and Out of Stock counts.',
          'Click "Update Stock" on any active medicine row.',
          'Choose IN_STOCK, LOW_STOCK, OUT_OF_STOCK, or UNKNOWN and save.',
        ],
      },
    ],
  },
  {
    id: 'farmer-requests',
    title: 'Farmer Requests',
    route: 'farmer-requests',
    supportIssueCategory: 'Farmer Inquiries',
    articles: [
      {
        id: 'guide-farmer-requests-workflow',
        categoryId: 'farmer-requests',
        title: 'Handling Farmer Inquiries',
        steps: [
          'Filter incoming inquiries by Pending, Responded, Resolved, or date.',
          'Click "View Details" to inspect farmer info and live inventory match.',
          'Note: Inquiries are availability checks only, not orders or prescriptions.',
        ],
      },
    ],
  },
  {
    id: 'pharmacy-profile',
    title: 'Pharmacy Profile',
    route: 'pharmacy-profile',
    supportIssueCategory: 'Account & Verification',
    articles: [
      {
        id: 'guide-profile-edit',
        categoryId: 'pharmacy-profile',
        title: 'Updating Store & Owner Info',
        steps: [
          'Click "Edit Profile" in the top header to edit store and owner contact fields.',
          'Click "Save Changes" or "Cancel" to discard edits.',
          'Verification status is managed by platform admins.',
        ],
      },
    ],
  },
  {
    id: 'location-hours',
    title: 'Location & Hours',
    route: 'location-hours',
    supportIssueCategory: 'Location & Operating Hours',
    articles: [
      {
        id: 'guide-location-hours',
        categoryId: 'location-hours',
        title: 'Setting Address & Schedule',
        steps: [
          'Enter your street address, village/town, district, state, and 6-digit PIN code.',
          'Click "Use Current Location" or enter latitude/longitude manually.',
          'Set Monday–Sunday hours or use "Copy Monday to Mon–Sat", then save.',
        ],
      },
    ],
  },
  {
    id: 'notifications',
    title: 'Notifications',
    route: 'notifications',
    supportIssueCategory: 'Technical Issue',
    articles: [
      {
        id: 'guide-notifications-center',
        categoryId: 'notifications',
        title: 'Managing Notifications',
        steps: [
          'Switch between All, Unread, and Read tabs or search by keyword.',
          'Click action links on alerts to jump straight to Inventory or Farmer Requests.',
          'Click "Mark as Read" or "Mark All as Read" to update badge counts.',
        ],
      },
    ],
  },
  {
    id: 'settings',
    title: 'Account & Settings',
    route: 'settings',
    supportIssueCategory: 'Account & Verification',
    articles: [
      {
        id: 'guide-settings-account',
        categoryId: 'settings',
        title: 'Account, Security & Preferences',
        steps: [
          'Check account identity and verification status under Account Settings.',
          'Toggle alert categories under Notification Preferences.',
          'Password updates use Firebase Authentication once configured.',
        ],
      },
    ],
  },
]

export const HELP_FAQS: HelpFaqItem[] = [
  {
    id: 'faq-add-medicine',
    categoryId: 'medicines',
    categoryLabel: 'Medicines',
    route: 'medicines',
    question: 'How do I add a new medicine?',
    answer:
      'Open Medicines, click "+ Add Medicine", enter the Name, Generic Name, Category, Form, and Availability status, then save.',
  },
  {
    id: 'faq-edit-medicine',
    categoryId: 'medicines',
    categoryLabel: 'Medicines',
    route: 'medicines',
    question: 'How can I edit medicine details?',
    answer:
      'Find the medicine on the Medicines page, click "Edit" on its row, update the fields, and save.',
  },
  {
    id: 'faq-manage-inventory',
    categoryId: 'inventory',
    categoryLabel: 'Inventory',
    route: 'inventory',
    question: 'How do I manage medicine inventory?',
    answer:
      'Open Inventory and click "Update Stock" on any active medicine to set IN_STOCK, LOW_STOCK, OUT_OF_STOCK, or UNKNOWN.',
  },
  {
    id: 'faq-farmer-requests',
    categoryId: 'farmer-requests',
    categoryLabel: 'Farmer Requests',
    route: 'farmer-requests',
    question: 'How can I respond to farmer requests?',
    answer:
      'Click "View Details" on any inquiry to check farmer info and inventory status. Live farmer replies await backend Inquiry Response API integration.',
  },
  {
    id: 'faq-pharmacy-profile',
    categoryId: 'pharmacy-profile',
    categoryLabel: 'Pharmacy Profile',
    route: 'pharmacy-profile',
    question: 'How do I update my pharmacy profile?',
    answer:
      'Open Pharmacy Profile and click "Edit Profile" in the top-right header to update store and owner contact details.',
  },
  {
    id: 'faq-operating-hours',
    categoryId: 'location-hours',
    categoryLabel: 'Location & Hours',
    route: 'location-hours',
    question: 'How can I change pharmacy operating hours?',
    answer:
      'Open Location & Hours, adjust daily open/close times or Closed toggles, and click "Save Changes".',
  },
  {
    id: 'faq-notifications',
    categoryId: 'notifications',
    categoryLabel: 'Notifications',
    route: 'notifications',
    question: 'How do I manage notifications?',
    answer:
      'Use Notifications to filter alerts and mark them as read. Manage alert categories under Settings → Notification Preferences.',
  },
  {
    id: 'faq-password',
    categoryId: 'settings',
    categoryLabel: 'Settings',
    route: 'settings',
    question: 'How can I change my account password?',
    answer:
      'Go to Settings → Security & Password. Password changes use Firebase Authentication once Firebase credentials are configured.',
  },
]
