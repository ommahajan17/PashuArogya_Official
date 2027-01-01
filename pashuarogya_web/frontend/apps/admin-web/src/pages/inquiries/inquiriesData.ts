import type { StatusBadgeVariant } from '../../components/StatusBadge'

export type InquirySenderRole =
  | 'Farmer'
  | 'Veterinarian'
  | 'Goshala'
  | 'Pharmacy'

export type InquiryStatus = 'New' | 'In Progress' | 'Replied'

export interface InquiryRecord {
  id: string
  fullName: string
  email: string
  role: InquirySenderRole
  subject: string
  message: string
  submittedDate: string
  status: InquiryStatus
  adminReply?: string
  repliedDate?: string
}

export const INQUIRY_ROLE_OPTIONS: readonly InquirySenderRole[] = [
  'Farmer',
  'Veterinarian',
  'Goshala',
  'Pharmacy',
]

export const INQUIRY_STATUS_OPTIONS: readonly InquiryStatus[] = [
  'New',
  'In Progress',
  'Replied',
]

export function getInquiryStatusVariant(
  status: InquiryStatus
): StatusBadgeVariant {
  switch (status) {
    case 'New':
      return 'warning'
    case 'In Progress':
      return 'info'
    case 'Replied':
      return 'success'
  }
}

export function getInquiryRoleVariant(
  role: InquirySenderRole
): StatusBadgeVariant {
  switch (role) {
    case 'Farmer':
      return 'success'
    case 'Veterinarian':
      return 'info'
    case 'Goshala':
      return 'warning'
    case 'Pharmacy':
      return 'neutral'
  }
}

/**
 * Fictional sample public-web inquiries for frontend UI preview.
 * Matches the fields collected by Public Web ContactPage.tsx.
 */
export const SAMPLE_INQUIRIES_DATA: readonly InquiryRecord[] = [
  {
    id: 'INQ-4001',
    fullName: 'Rameshwar Patil',
    email: 'rameshwar.patil.demo@example.com',
    role: 'Farmer',
    subject: 'How to register my dairy cows on the mobile app?',
    message:
      'Namaste team, I have 6 HF and Gir cows in Baramati. I would like to know when the farmer mobile app will be available and whether I need ear tag numbers before registering my animals.',
    submittedDate: '21 Apr 2026',
    status: 'New',
  },
  {
    id: 'INQ-4002',
    fullName: 'Sunita Devi Yadav',
    email: 'sunita.yadav.demo@example.com',
    role: 'Farmer',
    subject: 'Seasonal vaccination reminders for buffalo herd',
    message:
      'Can PashuArogya send reminders before monsoon FMD and HS vaccinations? We have 4 Murrah buffaloes and often miss village camp dates.',
    submittedDate: '20 Apr 2026',
    status: 'New',
  },
  {
    id: 'INQ-4003',
    fullName: 'Dr. Kavita Deshpande',
    email: 'kavita.deshpande.demo@example.com',
    role: 'Veterinarian',
    subject: 'Document format required for State Veterinary Council verification',
    message:
      'Hello, I am a practicing BVSc veterinarian in Nashik. Please confirm whether a scanned PDF of my MSVC renewal certificate is sufficient for onboarding verification.',
    submittedDate: '20 Apr 2026',
    status: 'In Progress',
  },
  {
    id: 'INQ-4004',
    fullName: 'Harishankar Sharma',
    email: 'harishankar.sharma.demo@example.com',
    role: 'Goshala',
    subject: 'Onboarding our registered goshala trust (180 cattle)',
    message:
      'We operate Shri Govind Seva Goshala in Alwar district. We want to enroll our shelter for herd health tracking and veterinary visits. What trust documents are required?',
    submittedDate: '19 Apr 2026',
    status: 'New',
  },
  {
    id: 'INQ-4005',
    fullName: 'Maheshbhai Patel',
    email: 'mahesh.patel.demo@example.com',
    role: 'Farmer',
    subject: 'Is the AI preliminary symptom check available in Gujarati?',
    message:
      'Many farmers in Anand district prefer Gujarati or Hindi over English. Will regional language support be included for symptom guidance and care tips?',
    submittedDate: '18 Apr 2026',
    status: 'Replied',
    adminReply:
      'Yes, Hindi, Marathi, and Gujarati language support is planned for the farmer interface alongside English. You will be able to switch languages in app settings once the mobile release launches.',
    repliedDate: '19 Apr 2026',
  },
  {
    id: 'INQ-4006',
    fullName: 'Prakash Kulkarni',
    email: 'prakash.kulkarni.demo@example.com',
    role: 'Pharmacy',
    subject: 'Adding our licensed veterinary medical store to PashuArogya',
    message:
      'We run Sahyadri Vet Medicos in Kolhapur with valid Form 20/21 drug licenses. How do we get verified on the Pharmacy portal to list medicine availability?',
    submittedDate: '17 Apr 2026',
    status: 'In Progress',
  },
  {
    id: 'INQ-4007',
    fullName: 'Bhagwan Singh Rathore',
    email: 'bhagwan.rathore.demo@example.com',
    role: 'Farmer',
    subject: 'Privacy of farm location and herd records',
    message:
      'If I record my cattle count and village location on PashuArogya, can outside buyers or strangers see my phone number and farm address?',
    submittedDate: '16 Apr 2026',
    status: 'Replied',
    adminReply:
      'No. Your personal phone number, exact location, and herd details are never made publicly searchable. Only authorized roles assisting with your health request can view relevant details.',
    repliedDate: '17 Apr 2026',
  },
  {
    id: 'INQ-4008',
    fullName: 'Dr. Naveen Reddy',
    email: 'naveen.reddy.demo@example.com',
    role: 'Veterinarian',
    subject: 'Updating clinic visiting hours after verification',
    message:
      'Once my veterinarian profile is approved, will I be able to update my clinic timings and emergency consultation availability from the doctor app?',
    submittedDate: '15 Apr 2026',
    status: 'Replied',
    adminReply:
      'Yes, verified veterinarians can update clinic hours, availability status, and service radius directly from their profile settings.',
    repliedDate: '16 Apr 2026',
  },
  {
    id: 'INQ-4009',
    fullName: 'Lakshmi Narayanan',
    email: 'lakshmi.narayanan.demo@example.com',
    role: 'Farmer',
    subject: 'Checking nearby veterinary pharmacy stock before traveling',
    message:
      'Our village is 22 km from the nearest town medical store. Will farmers be able to check whether calcium supplements or dewormers are available before traveling?',
    submittedDate: '14 Apr 2026',
    status: 'New',
  },
  {
    id: 'INQ-4010',
    fullName: 'Anjali Deshmukh',
    email: 'anjali.deshmukh.demo@example.com',
    role: 'Goshala',
    subject: 'AWBI registration requirement for smaller village shelters',
    message:
      'Our trust is registered under the State Charity Commissioner, but we have not yet applied for AWBI recognition. Can we still submit our goshala for verification?',
    submittedDate: '13 Apr 2026',
    status: 'Replied',
    adminReply:
      'Yes. State trust/society registration, trustee ID, and shelter land documents are accepted even if AWBI recognition is not yet applicable.',
    repliedDate: '14 Apr 2026',
  },
]
