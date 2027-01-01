import type { StatusBadgeVariant } from '../../components/StatusBadge'

export type NotificationDeliveryStatus = 'Delivered' | 'Pending' | 'Failed'

export type NotificationCategory =
  | 'Animal Health Alerts'
  | 'Veterinary Updates'
  | 'Pharmacy Updates'
  | 'Goshala Updates'
  | 'Community Alerts'
  | 'System Notifications'
  | 'General Announcements'

export type NotificationChannelType =
  | 'Push Notification'
  | 'SMS Alert'
  | 'In-App Notice'
  | 'Email Digest'

export type NotificationRecipientType =
  | 'Farmer'
  | 'Veterinarian'
  | 'Goshala'
  | 'Pharmacy'
  | 'Admin'

export interface AdminNotificationRecord {
  id: string
  title: string
  fullMessagePreview: string
  category: NotificationCategory
  notificationType: NotificationChannelType
  recipientName: string
  recipientType: NotificationRecipientType
  sentDate: string
  deliveryStatus: NotificationDeliveryStatus
  deliveryInformation: string
  failureReason: string
}

export interface AdminNotificationActivityRecord {
  id: string
  notification: string
  activityPerformed: string
  recipient: string
  date: string
  status: NotificationDeliveryStatus
}

export const NOTIFICATION_STATUS_OPTIONS: NotificationDeliveryStatus[] = [
  'Delivered',
  'Pending',
  'Failed',
]

export const NOTIFICATION_CATEGORY_OPTIONS: NotificationCategory[] = [
  'Animal Health Alerts',
  'Veterinary Updates',
  'Pharmacy Updates',
  'Goshala Updates',
  'Community Alerts',
  'System Notifications',
  'General Announcements',
]

export const NOTIFICATION_TYPE_OPTIONS: NotificationChannelType[] = [
  'Push Notification',
  'SMS Alert',
  'In-App Notice',
  'Email Digest',
]

export const NOTIFICATION_RECIPIENT_TYPE_OPTIONS: NotificationRecipientType[] =
  ['Farmer', 'Veterinarian', 'Goshala', 'Pharmacy', 'Admin']

export function getNotificationStatusBadgeVariant(
  status: NotificationDeliveryStatus
): StatusBadgeVariant {
  switch (status) {
    case 'Delivered':
      return 'success'
    case 'Pending':
      return 'warning'
    case 'Failed':
      return 'danger'
  }
}

export function getNotificationCategoryBadgeVariant(
  category: NotificationCategory
): StatusBadgeVariant {
  switch (category) {
    case 'Animal Health Alerts':
      return 'danger'
    case 'Veterinary Updates':
      return 'info'
    case 'Pharmacy Updates':
      return 'success'
    case 'Goshala Updates':
      return 'info'
    case 'Community Alerts':
      return 'warning'
    case 'System Notifications':
      return 'neutral'
    case 'General Announcements':
      return 'success'
  }
}

/**
 * Fictional sample notification records for frontend-only UI demonstration.
 * No live SMS, push notifications, or emails are sent by this module.
 */
export const SAMPLE_NOTIFICATIONS_DATA: AdminNotificationRecord[] = [
  {
    id: 'NTF-9001',
    title: 'Pre-Monsoon Bovine Vaccination Reminder (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Dear Farmer, please review your herd vaccination register ahead of the upcoming monsoon season and consult your nearest veterinary dispensary for scheduling.',
    category: 'Animal Health Alerts',
    notificationType: 'Push Notification',
    recipientName: 'Rameshwar Patil (Sample Farmer — Pune)',
    recipientType: 'Farmer',
    sentDate: '12 Apr 2026, 10:30 AM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Simulated FCM push receipt confirmed on registered mobile device (Demo ID #DEV-104).',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
  {
    id: 'NTF-9002',
    title: 'Veterinary Council Credential Verification Approved (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Dr. Ananya Deshmukh, your sample practitioner profile and registration number MSVC-2016-04128 have been marked Verified in the demonstration directory.',
    category: 'Veterinary Updates',
    notificationType: 'Email Digest',
    recipientName: 'Dr. Ananya Deshmukh (ananya.deshmukh.demo@example.com)',
    recipientType: 'Veterinarian',
    sentDate: '12 Apr 2026, 09:15 AM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Simulated SMTP relay acknowledgment (250 OK — Sample Mailbox).',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
  {
    id: 'NTF-9003',
    title: 'Drug Store License Renewal Document Request (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Kongu Livestock Medicines & Feeds, please upload your updated Form 20B renewal annexure for administrative verification in the preview portal.',
    category: 'Pharmacy Updates',
    notificationType: 'In-App Notice',
    recipientName: 'Senthilkumar Palanisamy (Kongu Livestock Medicines)',
    recipientType: 'Pharmacy',
    sentDate: '11 Apr 2026, 04:45 PM',
    deliveryStatus: 'Pending',
    deliveryInformation:
      'Queued in in-app notification inbox; awaiting pharmacy portal sign-in (Sample).',
    failureReason: 'Not applicable — notification is pending recipient read.',
  },
  {
    id: 'NTF-9004',
    title: 'Summer Heat-Wave Shelter Ventilation & Water Advisory (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Advisory for registered goshalas: Afternoon temperatures are forecast to rise. Ensure continuous cool water in troughs and shaded rest areas for cattle.',
    category: 'Goshala Updates',
    notificationType: 'SMS Alert',
    recipientName: 'Shree Kamdhenu Gau Seva Ashram (Sample Goshala)',
    recipientType: 'Goshala',
    sentDate: '11 Apr 2026, 01:20 PM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Simulated SMS gateway delivery receipt (DLT Template Preview #TMP-882).',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
  {
    id: 'NTF-9005',
    title: 'Regional Community Health Signal Review Assignment (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Field veterinary review requested for sample community report CIR-5001 (Nodular Skin Lesions Observed in Dairy Cattle — Baramati Cluster).',
    category: 'Community Alerts',
    notificationType: 'Push Notification',
    recipientName: 'Dr. Kavita Kulkarni (Sample Field Veterinarian)',
    recipientType: 'Veterinarian',
    sentDate: '10 Apr 2026, 05:10 PM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Simulated mobile push notification delivered and acknowledged.',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
  {
    id: 'NTF-9006',
    title: 'Urgent Calving Distress Follow-Up SMS Dispatch (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Alert: Your livestock health case HC-1004 has been prioritized. Please keep the animal in a clean, quiet stall until the veterinarian arrives.',
    category: 'Animal Health Alerts',
    notificationType: 'SMS Alert',
    recipientName: 'Sukhdev Singh (Sample Farmer — Ludhiana)',
    recipientType: 'Farmer',
    sentDate: '10 Apr 2026, 02:35 PM',
    deliveryStatus: 'Failed',
    deliveryInformation:
      'Simulated SMS carrier attempt #2 timed out after 30 seconds.',
    failureReason:
      'Simulated handset unreachable / out of rural network coverage area.',
  },
  {
    id: 'NTF-9007',
    title: 'Scheduled AI Guardrail Audit Log Summary (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Weekly automated summary: All 10 sample AI decision-support models maintained 100% non-diagnostic disclaimer compliance in the preview environment.',
    category: 'System Notifications',
    notificationType: 'Email Digest',
    recipientName: 'Admin Compliance Desk (admin.compliance.demo@example.com)',
    recipientType: 'Admin',
    sentDate: '09 Apr 2026, 06:00 PM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Simulated internal digest delivered to administrator inbox.',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
  {
    id: 'NTF-9008',
    title: 'New Educational Guide Published: Clean Milking Hygiene (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] A new sample educational resource on clean milking parlor hygiene and mastitis prevention is now available in the PashuArogya knowledge library.',
    category: 'General Announcements',
    notificationType: 'In-App Notice',
    recipientName: 'Charotar Dairy Cooperative Farmers (Sample Group)',
    recipientType: 'Farmer',
    sentDate: '09 Apr 2026, 11:40 AM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Simulated broadcast feed published to sample farmer cohort.',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
  {
    id: 'NTF-9009',
    title: 'Goshala Capacity & Herd Count Quarterly Update Prompt (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Narmadaanchal Gau Samvardhan Samiti, please review and confirm your quarterly shelter occupancy figures in the demonstration portal.',
    category: 'Goshala Updates',
    notificationType: 'Email Digest',
    recipientName: 'Hariom Patidar (narmada.gausamiti.demo@example.com)',
    recipientType: 'Goshala',
    sentDate: '08 Apr 2026, 03:25 PM',
    deliveryStatus: 'Pending',
    deliveryInformation:
      'Scheduled for next batch dispatch window in demonstration queue.',
    failureReason: 'Not applicable — queued for scheduled delivery.',
  },
  {
    id: 'NTF-9010',
    title: 'Veterinary Cold-Chain Storage Advisory for Summer (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Reminder for registered veterinary pharmacies: Maintain 2°C to 8°C temperature logs for biologicals and vaccines during peak summer power fluctuations.',
    category: 'Pharmacy Updates',
    notificationType: 'Push Notification',
    recipientName: 'Sahyadri Pashu Aushadhi Kendra (Sample Pharmacy)',
    recipientType: 'Pharmacy',
    sentDate: '07 Apr 2026, 04:05 PM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Simulated web-push notification delivered to pharmacy dashboard.',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
  {
    id: 'NTF-9011',
    title: 'Community Parasitic Control Camp Awareness Notice (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Sample regional notice: Consult your block veterinary dispensary regarding canal-adjacent deworming awareness in Nadia district.',
    category: 'Community Alerts',
    notificationType: 'SMS Alert',
    recipientName: 'Ranaghat Dairy Farmers Cluster (Sample)',
    recipientType: 'Farmer',
    sentDate: '06 Apr 2026, 10:50 AM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Simulated regional SMS batch completed (98.5% simulated delivery).',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
  {
    id: 'NTF-9012',
    title: 'Veterinary Tele-Guidance Slot Confirmation (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Dr. Meenakshi Sundaram, a sample dairy reproduction consultation request has been assigned to your demonstration schedule.',
    category: 'Veterinary Updates',
    notificationType: 'Push Notification',
    recipientName: 'Dr. Meenakshi Sundaram (Sample Veterinarian)',
    recipientType: 'Veterinarian',
    sentDate: '05 Apr 2026, 02:15 PM',
    deliveryStatus: 'Pending',
    deliveryInformation:
      'Device currently in power-saving mode; push token queued for retry (Sample).',
    failureReason: 'Not applicable — awaiting device wakeup.',
  },
  {
    id: 'NTF-9013',
    title: 'Pharmacy Verification Rejection & Re-Submission Notice (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] Magadh Animal Health Chemist, your sample onboarding submission PHM-4013 requires a clearer scan of your drug license certificate.',
    category: 'Pharmacy Updates',
    notificationType: 'Email Digest',
    recipientName: 'Manoj Kumar Sinha (magadh.animalchemist.demo@example.com)',
    recipientType: 'Pharmacy',
    sentDate: '04 Apr 2026, 05:30 PM',
    deliveryStatus: 'Failed',
    deliveryInformation:
      'Simulated SMTP bounce received from destination mail server.',
    failureReason:
      'Simulated mailbox quota exceeded (552 5.2.2 Over Quota — Demo Error).',
  },
  {
    id: 'NTF-9014',
    title: 'Database Backup & Read-Only Snapshot Verification (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] System notice: Daily automated PostgreSQL/PostGIS configuration check completed in the demonstration environment.',
    category: 'System Notifications',
    notificationType: 'In-App Notice',
    recipientName: 'Platform Infrastructure Admin (Sample)',
    recipientType: 'Admin',
    sentDate: '03 Apr 2026, 08:00 AM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Logged directly to Admin System Console notification center.',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
  {
    id: 'NTF-9015',
    title: 'Regional Language Interface Preview Announcement (Sample)',
    fullMessagePreview:
      '[SAMPLE NOTIFICATION PREVIEW] PashuArogya mobile preview now includes sample Marathi, Hindi, and Gujarati terminology for livestock health record keeping.',
    category: 'General Announcements',
    notificationType: 'Push Notification',
    recipientName: 'All Registered Goshala Supervisors (Sample Cohort)',
    recipientType: 'Goshala',
    sentDate: '01 Apr 2026, 12:00 PM',
    deliveryStatus: 'Delivered',
    deliveryInformation:
      'Simulated topic broadcast completed across sample shelter accounts.',
    failureReason: 'Not applicable — delivered in demonstration workflow.',
  },
]

export const SAMPLE_NOTIFICATION_ACTIVITIES_DATA: readonly AdminNotificationActivityRecord[] =
  [
    {
      id: 'ACT-NTF-01',
      notification: 'Pre-Monsoon Bovine Vaccination Reminder (Sample)',
      activityPerformed: 'Push Notification Dispatched',
      recipient: 'Rameshwar Patil (Sample Farmer)',
      date: '12 Apr 2026, 10:30 AM',
      status: 'Delivered',
    },
    {
      id: 'ACT-NTF-02',
      notification:
        'Veterinary Council Credential Verification Approved (Sample)',
      activityPerformed: 'Verification Email Sent',
      recipient: 'Dr. Ananya Deshmukh (Sample Vet)',
      date: '12 Apr 2026, 09:15 AM',
      status: 'Delivered',
    },
    {
      id: 'ACT-NTF-03',
      notification: 'Drug Store License Renewal Document Request (Sample)',
      activityPerformed: 'In-App Notice Queued',
      recipient: 'Kongu Livestock Medicines (Sample Pharmacy)',
      date: '11 Apr 2026, 04:45 PM',
      status: 'Pending',
    },
    {
      id: 'ACT-NTF-04',
      notification: 'Urgent Calving Distress Follow-Up SMS Dispatch (Sample)',
      activityPerformed: 'SMS Carrier Retry Exhausted',
      recipient: 'Sukhdev Singh (Sample Farmer)',
      date: '10 Apr 2026, 02:35 PM',
      status: 'Failed',
    },
    {
      id: 'ACT-NTF-05',
      notification:
        'Pharmacy Verification Rejection & Re-Submission Notice (Sample)',
      activityPerformed: 'Email Delivery Bounce Logged',
      recipient: 'Magadh Animal Health Chemist (Sample)',
      date: '04 Apr 2026, 05:30 PM',
      status: 'Failed',
    },
  ]

