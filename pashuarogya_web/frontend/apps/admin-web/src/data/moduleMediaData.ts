import type { AnimalSpecies } from '../pages/animals/animalsData'
import type { UserRole } from '../pages/users/usersData'

export interface EntityMediaAsset {
  src: string
  alt: string
}

export function getUserRoleMedia(role: UserRole): EntityMediaAsset {
  switch (role) {
    case 'Farmer':
      return {
        src: '/images/showcase/farmer-mobile-alert.jpg',
        alt: 'Livestock farmer using PashuArogya mobile companion',
      }
    case 'Veterinarian':
      return {
        src: '/images/showcase/vet-portrait-clinic.jpg',
        alt: 'Registered veterinarian at animal care clinic',
      }
    case 'Pharmacy':
      return {
        src: '/images/showcase/pharmacy-storefront.jpg',
        alt: 'Licensed veterinary medical pharmacy storefront',
      }
    case 'Goshala':
      return {
        src: '/images/showcase/goshala-sanctuary-1.jpg',
        alt: 'Indigenous cattle sanctuary and goshala shelter',
      }
    case 'Admin':
      return {
        src: '/images/showcase/rural-hub-analytics.jpg',
        alt: 'PashuArogya regional administration workspace',
      }
  }
}

export function getAnimalSpeciesMedia(species: AnimalSpecies): EntityMediaAsset {
  switch (species) {
    case 'Cow':
      return {
        src: '/images/showcase/hero-dairy-pasture.jpg',
        alt: 'Registered indigenous dairy cow on rural pasture',
      }
    case 'Buffalo':
      return {
        src: '/images/showcase/hero-murrah-buffalo.jpg',
        alt: 'Registered dairy buffalo livestock profile',
      }
    case 'Goat':
    case 'Sheep':
      return {
        src: '/images/showcase/hero-goat-sheep-flock.jpg',
        alt: `Registered ${species.toLowerCase()} herd profile`,
      }
  }
}

export function getVeterinarianMedia(indexHint = 0): EntityMediaAsset {
  return indexHint % 2 === 0
    ? {
        src: '/images/showcase/vet-portrait-clinic.jpg',
        alt: 'Veterinary doctor at livestock clinic',
      }
    : {
        src: '/images/showcase/vet-field-checkup.jpg',
        alt: 'Field veterinarian conducting livestock health exam',
      }
}

export function getPharmacyMedia(indexHint = 0): EntityMediaAsset {
  return indexHint % 2 === 0
    ? {
        src: '/images/showcase/pharmacy-storefront.jpg',
        alt: 'Veterinary medical store entrance',
      }
    : {
        src: '/images/showcase/pharmacy-dispensing.jpg',
        alt: 'Veterinary pharmacy dispensing medicines',
      }
}

export function getGoshalaMedia(indexHint = 0): EntityMediaAsset {
  return indexHint % 2 === 0
    ? {
        src: '/images/showcase/goshala-sanctuary-1.jpg',
        alt: 'Goshala sanctuary shelter housing cattle',
      }
    : {
        src: '/images/showcase/goshala-feeding-care.jpg',
        alt: 'Caretakers feeding cattle inside goshala shed',
      }
}

export const HEALTH_CASE_CLINICAL_MEDIA: EntityMediaAsset = {
  src: '/images/showcase/health-case-care.jpg',
  alt: 'Veterinary clinical assessment of livestock patient',
}

export const NOTIFICATION_DISPATCH_MEDIA: EntityMediaAsset = {
  src: '/images/showcase/farmer-mobile-alert.jpg',
  alt: 'Notification alert viewed on mobile portal',
}

export interface SampleMedicineCatalogItem {
  name: string
  form: string
  category: string
  image: string
  status: 'In Stock' | 'Low Stock'
}

export const SAMPLE_PHARMACY_ITEMS: readonly SampleMedicineCatalogItem[] = [
  {
    name: 'Amoxicillin 500mg',
    form: 'Bolus',
    category: 'Antibacterial (Rx)',
    image: '/images/medicines/amoxicillin-500mg.jpg',
    status: 'In Stock',
  },
  {
    name: 'Dewormer Plus',
    form: 'Oral Suspension',
    category: 'Antiparasitic',
    image: '/images/medicines/dewormer-plus.jpg',
    status: 'In Stock',
  },
  {
    name: 'Mineral Mixture 1kg',
    form: 'Powder',
    category: 'Nutrition Supplement',
    image: '/images/medicines/mineral-mixture.jpg',
    status: 'In Stock',
  },
  {
    name: 'Calcium Supplement',
    form: 'Liquid 1000ml',
    category: 'Mineral Supplement',
    image: '/images/medicines/calcium-supplement.jpg',
    status: 'Low Stock',
  },
]
