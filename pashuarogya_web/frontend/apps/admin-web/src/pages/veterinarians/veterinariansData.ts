import type { StatusBadgeVariant } from '../../components/StatusBadge'

export type VetVerificationStatus = 'Verified' | 'Pending' | 'Rejected'

export type VetAccountStatus = 'Active' | 'Inactive'

export interface AdminVeterinarianRecord {
  id: string
  name: string
  initials: string
  email: string
  phone: string
  registrationNumber: string
  specialization: string
  qualification: string
  experience: string
  clinicName: string
  location: string
  verificationStatus: VetVerificationStatus
  accountStatus: VetAccountStatus
  registrationDate: string
}

export const VET_VERIFICATION_STATUS_OPTIONS: VetVerificationStatus[] = [
  'Verified',
  'Pending',
  'Rejected',
]

export const VET_ACCOUNT_STATUS_OPTIONS: VetAccountStatus[] = [
  'Active',
  'Inactive',
]

export function getVetVerificationBadgeVariant(
  status: VetVerificationStatus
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

export function getVetAccountBadgeVariant(
  status: VetAccountStatus
): StatusBadgeVariant {
  switch (status) {
    case 'Active':
      return 'success'
    case 'Inactive':
      return 'neutral'
  }
}

/**
 * Fictional sample veterinarian records for frontend-only UI demonstration.
 * These entries do not represent live veterinarian credentials or production accounts.
 */
export const SAMPLE_VETERINARIANS_DATA: AdminVeterinarianRecord[] = [
  {
    id: 'VET-2001',
    name: 'Dr. Ananya Deshmukh',
    initials: 'AD',
    email: 'ananya.deshmukh.demo@example.com',
    phone: '+91 98230 11001',
    registrationNumber: 'MSVC-2016-04128',
    specialization: 'Bovine Medicine & Herd Health',
    qualification: 'B.V.Sc & A.H., M.V.Sc (Medicine)',
    experience: '9 years',
    clinicName: 'Sahyadri Livestock Care Clinic',
    location: 'Pune, Maharashtra',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
    registrationDate: '12 Jan 2026',
  },
  {
    id: 'VET-2002',
    name: 'Dr. Vikramaditya Rathore',
    initials: 'VR',
    email: 'vikram.rathore.demo@example.com',
    phone: '+91 98290 22014',
    registrationNumber: 'RSVC-2014-02891',
    specialization: 'Ruminant Surgery & Orthopedics',
    qualification: 'B.V.Sc & A.H., M.V.Sc (Surgery)',
    experience: '11 years',
    clinicName: 'Marwar Pashu Chikitsalaya',
    location: 'Jaipur, Rajasthan',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
    registrationDate: '19 Jan 2026',
  },
  {
    id: 'VET-2003',
    name: 'Dr. Meenakshi Sundaram',
    initials: 'MS',
    email: 'meenakshi.s.demo@example.com',
    phone: '+91 94431 33029',
    registrationNumber: 'TNSVC-2019-06314',
    specialization: 'Dairy Reproduction & Gynecology',
    qualification: 'B.V.Sc & A.H., M.V.Sc (ARGO)',
    experience: '6 years',
    clinicName: 'Kongu Veterinary & Fertility Centre',
    location: 'Coimbatore, Tamil Nadu',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
    registrationDate: '27 Jan 2026',
  },
  {
    id: 'VET-2004',
    name: 'Dr. Harshvardhan Patel',
    initials: 'HP',
    email: 'harsh.patel.demo@example.com',
    phone: '+91 98982 44052',
    registrationNumber: 'GSVC-2021-08145',
    specialization: 'Dairy Cattle Nutrition & Preventive Care',
    qualification: 'B.V.Sc & A.H.',
    experience: '4 years',
    clinicName: 'Charotar Dairy Vet Services',
    location: 'Anand, Gujarat',
    verificationStatus: 'Pending',
    accountStatus: 'Active',
    registrationDate: '03 Feb 2026',
  },
  {
    id: 'VET-2005',
    name: 'Dr. Gurpreet Singh Gill',
    initials: 'GG',
    email: 'gurpreet.gill.demo@example.com',
    phone: '+91 98140 55068',
    registrationNumber: 'PSVC-2015-03472',
    specialization: 'Buffalo Health & Lactation Management',
    qualification: 'B.V.Sc & A.H., M.V.Sc (Clinical Medicine)',
    experience: '10 years',
    clinicName: 'Doaba Livestock Hospital',
    location: 'Ludhiana, Punjab',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
    registrationDate: '11 Feb 2026',
  },
  {
    id: 'VET-2006',
    name: 'Dr. Kavita Kulkarni',
    initials: 'KK',
    email: 'kavita.kulkarni.demo@example.com',
    phone: '+91 97654 66073',
    registrationNumber: 'MSVC-2018-05290',
    specialization: 'Small Ruminant & Goat Healthcare',
    qualification: 'B.V.Sc & A.H.',
    experience: '7 years',
    clinicName: 'Godavari Rural Veterinary Practice',
    location: 'Nashik, Maharashtra',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
    registrationDate: '18 Feb 2026',
  },
  {
    id: 'VET-2007',
    name: 'Dr. Siddharth Chatterjee',
    initials: 'SC',
    email: 'siddharth.c.demo@example.com',
    phone: '+91 98301 77089',
    registrationNumber: 'WBSVC-2022-09412',
    specialization: 'Infectious Disease & Epidemiology',
    qualification: 'B.V.Sc & A.H., M.V.Sc (Epidemiology)',
    experience: '3 years',
    clinicName: 'Bengal Livestock Diagnostics & Care',
    location: 'Nadia, West Bengal',
    verificationStatus: 'Pending',
    accountStatus: 'Active',
    registrationDate: '24 Feb 2026',
  },
  {
    id: 'VET-2008',
    name: 'Dr. Naveen Kumar Reddy',
    initials: 'NR',
    email: 'naveen.reddy.demo@example.com',
    phone: '+91 98480 88094',
    registrationNumber: 'TSSVC-2017-04903',
    specialization: 'Poultry & Backyard Flock Medicine',
    qualification: 'B.V.Sc & A.H., M.V.Sc (Poultry Science)',
    experience: '8 years',
    clinicName: 'Deccan Avian & Livestock Clinic',
    location: 'Karimnagar, Telangana',
    verificationStatus: 'Verified',
    accountStatus: 'Inactive',
    registrationDate: '02 Mar 2026',
  },
  {
    id: 'VET-2009',
    name: 'Dr. Priyanka Sharma',
    initials: 'PS',
    email: 'priyanka.sharma.demo@example.com',
    phone: '+91 94180 99105',
    registrationNumber: 'HPSVC-2020-07188',
    specialization: 'Hill Cattle & Pastoral Herd Medicine',
    qualification: 'B.V.Sc & A.H.',
    experience: '5 years',
    clinicName: 'Shivalik Pashu Seva Kendra',
    location: 'Palampur, Himachal Pradesh',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
    registrationDate: '08 Mar 2026',
  },
  {
    id: 'VET-2010',
    name: 'Dr. Rameshwar Tiwari',
    initials: 'RT',
    email: 'rameshwar.tiwari.demo@example.com',
    phone: '+91 94501 10216',
    registrationNumber: 'UPSVC-2013-01984',
    specialization: 'Large Animal Emergency & Obstetrics',
    qualification: 'B.V.Sc & A.H., M.V.Sc (Gynecology)',
    experience: '12 years',
    clinicName: 'Awadh Gau-Seva & Veterinary Clinic',
    location: 'Lucknow, Uttar Pradesh',
    verificationStatus: 'Rejected',
    accountStatus: 'Inactive',
    registrationDate: '14 Mar 2026',
  },
  {
    id: 'VET-2011',
    name: 'Dr. Fathima Beevi',
    initials: 'FB',
    email: 'fathima.beevi.demo@example.com',
    phone: '+91 94470 21327',
    registrationNumber: 'KSVC-2018-05841',
    specialization: 'Crossbred Dairy Cattle Health',
    qualification: 'B.V.Sc & A.H., PG Diploma (One Health)',
    experience: '7 years',
    clinicName: 'Malabar Veterinary Polyclinic',
    location: 'Waynad, Kerala',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
    registrationDate: '19 Mar 2026',
  },
  {
    id: 'VET-2012',
    name: 'Dr. Shashank Gowda',
    initials: 'SG',
    email: 'shashank.gowda.demo@example.com',
    phone: '+91 98450 32438',
    registrationNumber: 'KSVC-KA-2023-10234',
    specialization: 'Veterinary Preventive Medicine',
    qualification: 'B.V.Sc & A.H.',
    experience: '2 years',
    clinicName: 'Malnad Rural Livestock Care',
    location: 'Hassan, Karnataka',
    verificationStatus: 'Pending',
    accountStatus: 'Active',
    registrationDate: '25 Mar 2026',
  },
  {
    id: 'VET-2013',
    name: 'Dr. Devendra Chouhan',
    initials: 'DC',
    email: 'devendra.chouhan.demo@example.com',
    phone: '+91 98260 43549',
    registrationNumber: 'MPSVC-2016-04619',
    specialization: 'Indigenous Cattle Breeds & Goshala Care',
    qualification: 'B.V.Sc & A.H., M.V.Sc (Medicine)',
    experience: '9 years',
    clinicName: 'Malwa Kamdhenu Veterinary Centre',
    location: 'Ujjain, Madhya Pradesh',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
    registrationDate: '30 Mar 2026',
  },
  {
    id: 'VET-2014',
    name: 'Dr. Subhashree Mohanty',
    initials: 'SM',
    email: 'subhashree.m.demo@example.com',
    phone: '+91 94370 54650',
    registrationNumber: 'OSVC-2021-08520',
    specialization: 'Coastal Livestock & Parasitic Control',
    qualification: 'B.V.Sc & A.H., M.V.Sc (Parasitology)',
    experience: '4 years',
    clinicName: 'Utkal Pashu Arogya Kendra',
    location: 'Cuttack, Odisha',
    verificationStatus: 'Pending',
    accountStatus: 'Inactive',
    registrationDate: '04 Apr 2026',
  },
  {
    id: 'VET-2015',
    name: 'Dr. Arvind Phogat',
    initials: 'AP',
    email: 'arvind.phogat.demo@example.com',
    phone: '+91 98120 65761',
    registrationNumber: 'HSVC-2017-05012',
    specialization: 'Murrah Buffalo Reproduction & Surgery',
    qualification: 'B.V.Sc & A.H., M.V.Sc (Surgery)',
    experience: '8 years',
    clinicName: 'Haryana Pashu Chikitsa Kendra',
    location: 'Hisar, Haryana',
    verificationStatus: 'Rejected',
    accountStatus: 'Inactive',
    registrationDate: '09 Apr 2026',
  },
]

