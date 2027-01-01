import type { StatusBadgeVariant } from '../../components/StatusBadge'
import type { AnimalSpecies } from '../animals/animalsData'

export type HealthCaseStatus = 'Open' | 'Under Treatment' | 'Resolved'

export type HealthCasePriority = 'Critical' | 'High' | 'Medium' | 'Low'

export interface AdminHealthCaseRecord {
  id: string
  animalId: string
  animalName: string
  species: AnimalSpecies
  breed: string
  ownerName: string
  ownerContact: string
  location: string
  healthConcern: string
  priority: HealthCasePriority
  status: HealthCaseStatus
  assignedVeterinarian: string
  reportedDate: string
  lastUpdatedDate: string
  treatmentNotes: string
}

export const HEALTH_CASE_STATUS_OPTIONS: readonly HealthCaseStatus[] = [
  'Open',
  'Under Treatment',
  'Resolved',
]

export const HEALTH_CASE_PRIORITY_OPTIONS: readonly HealthCasePriority[] = [
  'Critical',
  'High',
  'Medium',
  'Low',
]

export function getHealthCaseStatusBadgeVariant(
  status: HealthCaseStatus,
): StatusBadgeVariant {
  switch (status) {
    case 'Open':
      return 'info'
    case 'Under Treatment':
      return 'warning'
    case 'Resolved':
      return 'success'
  }
}

export function getHealthCasePriorityBadgeVariant(
  priority: HealthCasePriority,
): StatusBadgeVariant {
  switch (priority) {
    case 'Critical':
      return 'danger'
    case 'High':
      return 'warning'
    case 'Medium':
      return 'info'
    case 'Low':
      return 'neutral'
  }
}

/**
 * Fictional frontend-only sample health case dataset for UI demonstration.
 * All observations and notes are illustrative placeholders and do not represent
 * real clinical diagnoses, veterinary prescriptions, or live PashuArogya cases.
 */
export const SAMPLE_HEALTH_CASES_DATA: readonly AdminHealthCaseRecord[] = [
  {
    id: 'HC-3001',
    animalId: 'ANM-2005',
    animalName: 'Lakshmi',
    species: 'Buffalo',
    breed: 'Pandharpuri',
    ownerName: 'Sunita Pawar',
    ownerContact: '+91 99224 78310',
    location: 'Indapur, Pune, Maharashtra',
    healthConcern: 'Sudden drop in feed intake and elevated body temperature reported by owner',
    priority: 'Critical',
    status: 'Open',
    assignedVeterinarian: 'Dr. Aarav Kulkarni (Sample)',
    reportedDate: '12 May 2026',
    lastUpdatedDate: '14 May 2026',
    treatmentNotes:
      'Sample note: Priority veterinary field visit requested; owner advised to isolate animal and monitor hydration pending in-person clinical examination.',
  },
  {
    id: 'HC-3002',
    animalId: 'ANM-2002',
    animalName: 'Kali',
    species: 'Buffalo',
    breed: 'Murrah',
    ownerName: 'Savita Shinde',
    ownerContact: '+91 99210 65432',
    location: 'Ahmednagar, Maharashtra',
    healthConcern: 'Reduced milk yield and mild udder swelling observed during morning milking',
    priority: 'High',
    status: 'Under Treatment',
    assignedVeterinarian: 'Dr. Vikram Sawant (Sample)',
    reportedDate: '08 May 2026',
    lastUpdatedDate: '13 May 2026',
    treatmentNotes:
      'Sample note: Veterinarian conducted physical checkup on 09 May 2026; follow-up observation scheduled after 5 days.',
  },
  {
    id: 'HC-3003',
    animalId: 'ANM-2001',
    animalName: 'Gauri',
    species: 'Cow',
    breed: 'Gir',
    ownerName: 'Rameshwar Patil',
    ownerContact: '+91 98230 11204',
    location: 'Baramati, Pune, Maharashtra',
    healthConcern: 'Minor hoof limping noticed after grazing in rocky pasture',
    priority: 'Low',
    status: 'Resolved',
    assignedVeterinarian: 'Dr. Aarav Kulkarni (Sample)',
    reportedDate: '20 Apr 2026',
    lastUpdatedDate: '26 Apr 2026',
    treatmentNotes:
      'Sample note: Hoof cleaned and inspected by veterinarian; normal gait restored at follow-up check.',
  },
  {
    id: 'HC-3004',
    animalId: 'ANM-2012',
    animalName: 'Tulasi',
    species: 'Cow',
    breed: 'Gir',
    ownerName: 'Shree Govind Goshala Samiti',
    ownerContact: '+91 98509 41200',
    location: 'Jalgaon, Maharashtra',
    healthConcern: 'Labored breathing and lethargy reported in senior shelter cow',
    priority: 'Critical',
    status: 'Under Treatment',
    assignedVeterinarian: 'Dr. Priya Nair (Sample)',
    reportedDate: '10 May 2026',
    lastUpdatedDate: '14 May 2026',
    treatmentNotes:
      'Sample note: Under direct veterinary supervision at goshala infirmary bay; daily vital signs logged.',
  },
  {
    id: 'HC-3005',
    animalId: 'ANM-2008',
    animalName: 'Radha',
    species: 'Cow',
    breed: 'Red Sindhi',
    ownerName: 'Vilasrao Deshmukh',
    ownerContact: '+91 94218 60921',
    location: 'Latur, Maharashtra',
    healthConcern: 'Patchy skin irritation and frequent scratching along neck region',
    priority: 'Medium',
    status: 'Under Treatment',
    assignedVeterinarian: 'Dr. Vikram Sawant (Sample)',
    reportedDate: '04 May 2026',
    lastUpdatedDate: '11 May 2026',
    treatmentNotes:
      'Sample note: Skin scraping sample reviewed by veterinarian; topical care progress being monitored.',
  },
  {
    id: 'HC-3006',
    animalId: 'ANM-2010',
    animalName: 'Bijli',
    species: 'Goat',
    breed: 'Sirohi',
    ownerName: 'Rekha Gaikwad',
    ownerContact: '+91 98907 42118',
    location: 'Sangli, Maharashtra',
    healthConcern: 'Digestive discomfort and reduced rumination after feed change',
    priority: 'Medium',
    status: 'Under Treatment',
    assignedVeterinarian: 'Dr. Priya Nair (Sample)',
    reportedDate: '06 May 2026',
    lastUpdatedDate: '12 May 2026',
    treatmentNotes:
      'Sample note: Dietary transition guidance provided by veterinarian; appetite improving steadily.',
  },
  {
    id: 'HC-3007',
    animalId: 'ANM-2004',
    animalName: 'Moti',
    species: 'Goat',
    breed: 'Osmanabadi',
    ownerName: 'Dattatray Jadhav',
    ownerContact: '+91 97640 51239',
    location: 'Solapur, Maharashtra',
    healthConcern: 'Mild nasal discharge observed during seasonal weather shift',
    priority: 'Low',
    status: 'Resolved',
    assignedVeterinarian: 'Dr. Aarav Kulkarni (Sample)',
    reportedDate: '15 Apr 2026',
    lastUpdatedDate: '22 Apr 2026',
    treatmentNotes:
      'Sample note: Veterinarian completed routine respiratory check; no further symptoms reported after 7 days.',
  },
  {
    id: 'HC-3008',
    animalId: 'ANM-2014',
    animalName: 'Heera',
    species: 'Goat',
    breed: 'Sangamneri',
    ownerName: 'Savita Shinde',
    ownerContact: '+91 99210 65432',
    location: 'Ahmednagar, Maharashtra',
    healthConcern: 'Persistent coughing and decreased activity level over 48 hours',
    priority: 'High',
    status: 'Open',
    assignedVeterinarian: 'Unassigned (Pending Vet Assignment)',
    reportedDate: '13 May 2026',
    lastUpdatedDate: '14 May 2026',
    treatmentNotes:
      'Sample note: Case logged via farmer mobile app; awaiting local veterinarian assignment for clinical assessment.',
  },
  {
    id: 'HC-3009',
    animalId: 'ANM-2003',
    animalName: 'Kamdhenu',
    species: 'Cow',
    breed: 'Sahiwal',
    ownerName: 'Kamdhenu Goshala Trust',
    ownerContact: '+91 94220 77812',
    location: 'Kolhapur, Maharashtra',
    healthConcern: 'Routine post-calving nutritional and wellness evaluation request',
    priority: 'Low',
    status: 'Resolved',
    assignedVeterinarian: 'Dr. Vikram Sawant (Sample)',
    reportedDate: '10 Apr 2026',
    lastUpdatedDate: '18 Apr 2026',
    treatmentNotes:
      'Sample note: Post-calving check completed satisfactorily; normal recovery recorded.',
  },
  {
    id: 'HC-3010',
    animalId: 'ANM-2006',
    animalName: 'Champa',
    species: 'Sheep',
    breed: 'Deccani',
    ownerName: 'Babanrao More',
    ownerContact: '+91 98502 33419',
    location: 'Satara, Maharashtra',
    healthConcern: 'Mild eye watering and squinting in left eye',
    priority: 'Medium',
    status: 'Open',
    assignedVeterinarian: 'Dr. Aarav Kulkarni (Sample)',
    reportedDate: '11 May 2026',
    lastUpdatedDate: '13 May 2026',
    treatmentNotes:
      'Sample note: Preliminary photo uploaded by farmer; scheduled for veterinary outpatient inspection.',
  },
  {
    id: 'HC-3011',
    animalId: 'ANM-2007',
    animalName: 'Nandi',
    species: 'Cow',
    breed: 'Khillar',
    ownerName: 'Gopalkrishna Gorakshan Kendra',
    ownerContact: '+91 98231 90871',
    location: 'Aurangabad, Maharashtra',
    healthConcern: 'Superficial abrasion on right foreleg from shelter gate',
    priority: 'Low',
    status: 'Resolved',
    assignedVeterinarian: 'Dr. Priya Nair (Sample)',
    reportedDate: '25 Apr 2026',
    lastUpdatedDate: '02 May 2026',
    treatmentNotes:
      'Sample note: Wound dressed by visiting veterinarian; healed cleanly with no swelling.',
  },
  {
    id: 'HC-3012',
    animalId: 'ANM-2009',
    animalName: 'Bhima',
    species: 'Buffalo',
    breed: 'Jaffarabadi',
    ownerName: 'Haribhau Kale',
    ownerContact: '+91 97633 19044',
    location: 'Nashik, Maharashtra',
    healthConcern: 'Signs of heat stress and rapid panting during afternoon hours',
    priority: 'High',
    status: 'Under Treatment',
    assignedVeterinarian: 'Dr. Vikram Sawant (Sample)',
    reportedDate: '09 May 2026',
    lastUpdatedDate: '13 May 2026',
    treatmentNotes:
      'Sample note: Cooling and shade management advised alongside veterinary hydration monitoring.',
  },
  {
    id: 'HC-3013',
    animalId: 'ANM-2011',
    animalName: 'Sona',
    species: 'Sheep',
    breed: 'Nellore',
    ownerName: 'Mallikarjun Patil',
    ownerContact: '+91 98452 77801',
    location: 'Belagavi, Karnataka',
    healthConcern: 'Stiffness in hind limbs observed in morning hours',
    priority: 'Medium',
    status: 'Open',
    assignedVeterinarian: 'Unassigned (Pending Vet Assignment)',
    reportedDate: '12 May 2026',
    lastUpdatedDate: '14 May 2026',
    treatmentNotes:
      'Sample note: Case queued for regional veterinary review; owner advised to limit strenuous movement.',
  },
  {
    id: 'HC-3014',
    animalId: 'ANM-2013',
    animalName: 'Ganga',
    species: 'Buffalo',
    breed: 'Murrah',
    ownerName: 'Rameshwar Patil',
    ownerContact: '+91 98230 11204',
    location: 'Baramati, Pune, Maharashtra',
    healthConcern: 'Temporary appetite fluctuation following seasonal vaccination',
    priority: 'Low',
    status: 'Resolved',
    assignedVeterinarian: 'Dr. Aarav Kulkarni (Sample)',
    reportedDate: '18 Apr 2026',
    lastUpdatedDate: '21 Apr 2026',
    treatmentNotes:
      'Sample note: Normal post-vaccination observation; appetite returned to baseline within 48 hours.',
  },
  {
    id: 'HC-3015',
    animalId: 'ANM-2015',
    animalName: 'Badal',
    species: 'Sheep',
    breed: 'Deccani',
    ownerName: 'Dattatray Jadhav',
    ownerContact: '+91 97640 51239',
    location: 'Solapur, Maharashtra',
    healthConcern: 'Acute abdominal bloating and restlessness reported after grazing',
    priority: 'Critical',
    status: 'Open',
    assignedVeterinarian: 'Dr. Priya Nair (Sample)',
    reportedDate: '14 May 2026',
    lastUpdatedDate: '14 May 2026',
    treatmentNotes:
      'Sample note: Urgent veterinary dispatch initiated; owner instructed to seek immediate qualified veterinary care.',
  },
]

