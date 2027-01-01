import type { StatusBadgeVariant } from '../../components/StatusBadge'

export type PharmacyVerificationStatus = 'Verified' | 'Pending' | 'Rejected'

export type PharmacyAccountStatus = 'Active' | 'Inactive'

export interface AdminPharmacyRecord {
  id: string
  name: string
  initials: string
  registrationNumber: string
  licenseNumber: string
  ownerName: string
  email: string
  phone: string
  address: string
  city: string
  state: string
  pinCode: string
  location: string
  registrationDate: string
  verificationStatus: PharmacyVerificationStatus
  accountStatus: PharmacyAccountStatus
}

export const PHARMACY_VERIFICATION_STATUS_OPTIONS: PharmacyVerificationStatus[] =
  ['Verified', 'Pending', 'Rejected']

export const PHARMACY_ACCOUNT_STATUS_OPTIONS: PharmacyAccountStatus[] = [
  'Active',
  'Inactive',
]

export function getPharmacyVerificationBadgeVariant(
  status: PharmacyVerificationStatus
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

export function getPharmacyAccountBadgeVariant(
  status: PharmacyAccountStatus
): StatusBadgeVariant {
  switch (status) {
    case 'Active':
      return 'success'
    case 'Inactive':
      return 'neutral'
  }
}

/**
 * Fictional sample veterinary pharmacy records for frontend-only UI demonstration.
 * These entries do not represent live pharmacies, real licenses, or production accounts.
 */
export const SAMPLE_PHARMACIES_DATA: AdminPharmacyRecord[] = [
  {
    id: 'PHM-4001',
    name: 'Sahyadri Pashu Aushadhi Kendra',
    initials: 'SP',
    registrationNumber: 'VPR-MH-2019-0312',
    licenseNumber: 'MH-PUN-20B-441092',
    ownerName: 'Sureshchandra Joshi',
    email: 'sahyadri.vetpharma.demo@example.com',
    phone: '+91 98224 41001',
    address: 'Shop 14, Krishi Utpanna Market Yard, Gultekdi',
    city: 'Pune',
    state: 'Maharashtra',
    pinCode: '411037',
    location: 'Pune, Maharashtra',
    registrationDate: '08 Jan 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4002',
    name: 'Amulya Dairy & Vet Medico',
    initials: 'AD',
    registrationNumber: 'VPR-GJ-2018-0205',
    licenseNumber: 'GJ-AND-20B-318940',
    ownerName: 'Bhupendrabhai Patel',
    email: 'amulya.vetmedico.demo@example.com',
    phone: '+91 98983 41002',
    address: 'GIDC Phase II, Station Road, Near Milk Union Gate',
    city: 'Anand',
    state: 'Gujarat',
    pinCode: '388001',
    location: 'Anand, Gujarat',
    registrationDate: '14 Jan 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4003',
    name: 'Doaba Veterinary Pharma & Surgical',
    initials: 'DV',
    registrationNumber: 'VPR-PB-2020-0481',
    licenseNumber: 'PB-LDH-20B-529104',
    ownerName: 'Harjinder Singh Bains',
    email: 'doaba.vetpharma.demo@example.com',
    phone: '+91 98144 41003',
    address: 'SCO 28, Ferozepur Road, Near PAU Gate No. 2',
    city: 'Ludhiana',
    state: 'Punjab',
    pinCode: '141004',
    location: 'Ludhiana, Punjab',
    registrationDate: '20 Jan 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4004',
    name: 'Marwar Pashu Chikitsa Medical Store',
    initials: 'MP',
    registrationNumber: 'VPR-RJ-2021-0619',
    licenseNumber: 'RJ-JPR-20B-604218',
    ownerName: 'Mahendra Kumar Jain',
    email: 'marwar.vetmedical.demo@example.com',
    phone: '+91 98293 41004',
    address: 'B-19, Sikar Road Mandi, Vishwakarma Industrial Area',
    city: 'Jaipur',
    state: 'Rajasthan',
    pinCode: '302013',
    location: 'Jaipur, Rajasthan',
    registrationDate: '27 Jan 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4005',
    name: 'Kongu Livestock Medicines & Feeds',
    initials: 'KL',
    registrationNumber: 'VPR-TN-2022-0744',
    licenseNumber: 'TN-CBE-20B-712095',
    ownerName: 'Senthilkumar Palanisamy',
    email: 'kongu.vetmeds.demo@example.com',
    phone: '+91 94435 41005',
    address: 'No. 84, Pollachi Main Road, Sundarapuram',
    city: 'Coimbatore',
    state: 'Tamil Nadu',
    pinCode: '641024',
    location: 'Coimbatore, Tamil Nadu',
    registrationDate: '02 Feb 2026',
    verificationStatus: 'Pending',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4006',
    name: 'Nandi Agro & Veterinary Distributors',
    initials: 'NA',
    registrationNumber: 'VPR-KA-2019-0389',
    licenseNumber: 'KA-HSN-20B-489320',
    ownerName: 'Mallikarjunappa Gowda',
    email: 'nandi.vetdist.demo@example.com',
    phone: '+91 98453 41006',
    address: 'BM Road, Opposite APMC Yard, Channarayapatna',
    city: 'Hassan',
    state: 'Karnataka',
    pinCode: '573201',
    location: 'Hassan, Karnataka',
    registrationDate: '09 Feb 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4007',
    name: 'Deshratna Pashu Dawa Ghar',
    initials: 'DP',
    registrationNumber: 'VPR-HR-2017-0162',
    licenseNumber: 'HR-HSR-20B-278541',
    ownerName: 'Rajender Prasad Beniwal',
    email: 'deshratna.pashudawa.demo@example.com',
    phone: '+91 98125 41007',
    address: 'Red Square Market, Near LUVAS Campus Gate',
    city: 'Hisar',
    state: 'Haryana',
    pinCode: '125001',
    location: 'Hisar, Haryana',
    registrationDate: '15 Feb 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4008',
    name: 'Malwa Gau-Arogya Vet Pharmacy',
    initials: 'MG',
    registrationNumber: 'VPR-MP-2022-0815',
    licenseNumber: 'MP-IND-20B-803416',
    ownerName: 'Prakashchandra Rathore',
    email: 'malwa.vetpharmacy.demo@example.com',
    phone: '+91 98264 41008',
    address: 'Shop 7, Chhavni Mandi Complex, AB Road',
    city: 'Indore',
    state: 'Madhya Pradesh',
    pinCode: '452001',
    location: 'Indore, Madhya Pradesh',
    registrationDate: '21 Feb 2026',
    verificationStatus: 'Pending',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4009',
    name: 'Godavari Vet Care & Biologicals',
    initials: 'GV',
    registrationNumber: 'VPR-MH-2020-0527',
    licenseNumber: 'MH-NSK-20B-554187',
    ownerName: 'Dattatray Wagh',
    email: 'godavari.vetcare.demo@example.com',
    phone: '+91 97652 41009',
    address: 'Peth Road, Near Dindori Naka, Panchavati',
    city: 'Nashik',
    state: 'Maharashtra',
    pinCode: '422003',
    location: 'Nashik, Maharashtra',
    registrationDate: '28 Feb 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4010',
    name: 'Awadh Livestock Medicos & Vaccines',
    initials: 'AL',
    registrationNumber: 'VPR-UP-2023-0904',
    licenseNumber: 'UP-LKO-20B-912043',
    ownerName: 'Ashutosh Kumar Srivastava',
    email: 'awadh.livestockmed.demo@example.com',
    phone: '+91 94151 41010',
    address: 'Faizabad Road, Chinhat Tiraha, Gomti Nagar Ext.',
    city: 'Lucknow',
    state: 'Uttar Pradesh',
    pinCode: '226028',
    location: 'Lucknow, Uttar Pradesh',
    registrationDate: '06 Mar 2026',
    verificationStatus: 'Pending',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4011',
    name: 'Kakatiya Vet & Poultry Remedies',
    initials: 'KV',
    registrationNumber: 'VPR-TS-2018-0274',
    licenseNumber: 'TS-WGL-20B-349812',
    ownerName: 'Narasimha Rao Velagapudi',
    email: 'kakatiya.vetremedies.demo@example.com',
    phone: '+91 98484 41011',
    address: 'Hunter Road, Subedari, Hanamkonda',
    city: 'Warangal',
    state: 'Telangana',
    pinCode: '506001',
    location: 'Warangal, Telangana',
    registrationDate: '12 Mar 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Inactive',
  },
  {
    id: 'PHM-4012',
    name: 'Bhagirathi Pashu Chikitsa Kendra',
    initials: 'BP',
    registrationNumber: 'VPR-WB-2021-0683',
    licenseNumber: 'WB-NDA-20B-678234',
    ownerName: 'Debabrata Mukhopadhyay',
    email: 'bhagirathi.vetkendra.demo@example.com',
    phone: '+91 98304 41012',
    address: 'NH-12 Approach, Krishnanagar Sadar',
    city: 'Nadia',
    state: 'West Bengal',
    pinCode: '741101',
    location: 'Nadia, West Bengal',
    registrationDate: '18 Mar 2026',
    verificationStatus: 'Verified',
    accountStatus: 'Active',
  },
  {
    id: 'PHM-4013',
    name: 'Magadh Animal Health Chemist',
    initials: 'MA',
    registrationNumber: 'VPR-BR-2022-0859',
    licenseNumber: 'BR-PAT-20B-841920',
    ownerName: 'Manoj Kumar Sinha',
    email: 'magadh.animalchemist.demo@example.com',
    phone: '+91 94310 41013',
    address: 'Bailey Road, Near Bihar Veterinary College',
    city: 'Patna',
    state: 'Bihar',
    pinCode: '800014',
    location: 'Patna, Bihar',
    registrationDate: '24 Mar 2026',
    verificationStatus: 'Rejected',
    accountStatus: 'Inactive',
  },
  {
    id: 'PHM-4014',
    name: 'Malabar Dairy & Vet Pharmaceuticals',
    initials: 'MD',
    registrationNumber: 'VPR-KL-2023-0948',
    licenseNumber: 'KL-PKD-20B-945610',
    ownerName: 'Abdul Kareem Kutty',
    email: 'malabar.vetpharma.demo@example.com',
    phone: '+91 94472 41014',
    address: 'Coimbatore Road, Chathapuram, Kalpathy',
    city: 'Palakkad',
    state: 'Kerala',
    pinCode: '678003',
    location: 'Palakkad, Kerala',
    registrationDate: '31 Mar 2026',
    verificationStatus: 'Pending',
    accountStatus: 'Inactive',
  },
  {
    id: 'PHM-4015',
    name: 'Mahanadi Vet Drug House',
    initials: 'MV',
    registrationNumber: 'VPR-OD-2021-0702',
    licenseNumber: 'OD-CTC-20B-701289',
    ownerName: 'Rabindra Nath Dash',
    email: 'mahanadi.vetdrughouse.demo@example.com',
    phone: '+91 94373 41015',
    address: 'Link Road, Badambadi Bus Stand Complex',
    city: 'Cuttack',
    state: 'Odisha',
    pinCode: '753012',
    location: 'Cuttack, Odisha',
    registrationDate: '07 Apr 2026',
    verificationStatus: 'Rejected',
    accountStatus: 'Inactive',
  },
]
