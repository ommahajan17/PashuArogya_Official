import type { StatusBadgeVariant } from '../../components/StatusBadge'

export type AnimalSpecies = 'Cow' | 'Buffalo' | 'Goat' | 'Sheep'

export type AnimalHealthStatus = 'Healthy' | 'Under Treatment' | 'Critical'

export type AnimalGender = 'Female' | 'Male'

export interface AdminAnimalRecord {
  id: string
  name: string
  species: AnimalSpecies
  breed: string
  age: string
  gender: AnimalGender
  ownerName: string
  ownerContact: string
  location: string
  registrationDate: string
  healthStatus: AnimalHealthStatus
}

export const ANIMAL_SPECIES_OPTIONS: readonly AnimalSpecies[] = [
  'Cow',
  'Buffalo',
  'Goat',
  'Sheep',
]

export const ANIMAL_HEALTH_STATUS_OPTIONS: readonly AnimalHealthStatus[] = [
  'Healthy',
  'Under Treatment',
  'Critical',
]

export function getAnimalHealthBadgeVariant(
  status: AnimalHealthStatus,
): StatusBadgeVariant {
  switch (status) {
    case 'Healthy':
      return 'success'
    case 'Under Treatment':
      return 'warning'
    case 'Critical':
      return 'danger'
  }
}

export function getSpeciesAbbreviation(species: AnimalSpecies): string {
  switch (species) {
    case 'Cow':
      return 'CW'
    case 'Buffalo':
      return 'BF'
    case 'Goat':
      return 'GT'
    case 'Sheep':
      return 'SH'
  }
}

/**
 * Fictional frontend-only sample animal dataset for UI demonstration.
 * These records do not represent actual registered PashuArogya livestock.
 */
export const SAMPLE_ANIMALS_DATA: readonly AdminAnimalRecord[] = [
  {
    id: 'ANM-2001',
    name: 'Gauri',
    species: 'Cow',
    breed: 'Gir',
    age: '4 years',
    gender: 'Female',
    ownerName: 'Rameshwar Patil',
    ownerContact: '+91 98230 11204',
    location: 'Baramati, Pune, Maharashtra',
    registrationDate: '16 Jan 2026',
    healthStatus: 'Healthy',
  },
  {
    id: 'ANM-2002',
    name: 'Kali',
    species: 'Buffalo',
    breed: 'Murrah',
    age: '5 years 6 months',
    gender: 'Female',
    ownerName: 'Savita Shinde',
    ownerContact: '+91 99210 65432',
    location: 'Ahmednagar, Maharashtra',
    registrationDate: '24 Jan 2026',
    healthStatus: 'Under Treatment',
  },
  {
    id: 'ANM-2003',
    name: 'Kamdhenu',
    species: 'Cow',
    breed: 'Sahiwal',
    age: '3 years',
    gender: 'Female',
    ownerName: 'Kamdhenu Goshala Trust',
    ownerContact: '+91 94220 77812',
    location: 'Kolhapur, Maharashtra',
    registrationDate: '03 Feb 2026',
    healthStatus: 'Healthy',
  },
  {
    id: 'ANM-2004',
    name: 'Moti',
    species: 'Goat',
    breed: 'Osmanabadi',
    age: '1 year 8 months',
    gender: 'Male',
    ownerName: 'Dattatray Jadhav',
    ownerContact: '+91 97640 51239',
    location: 'Solapur, Maharashtra',
    registrationDate: '11 Feb 2026',
    healthStatus: 'Healthy',
  },
  {
    id: 'ANM-2005',
    name: 'Lakshmi',
    species: 'Buffalo',
    breed: 'Pandharpuri',
    age: '6 years',
    gender: 'Female',
    ownerName: 'Sunita Pawar',
    ownerContact: '+91 99224 78310',
    location: 'Indapur, Pune, Maharashtra',
    registrationDate: '19 Feb 2026',
    healthStatus: 'Critical',
  },
  {
    id: 'ANM-2006',
    name: 'Champa',
    species: 'Sheep',
    breed: 'Deccani',
    age: '2 years',
    gender: 'Female',
    ownerName: 'Babanrao More',
    ownerContact: '+91 98502 33419',
    location: 'Satara, Maharashtra',
    registrationDate: '27 Feb 2026',
    healthStatus: 'Healthy',
  },
  {
    id: 'ANM-2007',
    name: 'Nandi',
    species: 'Cow',
    breed: 'Khillar',
    age: '4 years 6 months',
    gender: 'Male',
    ownerName: 'Gopalkrishna Gorakshan Kendra',
    ownerContact: '+91 98231 90871',
    location: 'Aurangabad, Maharashtra',
    registrationDate: '06 Mar 2026',
    healthStatus: 'Healthy',
  },
  {
    id: 'ANM-2008',
    name: 'Radha',
    species: 'Cow',
    breed: 'Red Sindhi',
    age: '3 years 4 months',
    gender: 'Female',
    ownerName: 'Vilasrao Deshmukh',
    ownerContact: '+91 94218 60921',
    location: 'Latur, Maharashtra',
    registrationDate: '14 Mar 2026',
    healthStatus: 'Under Treatment',
  },
  {
    id: 'ANM-2009',
    name: 'Bhima',
    species: 'Buffalo',
    breed: 'Jaffarabadi',
    age: '5 years',
    gender: 'Male',
    ownerName: 'Haribhau Kale',
    ownerContact: '+91 97633 19044',
    location: 'Nashik, Maharashtra',
    registrationDate: '22 Mar 2026',
    healthStatus: 'Healthy',
  },
  {
    id: 'ANM-2010',
    name: 'Bijli',
    species: 'Goat',
    breed: 'Sirohi',
    age: '2 years 2 months',
    gender: 'Female',
    ownerName: 'Rekha Gaikwad',
    ownerContact: '+91 98907 42118',
    location: 'Sangli, Maharashtra',
    registrationDate: '02 Apr 2026',
    healthStatus: 'Under Treatment',
  },
  {
    id: 'ANM-2011',
    name: 'Sona',
    species: 'Sheep',
    breed: 'Nellore',
    age: '1 year 6 months',
    gender: 'Female',
    ownerName: 'Mallikarjun Patil',
    ownerContact: '+91 98452 77801',
    location: 'Belagavi, Karnataka',
    registrationDate: '10 Apr 2026',
    healthStatus: 'Healthy',
  },
  {
    id: 'ANM-2012',
    name: 'Tulasi',
    species: 'Cow',
    breed: 'Gir',
    age: '7 years',
    gender: 'Female',
    ownerName: 'Shree Govind Goshala Samiti',
    ownerContact: '+91 98509 41200',
    location: 'Jalgaon, Maharashtra',
    registrationDate: '18 Apr 2026',
    healthStatus: 'Critical',
  },
  {
    id: 'ANM-2013',
    name: 'Ganga',
    species: 'Buffalo',
    breed: 'Murrah',
    age: '4 years 2 months',
    gender: 'Female',
    ownerName: 'Rameshwar Patil',
    ownerContact: '+91 98230 11204',
    location: 'Baramati, Pune, Maharashtra',
    registrationDate: '29 Apr 2026',
    healthStatus: 'Healthy',
  },
  {
    id: 'ANM-2014',
    name: 'Heera',
    species: 'Goat',
    breed: 'Sangamneri',
    age: '2 years 6 months',
    gender: 'Male',
    ownerName: 'Savita Shinde',
    ownerContact: '+91 99210 65432',
    location: 'Ahmednagar, Maharashtra',
    registrationDate: '08 May 2026',
    healthStatus: 'Under Treatment',
  },
  {
    id: 'ANM-2015',
    name: 'Badal',
    species: 'Sheep',
    breed: 'Deccani',
    age: '3 years',
    gender: 'Male',
    ownerName: 'Dattatray Jadhav',
    ownerContact: '+91 97640 51239',
    location: 'Solapur, Maharashtra',
    registrationDate: '19 May 2026',
    healthStatus: 'Healthy',
  },
]
