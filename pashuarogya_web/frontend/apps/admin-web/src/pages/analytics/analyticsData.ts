import type { StatusBadgeVariant } from '../../components/StatusBadge'

export type AnalyticsMonthPeriod =
  | 'January 2026'
  | 'February 2026'
  | 'March 2026'
  | 'April 2026'

export type AnalyticsActivityLevel = 'High Activity' | 'Steady' | 'Emerging'

export interface RegionalAnalyticsRecord {
  id: string
  state: string
  districtHub: string
  month: AnalyticsMonthPeriod
  primarySpecies: string
  sampleUsers: number
  sampleAnimals: number
  sampleHealthCases: number
  resolvedHealthCases: number
  verifiedVeterinarians: number
  registeredGoshalas: number
  registeredPharmacies: number
  activityLevel: AnalyticsActivityLevel
}

export const ANALYTICS_PERIOD_OPTIONS: readonly AnalyticsMonthPeriod[] = [
  'January 2026',
  'February 2026',
  'March 2026',
  'April 2026',
]

export const ANALYTICS_STATE_OPTIONS: readonly string[] = [
  'Maharashtra',
  'Gujarat',
  'Rajasthan',
  'Punjab',
  'Uttar Pradesh',
  'Tamil Nadu',
  'Karnataka',
  'Haryana',
  'Madhya Pradesh',
  'Telangana',
  'West Bengal',
  'Odisha',
]

export function getActivityLevelBadgeVariant(
  level: AnalyticsActivityLevel
): StatusBadgeVariant {
  switch (level) {
    case 'High Activity':
      return 'success'
    case 'Steady':
      return 'info'
    case 'Emerging':
      return 'neutral'
  }
}

/**
 * Fictional regional and monthly analytics records for frontend-only UI demonstration.
 * All metrics are internally consistent across monthly and state aggregations
 * and do not represent live production usage or real livestock surveillance.
 */
export const SAMPLE_REGIONAL_ANALYTICS_DATA: readonly RegionalAnalyticsRecord[] =
  [
    {
      id: 'ANL-101',
      state: 'Maharashtra',
      districtHub: 'Pune & Baramati Dairy Belt',
      month: 'January 2026',
      primarySpecies: 'Cow & Buffalo',
      sampleUsers: 145,
      sampleAnimals: 410,
      sampleHealthCases: 18,
      resolvedHealthCases: 15,
      verifiedVeterinarians: 12,
      registeredGoshalas: 4,
      registeredPharmacies: 14,
      activityLevel: 'High Activity',
    },
    {
      id: 'ANL-102',
      state: 'Gujarat',
      districtHub: 'Anand & Mehsana Cooperative Zone',
      month: 'January 2026',
      primarySpecies: 'Cow (Gir) & Buffalo',
      sampleUsers: 130,
      sampleAnimals: 385,
      sampleHealthCases: 15,
      resolvedHealthCases: 13,
      verifiedVeterinarians: 10,
      registeredGoshalas: 5,
      registeredPharmacies: 12,
      activityLevel: 'High Activity',
    },
    {
      id: 'ANL-103',
      state: 'Rajasthan',
      districtHub: 'Jaipur & Sikar Pastoral Cluster',
      month: 'January 2026',
      primarySpecies: 'Cow, Goat & Sheep',
      sampleUsers: 110,
      sampleAnimals: 340,
      sampleHealthCases: 14,
      resolvedHealthCases: 11,
      verifiedVeterinarians: 8,
      registeredGoshalas: 6,
      registeredPharmacies: 9,
      activityLevel: 'Steady',
    },
    {
      id: 'ANL-104',
      state: 'Punjab',
      districtHub: 'Ludhiana & Jalandhar Dairy Corridor',
      month: 'February 2026',
      primarySpecies: 'Buffalo (Murrah) & Cow',
      sampleUsers: 125,
      sampleAnimals: 360,
      sampleHealthCases: 16,
      resolvedHealthCases: 14,
      verifiedVeterinarians: 9,
      registeredGoshalas: 3,
      registeredPharmacies: 11,
      activityLevel: 'High Activity',
    },
    {
      id: 'ANL-105',
      state: 'Uttar Pradesh',
      districtHub: 'Mathura & Lucknow Livestock Zone',
      month: 'February 2026',
      primarySpecies: 'Cow & Buffalo',
      sampleUsers: 140,
      sampleAnimals: 395,
      sampleHealthCases: 19,
      resolvedHealthCases: 15,
      verifiedVeterinarians: 9,
      registeredGoshalas: 7,
      registeredPharmacies: 10,
      activityLevel: 'High Activity',
    },
    {
      id: 'ANL-106',
      state: 'Tamil Nadu',
      districtHub: 'Coimbatore & Erode Kongu Belt',
      month: 'February 2026',
      primarySpecies: 'Cow & Goat',
      sampleUsers: 95,
      sampleAnimals: 265,
      sampleHealthCases: 11,
      resolvedHealthCases: 9,
      verifiedVeterinarians: 7,
      registeredGoshalas: 3,
      registeredPharmacies: 8,
      activityLevel: 'Steady',
    },
    {
      id: 'ANL-107',
      state: 'Karnataka',
      districtHub: 'Hassan & Mandya Rural Cluster',
      month: 'February 2026',
      primarySpecies: 'Cow (Hallikar & Crossbred)',
      sampleUsers: 88,
      sampleAnimals: 240,
      sampleHealthCases: 10,
      resolvedHealthCases: 8,
      verifiedVeterinarians: 6,
      registeredGoshalas: 3,
      registeredPharmacies: 7,
      activityLevel: 'Steady',
    },
    {
      id: 'ANL-108',
      state: 'Haryana',
      districtHub: 'Hisar & Kurukshetra Murrah Belt',
      month: 'March 2026',
      primarySpecies: 'Buffalo & Indigenous Cow',
      sampleUsers: 105,
      sampleAnimals: 310,
      sampleHealthCases: 13,
      resolvedHealthCases: 11,
      verifiedVeterinarians: 7,
      registeredGoshalas: 4,
      registeredPharmacies: 8,
      activityLevel: 'High Activity',
    },
    {
      id: 'ANL-109',
      state: 'Madhya Pradesh',
      districtHub: 'Indore & Ujjain Malwa Region',
      month: 'March 2026',
      primarySpecies: 'Indigenous Cow (Malvi)',
      sampleUsers: 92,
      sampleAnimals: 275,
      sampleHealthCases: 12,
      resolvedHealthCases: 9,
      verifiedVeterinarians: 6,
      registeredGoshalas: 5,
      registeredPharmacies: 6,
      activityLevel: 'Steady',
    },
    {
      id: 'ANL-110',
      state: 'Maharashtra',
      districtHub: 'Nashik & Ahmednagar North Zone',
      month: 'March 2026',
      primarySpecies: 'Cow & Goat (Osmanabadi)',
      sampleUsers: 115,
      sampleAnimals: 325,
      sampleHealthCases: 14,
      resolvedHealthCases: 11,
      verifiedVeterinarians: 8,
      registeredGoshalas: 4,
      registeredPharmacies: 9,
      activityLevel: 'High Activity',
    },
    {
      id: 'ANL-111',
      state: 'Telangana',
      districtHub: 'Karimnagar & Warangal Cluster',
      month: 'March 2026',
      primarySpecies: 'Buffalo, Goat & Sheep',
      sampleUsers: 76,
      sampleAnimals: 210,
      sampleHealthCases: 9,
      resolvedHealthCases: 7,
      verifiedVeterinarians: 5,
      registeredGoshalas: 2,
      registeredPharmacies: 6,
      activityLevel: 'Emerging',
    },
    {
      id: 'ANL-112',
      state: 'West Bengal',
      districtHub: 'Nadia & Hooghly Dairy Zone',
      month: 'April 2026',
      primarySpecies: 'Cow & Goat',
      sampleUsers: 84,
      sampleAnimals: 225,
      sampleHealthCases: 11,
      resolvedHealthCases: 8,
      verifiedVeterinarians: 5,
      registeredGoshalas: 2,
      registeredPharmacies: 6,
      activityLevel: 'Steady',
    },
    {
      id: 'ANL-113',
      state: 'Odisha',
      districtHub: 'Cuttack & Puri Coastal Belt',
      month: 'April 2026',
      primarySpecies: 'Indigenous Cow & Goat',
      sampleUsers: 65,
      sampleAnimals: 180,
      sampleHealthCases: 8,
      resolvedHealthCases: 5,
      verifiedVeterinarians: 4,
      registeredGoshalas: 2,
      registeredPharmacies: 5,
      activityLevel: 'Emerging',
    },
    {
      id: 'ANL-114',
      state: 'Gujarat',
      districtHub: 'Rajkot & Saurashtra Gir Belt',
      month: 'April 2026',
      primarySpecies: 'Cow (Gir) & Buffalo',
      sampleUsers: 118,
      sampleAnimals: 350,
      sampleHealthCases: 15,
      resolvedHealthCases: 12,
      verifiedVeterinarians: 8,
      registeredGoshalas: 5,
      registeredPharmacies: 9,
      activityLevel: 'High Activity',
    },
    {
      id: 'ANL-115',
      state: 'Rajasthan',
      districtHub: 'Udaipur & Jodhpur Mewar-Marwar Belt',
      month: 'April 2026',
      primarySpecies: 'Cow, Goat & Sheep (Marwari)',
      sampleUsers: 102,
      sampleAnimals: 290,
      sampleHealthCases: 12,
      resolvedHealthCases: 10,
      verifiedVeterinarians: 6,
      registeredGoshalas: 4,
      registeredPharmacies: 7,
      activityLevel: 'Steady',
    },
  ]

