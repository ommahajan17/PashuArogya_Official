import type { StatusBadgeVariant } from '../../components/StatusBadge'

export type UserRole =
  | 'Farmer'
  | 'Veterinarian'
  | 'Pharmacy'
  | 'Goshala'
  | 'Admin'

export type UserAccountStatus = 'Active' | 'Pending' | 'Inactive'

export interface AdminUserRecord {
  id: string
  name: string
  initials: string
  email: string
  role: UserRole
  registrationDate: string
  status: UserAccountStatus
  phone: string
  location: string
  farmType: string
  primaryLivestock: string
  totalAnimals: number
  landArea: string
  cooperativeName: string
}

export const USER_STATUS_OPTIONS: readonly UserAccountStatus[] = [
  'Active',
  'Pending',
  'Inactive',
]

export function getStatusBadgeVariant(
  status: UserAccountStatus
): StatusBadgeVariant {
  switch (status) {
    case 'Active':
      return 'success'
    case 'Pending':
      return 'warning'
    case 'Inactive':
      return 'neutral'
  }
}

/**
 * Fictional frontend-only sample farmer dataset for UI demonstration.
 * These records do not represent real PashuArogya farmers.
 */
export const SAMPLE_USERS_DATA: readonly AdminUserRecord[] = [
  {
    id: 'FRM-1001',
    name: 'Rameshwar Patil',
    initials: 'RP',
    email: 'rameshwar.patil@example.com',
    role: 'Farmer',
    registrationDate: '14 Jan 2026',
    status: 'Active',
    phone: '+91 98230 11204',
    location: 'Baramati, Pune, Maharashtra',
    farmType: 'Dairy & Mixed Livestock',
    primaryLivestock: 'HF Cross Cows, Murrah Buffaloes',
    totalAnimals: 14,
    landArea: '6.5 Acres',
    cooperativeName: 'Baramati Taluka Dairy Co-op',
  },
  {
    id: 'FRM-1002',
    name: 'Savita Shinde',
    initials: 'SS',
    email: 'savita.shinde@example.com',
    role: 'Farmer',
    registrationDate: '23 Feb 2026',
    status: 'Active',
    phone: '+91 99210 65432',
    location: 'Ahmednagar, Maharashtra',
    farmType: 'Smallholder Dairy Farm',
    primaryLivestock: 'Gir Cows, Osmanabadi Goats',
    totalAnimals: 11,
    landArea: '4.2 Acres',
    cooperativeName: 'Pravara Milk Producers Society',
  },
  {
    id: 'FRM-1003',
    name: 'Dattatray Jadhav',
    initials: 'DJ',
    email: 'dattatray.jadhav@example.com',
    role: 'Farmer',
    registrationDate: '28 Mar 2026',
    status: 'Inactive',
    phone: '+91 97640 51239',
    location: 'Solapur, Maharashtra',
    farmType: 'Mixed Cattle & Goat Unit',
    primaryLivestock: 'Khillar Cattle, Goats',
    totalAnimals: 9,
    landArea: '3.8 Acres',
    cooperativeName: 'Solapur District Milk Union',
  },
  {
    id: 'FRM-1004',
    name: 'Sunita Pawar',
    initials: 'SP',
    email: 'sunita.pawar@example.com',
    role: 'Farmer',
    registrationDate: '12 May 2026',
    status: 'Pending',
    phone: '+91 99224 78310',
    location: 'Indapur, Pune, Maharashtra',
    farmType: 'Women SHG Dairy Unit',
    primaryLivestock: 'Jersey Cross Cows, Buffaloes',
    totalAnimals: 12,
    landArea: '4.0 Acres',
    cooperativeName: 'Indapur Mahila Dairy Sangh',
  },
  {
    id: 'FRM-1005',
    name: 'Babanrao More',
    initials: 'BM',
    email: 'babanrao.more@example.com',
    role: 'Farmer',
    registrationDate: '19 Jan 2026',
    status: 'Active',
    phone: '+91 98221 44519',
    location: 'Satara, Maharashtra',
    farmType: 'Pastoral Sheep & Cattle',
    primaryLivestock: 'Deccani Sheep, Khillar Cows',
    totalAnimals: 18,
    landArea: '5.5 Acres',
    cooperativeName: 'Satara Pashupalak Mandal',
  },
  {
    id: 'FRM-1006',
    name: 'Vilasrao Deshmukh',
    initials: 'VD',
    email: 'vilasrao.deshmukh@example.com',
    role: 'Farmer',
    registrationDate: '04 Feb 2026',
    status: 'Active',
    phone: '+91 97652 33104',
    location: 'Kolhapur, Maharashtra',
    farmType: 'Commercial Buffalo Dairy',
    primaryLivestock: 'Pandharpuri & Murrah Buffaloes',
    totalAnimals: 16,
    landArea: '7.0 Acres',
    cooperativeName: 'Gokul District Milk Union',
  },
  {
    id: 'FRM-1007',
    name: 'Haribhau Kale',
    initials: 'HK',
    email: 'haribhau.kale@example.com',
    role: 'Farmer',
    registrationDate: '16 Feb 2026',
    status: 'Active',
    phone: '+91 94220 77840',
    location: 'Sangli, Maharashtra',
    farmType: 'Smallholder Goat & Dairy',
    primaryLivestock: 'Sangamneri Goats, Dairy Cows',
    totalAnimals: 13,
    landArea: '3.5 Acres',
    cooperativeName: 'Krishna Valley Dairy Co-op',
  },
  {
    id: 'FRM-1008',
    name: 'Rekha Gaikwad',
    initials: 'RG',
    email: 'rekha.gaikwad@example.com',
    role: 'Farmer',
    registrationDate: '05 Mar 2026',
    status: 'Active',
    phone: '+91 98902 12095',
    location: 'Nashik, Maharashtra',
    farmType: 'Mixed Livestock & Crop Farm',
    primaryLivestock: 'HF Cross Cows, Goats',
    totalAnimals: 10,
    landArea: '4.6 Acres',
    cooperativeName: 'Godavari Farmers Dairy Society',
  },
  {
    id: 'FRM-1009',
    name: 'Mallikarjun Patil',
    initials: 'MP',
    email: 'mallikarjun.patil@example.com',
    role: 'Farmer',
    registrationDate: '19 Mar 2026',
    status: 'Pending',
    phone: '+91 98450 22918',
    location: 'Belagavi, Karnataka',
    farmType: 'Indigenous Cattle Unit',
    primaryLivestock: 'Hallikar Cattle, Murrah Buffaloes',
    totalAnimals: 15,
    landArea: '5.8 Acres',
    cooperativeName: 'KMF Nandini Belagavi Union',
  },
  {
    id: 'FRM-1010',
    name: 'Harishbhai Patel',
    initials: 'HP',
    email: 'harish.patel@example.com',
    role: 'Farmer',
    registrationDate: '02 Apr 2026',
    status: 'Active',
    phone: '+91 98250 61903',
    location: 'Anand, Gujarat',
    farmType: 'Commercial Gir Dairy',
    primaryLivestock: 'Gir Dairy Cows',
    totalAnimals: 22,
    landArea: '9.0 Acres',
    cooperativeName: 'Anand District Milk Union',
  },
  {
    id: 'FRM-1011',
    name: 'Balwinder Kaur Gill',
    initials: 'BG',
    email: 'balwinder.gill@example.com',
    role: 'Farmer',
    registrationDate: '11 Apr 2026',
    status: 'Active',
    phone: '+91 98140 66218',
    location: 'Ludhiana, Punjab',
    farmType: 'Modern Sahiwal Dairy Farm',
    primaryLivestock: 'Sahiwal Dairy Cows',
    totalAnimals: 19,
    landArea: '8.0 Acres',
    cooperativeName: 'Verka Milk Federation',
  },
  {
    id: 'FRM-1012',
    name: 'Lakshmi Narayanan',
    initials: 'LN',
    email: 'lakshmi.narayanan@example.com',
    role: 'Farmer',
    registrationDate: '18 Apr 2026',
    status: 'Pending',
    phone: '+91 94430 88219',
    location: 'Erode, Tamil Nadu',
    farmType: 'Indigenous Breeding & Dairy',
    primaryLivestock: 'Kangayam Cattle',
    totalAnimals: 11,
    landArea: '4.8 Acres',
    cooperativeName: 'Aavin Milk Producers Society',
  },
]
