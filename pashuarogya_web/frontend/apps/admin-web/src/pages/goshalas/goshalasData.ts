import type { StatusBadgeVariant } from '../../components/StatusBadge'

export type GoshalaVerificationStatus = 'Verified' | 'Pending' | 'Rejected'

export type GoshalaAccountStatus = 'Active' | 'Inactive'

export interface AdminGoshalaRecord {
  id: string
  name: string
  initials: string
  registrationNumber: string
  contactPerson: string
  email: string
  phone: string
  address: string
  city: string
  state: string
  location: string
  totalAnimals: number
  capacity: number
  registrationDate: string
  verificationStatus: GoshalaVerificationStatus
  accountStatus: GoshalaAccountStatus
}

export const GOSHALA_VERIFICATION_STATUS_OPTIONS: GoshalaVerificationStatus[] =
  ['Verified', 'Pending', 'Rejected']

export const GOSHALA_ACCOUNT_STATUS_OPTIONS: GoshalaAccountStatus[] = [
  'Active',
  'Inactive',
]

export function getGoshalaVerificationBadgeVariant(
  status: GoshalaVerificationStatus
): StatusBadgeVariant {
  switch (status) {
    case 'Verified':
      return 'success'
    case 'Pending':
      return 'warning'
    case 'Rejected':
      return 'danger'
  }
}

export function getGoshalaAccountBadgeVariant(
  status: GoshalaAccountStatus
): StatusBadgeVariant {
  switch (status) {
    case 'Active':
      return 'success'
    case 'Inactive':
      return 'neutral'
  }
}

/**
 * Fictional sample goshala records for frontend-only UI demonstration.
 * These entries do not represent live shelters, real trustees, or production accounts.
 */
export const SAMPLE_GOSHALAS_DATA: AdminGoshalaRecord[] = [
  {
    id: 'GSH-3001',
    name: 'Shree Kamdhenu Gau Seva Ashram',
    initials: 'SK',
    registrationNumber: 'AWBI-MH-2018-0412',
    contactPerson: 'Madhavrao Deshpande',
    email: 'kamdhenu.ashram.demo@example.com',
    phone: '+91 98220 31001',
    address: 'Survey No. 48, Mulshi Road, Near Kasarsai Dam',
    city: 'Pune',
    state: 'Maharashtra',
    location: 'Pune, Maharashtra',
    totalAnimals: 340,
    capacity: 400,
    registrationDate: '10 Jan 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3002',
    name: 'Gopalkrishna Gaushala Sansthan',
    initials: 'GG',
    registrationNumber: 'AWBI-RJ-2016-0198',
    contactPerson: 'Bhanwarlal Shekhawat',
    email: 'gopalkrishna.sansthan.demo@example.com',
    phone: '+91 98291 31002',
    address: 'NH-52 Bypass, Gram Rampura, Sikar Road',
    city: 'Jaipur',
    state: 'Rajasthan',
    location: 'Jaipur, Rajasthan',
    totalAnimals: 620,
    capacity: 750,
    registrationDate: '15 Jan 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3003',
    name: 'Bansi Gir Gauveda Trust Shelter',
    initials: 'BG',
    registrationNumber: 'AWBI-GJ-2019-0564',
    contactPerson: 'Karsanbhai Zala',
    email: 'bansigir.shelter.demo@example.com',
    phone: '+91 98980 31003',
    address: 'Plot 112, Bavla-Bagodara Highway, Dholka Taluka',
    city: 'Ahmedabad',
    state: 'Gujarat',
    location: 'Ahmedabad, Gujarat',
    totalAnimals: 485,
    capacity: 550,
    registrationDate: '22 Jan 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3004',
    name: 'Braj Vrindavan Gau Raksha Kendra',
    initials: 'BV',
    registrationNumber: 'AWBI-UP-2021-0731',
    contactPerson: 'Acharya Radheshyam Dubey',
    email: 'braj.gauraksha.demo@example.com',
    phone: '+91 94122 31004',
    address: 'Chhatikara-Ral Marg, Post Vrindavan',
    city: 'Mathura',
    state: 'Uttar Pradesh',
    location: 'Mathura, Uttar Pradesh',
    totalAnimals: 810,
    capacity: 900,
    registrationDate: '29 Jan 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3005',
    name: 'Narmadaanchal Gau Samvardhan Samiti',
    initials: 'NG',
    registrationNumber: 'AWBI-MP-2022-0845',
    contactPerson: 'Hariom Patidar',
    email: 'narmada.gausamiti.demo@example.com',
    phone: '+91 98262 31005',
    address: 'Khandwa Road, Gram Simrol, Tehsil Mhow',
    city: 'Indore',
    state: 'Madhya Pradesh',
    location: 'Indore, Madhya Pradesh',
    totalAnimals: 215,
    capacity: 300,
    registrationDate: '04 Feb 2026',
    verificationStatus: 'Pending',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3006',
    name: 'Kurukshetra Dharmarth Gaushala',
    initials: 'KD',
    registrationNumber: 'AWBI-HR-2017-0309',
    contactPerson: 'Subhash Chander Hooda',
    email: 'kurukshetra.gaushala.demo@example.com',
    phone: '+91 98123 31006',
    address: 'Pehowa Road, Near Jyotisar Tirth',
    city: 'Kurukshetra',
    state: 'Haryana',
    location: 'Kurukshetra, Haryana',
    totalAnimals: 530,
    capacity: 600,
    registrationDate: '11 Feb 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3007',
    name: 'Surabhi Deshi Gomata Foundation',
    initials: 'SD',
    registrationNumber: 'AWBI-KA-2020-0628',
    contactPerson: 'Srinivas Murthy Hegde',
    email: 'surabhi.gomata.demo@example.com',
    phone: '+91 98451 31007',
    address: 'Kanakapura Main Road, Kaggalipura Hobli',
    city: 'Bengaluru',
    state: 'Karnataka',
    location: 'Bengaluru, Karnataka',
    totalAnimals: 190,
    capacity: 250,
    registrationDate: '17 Feb 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3008',
    name: 'Maruthamalai Pasumadam Welfare Trust',
    initials: 'MP',
    registrationNumber: 'AWBI-TN-2021-0789',
    contactPerson: 'Balasubramanian Natarajan',
    email: 'maruthamalai.pasumadam.demo@example.com',
    phone: '+91 94432 31008',
    address: 'Thondamuthur Road, Vedapatti Village',
    city: 'Coimbatore',
    state: 'Tamil Nadu',
    location: 'Coimbatore, Tamil Nadu',
    totalAnimals: 145,
    capacity: 200,
    registrationDate: '23 Feb 2026',
    verificationStatus: 'Pending',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3009',
    name: 'GodavariPanchavati Panjrapole Sanstha',
    initials: 'GP',
    registrationNumber: 'AWBI-MH-2015-0144',
    contactPerson: 'Shripad Joshi',
    email: 'panchavati.panjrapole.demo@example.com',
    phone: '+91 97650 31009',
    address: 'Dindori Road, Mhasrul Gaon, Panchavati',
    city: 'Nashik',
    state: 'Maharashtra',
    location: 'Nashik, Maharashtra',
    totalAnimals: 410,
    capacity: 500,
    registrationDate: '01 Mar 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3010',
    name: 'Mewar Nandini Gau Seva Sadan',
    initials: 'MN',
    registrationNumber: 'AWBI-RJ-2023-0912',
    contactPerson: 'Pratap Singh Chundawat',
    email: 'mewar.nandini.demo@example.com',
    phone: '+91 98284 31010',
    address: 'Nathdwara Highway, Eklingji Post',
    city: 'Udaipur',
    state: 'Rajasthan',
    location: 'Udaipur, Rajasthan',
    totalAnimals: 275,
    capacity: 350,
    registrationDate: '07 Mar 2026',
    verificationStatus: 'Pending',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3011',
    name: 'Saptagiri Go-Samrakshana Shala',
    initials: 'SG',
    registrationNumber: 'AWBI-AP-2019-0537',
    contactPerson: 'Venkata Ramanaiah Naidu',
    email: 'saptagiri.goshala.demo@example.com',
    phone: '+91 98482 31011',
    address: 'Chandragiri Bypass Road, Renigunta Mandal',
    city: 'Tirupati',
    state: 'Andhra Pradesh',
    location: 'Tirupati, Andhra Pradesh',
    totalAnimals: 360,
    capacity: 450,
    registrationDate: '13 Mar 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Inactive',
  },
  {
    id: 'GSH-3012',
    name: 'Malwa Punyodaya Gaushala Nyas',
    initials: 'MP',
    registrationNumber: 'AWBI-PB-2018-0463',
    contactPerson: 'Gurdev Singh Grewal',
    email: 'malwa.gaushala.demo@example.com',
    phone: '+91 98142 31012',
    address: 'Raikot Road, VillageJodhan',
    city: 'Ludhiana',
    state: 'Punjab',
    location: 'Ludhiana, Punjab',
    totalAnimals: 295,
    capacity: 350,
    registrationDate: '19 Mar 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'GSH-3013',
    name: 'Vindhya Vasini Gau Ashray Kendra',
    initials: 'VV',
    registrationNumber: 'AWBI-UP-2022-0891',
    contactPerson: 'Dinesh Chandra Mishra',
    email: 'vindhya.gauashray.demo@example.com',
    phone: '+91 94503 31013',
    address: 'Robertsganj Road, Barkachha Kalan',
    city: 'Mirzapur',
    state: 'Uttar Pradesh',
    location: 'Mirzapur, Uttar Pradesh',
    totalAnimals: 120,
    capacity: 200,
    registrationDate: '25 Mar 2026',
    verificationStatus: 'Rejected',
    accountStatus: 'Inactive',
  },
  {
    id: 'GSH-3014',
    name: 'Saurashtra Gir Gaushala Mandal',
    initials: 'SG',
    registrationNumber: 'AWBI-GJ-2020-0674',
    contactPerson: 'Mansukhbhai Ribadiya',
    email: 'saurashtra.gir.demo@example.com',
    phone: '+91 98251 31014',
    address: 'Kalavad Road, Metoda GIDC Approach',
    city: 'Rajkot',
    state: 'Gujarat',
    location: 'Rajkot, Gujarat',
    totalAnimals: 450,
    capacity: 500,
    registrationDate: '02 Apr 2026',
    verificationStatus: 'Pending',
    accountStatus: 'Inactive',
  },
  {
    id: 'GSH-3015',
    name: 'Utkal Kapila Go-Seva Pratishthan',
    initials: 'UK',
    registrationNumber: 'AWBI-OD-2021-0752',
    contactPerson: 'Bijay Kumar Pattnaik',
    email: 'utkal.kapila.demo@example.com',
    phone: '+91 94371 31015',
    address: 'Puri-Konark Marine Drive, Baliguali',
    city: 'Puri',
    state: 'Odisha',
    location: 'Puri, Odisha',
    totalAnimals: 165,
    capacity: 220,
    registrationDate: '08 Apr 2026',
    verificationStatus: 'Rejected',
    accountStatus: 'Inactive',
  },
]

