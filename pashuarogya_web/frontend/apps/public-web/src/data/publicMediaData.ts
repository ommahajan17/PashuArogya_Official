export type MotionVariant = 'zoom-right' | 'pan-left' | 'zoom-up'

export type HeroTelemetryKind = 'pulse' | 'ecg' | 'radar'

export interface AmbientScene {
  id: string
  title: string
  imageUrl: string
  alt: string
  motion: MotionVariant
  objectPosition?: string
}

export interface PageHeroVisualConfig {
  badge: string
  telemetryKind: HeroTelemetryKind
  title: string
  subtitle: string
  headingId: string
  scenes: readonly AmbientScene[]
}

export interface PhotoShowcaseItem {
  id: string
  title: string
  description: string
  badge: string
  imageUrl: string
  alt: string
}

export const HOME_HERO_SCENES: readonly AmbientScene[] = [
  {
    id: 'home-cattle',
    title: 'Pasture Herd Vitality',
    imageUrl: '/images/hero-cattle.png',
    alt: 'Healthy Indian cattle grazing across a vibrant emerald pasture',
    motion: 'zoom-right',
    objectPosition: '62% 62%',
  },
  {
    id: 'home-farmer',
    title: 'Farmer & Gir Dairy Cow',
    imageUrl: '/images/showcase/hero-dairy-pasture.jpg',
    alt: 'Smiling Indian dairy farmer standing beside a healthy Gir cow in morning pasture',
    motion: 'pan-left',
    objectPosition: '60% 35%',
  },
  {
    id: 'home-care-banner',
    title: 'Mother Cow & Calf Wellness',
    imageUrl: '/images/showcase/pashuarogya-care-banner.jpg',
    alt: 'Healthy cow and calf thriving on sunlit pasture near care center',
    motion: 'zoom-up',
    objectPosition: '64% 40%',
  },
  {
    id: 'home-vet-visit',
    title: 'On-Field Veterinary Care',
    imageUrl: '/images/showcase/vet-field-checkup.jpg',
    alt: 'Indian veterinarian examining cattle with stethoscope in rural courtyard',
    motion: 'zoom-right',
    objectPosition: '60% 35%',
  },
]

export const PAGE_HERO_CONFIGS: Record<
  | 'about'
  | 'how-it-works'
  | 'ai-health'
  | 'for-farmers'
  | 'for-veterinarians'
  | 'for-goshalas'
  | 'for-pharmacies'
  | 'community-health'
  | 'contact',
  PageHeroVisualConfig
> = {
  about: {
    badge: 'Public Initiative',
    telemetryKind: 'pulse',
    headingId: 'about-hero-heading',
    title: 'About PashuArogya',
    subtitle:
      'PashuArogya is an AI-powered rural livestock healthcare platform dedicated to preventive care, early symptom triage, digital health passports, and connected community animal welfare across India.',
    scenes: [
      {
        id: 'about-vet',
        title: 'Clinician & Farmer Trust',
        imageUrl: '/images/showcase/vet-field-checkup.jpg',
        alt: 'Indian veterinarian examining dairy cattle health carefully beside rural farm shed',
        motion: 'zoom-right',
        objectPosition: '55% 30%',
      },
      {
        id: 'about-family',
        title: 'Farmers & Healthy Herds',
        imageUrl: '/images/showcase/vet-connect-recovery.jpg',
        alt: 'Smiling rural dairy farmer, veterinarian with green health tablet, cow, and calf outdoors',
        motion: 'pan-left',
        objectPosition: '50% 30%',
      },
      {
        id: 'about-goshala',
        title: 'Community & Sanctuary Care',
        imageUrl: '/images/showcase/goshala-sanctuary-1.jpg',
        alt: 'Clean neem-shaded rural shelter courtyard protecting indigenous cows',
        motion: 'zoom-up',
        objectPosition: '50% 45%',
      },
    ],
  },
  'how-it-works': {
    badge: 'Simple App Flow',
    telemetryKind: 'pulse',
    headingId: 'how-it-works-hero-heading',
    title: 'How PashuArogya Works',
    subtitle:
      'One simple journey — scan animal symptoms, get instant AI checkup guidance, connect to a vet doctor, and find medicine nearby.',
    scenes: [
      {
        id: 'hiw-app-flow',
        title: 'Connected 4-Stage App Flow',
        imageUrl: '/images/showcase/workflow-app-flow.jpg',
        alt: 'Farmer holding tablet showing PashuArogya digital Health Passport with visual care workflow icons',
        motion: 'zoom-right',
        objectPosition: '50% 35%',
      },
      {
        id: 'hiw-app-capture',
        title: 'Step 1 • Scan Cow & Ear Tag',
        imageUrl: '/images/showcase/workflow-app-capture.jpg',
        alt: 'Farmer capturing cow photo inside PashuArogya green smartphone viewfinder frame',
        motion: 'pan-left',
        objectPosition: '52% 40%',
      },
      {
        id: 'hiw-daily-alerts',
        title: 'Step 2 • Live Health Alerts',
        imageUrl: '/images/showcase/farmer-mobile-alert.jpg',
        alt: 'Farmer checking livestock health guidance on smartphone beside dairy cow',
        motion: 'zoom-up',
        objectPosition: '50% 30%',
      },
    ],
  },
  'ai-health': {
    badge: 'Early Risk Check',
    telemetryKind: 'ecg',
    headingId: 'ai-hero-heading',
    title: 'AI-Powered Animal Health Support',
    subtitle:
      'Snap a photo or speak animal symptoms — AI checks early risk signs in seconds and prepares a clear summary for your vet.',
    scenes: [
      {
        id: 'ai-capture',
        title: 'Step 1 • Photo AI Symptom Scan',
        imageUrl: '/images/showcase/ai-symptom-scan.jpg',
        alt: 'Indian farmer scanning brown cow with emerald green smartphone AI viewfinder',
        motion: 'zoom-right',
        objectPosition: '50% 45%',
      },
      {
        id: 'ai-ear-tag',
        title: 'Step 2 • Health Card Screening',
        imageUrl: '/images/showcase/workflow-app-capture.jpg',
        alt: 'Smartphone app identifying livestock ear tag and capturing health cues',
        motion: 'pan-left',
        objectPosition: '50% 40%',
      },
      {
        id: 'ai-triage',
        title: 'Step 3 • Vet Triage Report',
        imageUrl: '/images/showcase/ai-vet-triage-screen.jpg',
        alt: 'Indian veterinarian holding digital triage summary tablet beside dairy cow',
        motion: 'zoom-up',
        objectPosition: '50% 35%',
      },
    ],
  },
  'for-farmers': {
    badge: 'Rural Livestock Guardians',
    telemetryKind: 'pulse',
    headingId: 'farmers-hero-heading',
    title: 'Empowering Farmers with Preventive Care',
    subtitle:
      'Helping dairy farmers and livestock owners spot early warning signs, preserve digital Health Passports, reach verified veterinarians, and locate essential animal medicines nearby.',
    scenes: [
      {
        id: 'farm-gir',
        title: 'Gir Cattle & Farmers',
        imageUrl: '/images/showcase/hero-dairy-pasture.jpg',
        alt: 'Dairy farmer smiling beside healthy reddish-brown Gir cow',
        motion: 'zoom-right',
      },
      {
        id: 'farm-phone',
        title: 'Voice & Photo Checkups',
        imageUrl: '/images/showcase/farmer-mobile-alert.jpg',
        alt: 'Farmer checking animal health alert on phone beside dairy cow',
        motion: 'pan-left',
      },
      {
        id: 'farm-flock',
        title: 'Goats, Sheep & Buffaloes',
        imageUrl: '/images/showcase/hero-goat-sheep-buffalo.jpg',
        alt: 'Black Murrah buffaloes, brown-and-white goats, and woolly sheep grazing peacefully together on green pasture',
        motion: 'zoom-up',
      },
    ],
  },
  'for-veterinarians': {
    badge: 'Licensed Clinical Practice',
    telemetryKind: 'pulse',
    headingId: 'vet-hero-heading',
    title: 'Clinical Precision for Veterinarians',
    subtitle:
      'Equipping verified veterinary doctors with pre-triaged visual case histories, digital animal Health Passports, and streamlined rural consultation coordination.',
    scenes: [
      {
        id: 'vet-digital',
        title: 'Digital Case Review',
        imageUrl: '/images/showcase/vet-portrait-clinic.jpg',
        alt: 'Indian veterinarian inspecting digital animal cases inside clinic',
        motion: 'zoom-right',
      },
      {
        id: 'vet-field-visit',
        title: 'On-Farm Diagnostics',
        imageUrl: '/images/showcase/vet-field-checkup.jpg',
        alt: 'Doctor using stethoscope on dairy cow in village courtyard',
        motion: 'pan-left',
      },
      {
        id: 'vet-team-care',
        title: 'Collaborative Treatment',
        imageUrl: '/images/showcase/health-case-care.jpg',
        alt: 'Veterinary team caring for dairy cattle in sheltered bay',
        motion: 'zoom-up',
      },
    ],
  },
  'for-goshalas': {
    badge: 'Shelter & Herd Stewardship',
    telemetryKind: 'pulse',
    headingId: 'goshala-hero-heading',
    title: 'Dedicated Health Tracking for Goshalas',
    subtitle:
      'Supporting cow sanctuaries and animal shelters with structured intake dossiers, communal herd vaccination calendars, and timely veterinary visit coordination.',
    scenes: [
      {
        id: 'gsh-yard',
        title: 'Neem-Shaded Courtyards',
        imageUrl: '/images/showcase/goshala-sanctuary-1.jpg',
        alt: 'Sunlit peaceful Indian Goshala courtyard with indigenous cows',
        motion: 'zoom-right',
      },
      {
        id: 'gsh-feed',
        title: 'Daily Green Fodder Care',
        imageUrl: '/images/showcase/goshala-feeding-care.jpg',
        alt: 'Caretaker feeding fresh green grass to indigenous cattle inside shelter',
        motion: 'pan-left',
      },
      {
        id: 'gsh-calves',
        title: 'Indigenous Herd Welfare',
        imageUrl: '/images/showcase/pashuarogya-care-banner.jpg',
        alt: 'Calm dairy cow and young calf grazing in sanctuary pasture',
        motion: 'zoom-up',
      },
    ],
  },
  'for-pharmacies': {
    badge: 'Verified Medicine Supply',
    telemetryKind: 'pulse',
    headingId: 'pharmacy-hero-heading',
    title: 'Trusted Veterinary Pharmacies',
    subtitle:
      'Connecting licensed local veterinary medical stores with nearby farmers through transparent real-time medicine availability and responsible prescription stewardship.',
    scenes: [
      {
        id: 'phm-interior',
        title: 'Clean Dispensary Counters',
        imageUrl: '/images/showcase/pharmacy-storefront.jpg',
        alt: 'Modern spotless green-and-white veterinary pharmacy store interior',
        motion: 'zoom-right',
      },
      {
        id: 'phm-bottles',
        title: 'Verified Stock Availability',
        imageUrl: '/images/showcase/pharmacy-dispensing.jpg',
        alt: 'Veterinary pharmacist checking green-labeled animal medicine vials',
        motion: 'pan-left',
      },
      {
        id: 'phm-reach',
        title: 'Farmer Store Discovery',
        imageUrl: '/images/showcase/farmer-mobile-alert.jpg',
        alt: 'Farmer viewing nearby veterinary stock confirmation on smartphone',
        motion: 'zoom-up',
      },
    ],
  },
  'community-health': {
    badge: 'Regional Biosecurity',
    telemetryKind: 'radar',
    headingId: 'community-hero-heading',
    title: 'Community Health Intelligence',
    subtitle:
      'Safeguarding village and district herds through privacy-preserving symptom aggregation, veterinarian-verified seasonal advisories, and early preventive awareness.',
    scenes: [
      {
        id: 'com-camp',
        title: 'Village Animal Health Camp',
        imageUrl: '/images/showcase/community-village-camp.jpg',
        alt: 'Indian veterinarian examining cattle with rural dairy farmers under neem shade beside village dispensary',
        motion: 'zoom-right',
        objectPosition: '50% 35%',
      },
      {
        id: 'com-grazing',
        title: 'Shared Village Herd Protection',
        imageUrl: '/images/showcase/hero-goat-sheep-buffalo.jpg',
        alt: 'Buffaloes, goats, and sheep grazing peacefully together on green communal village pasture',
        motion: 'pan-left',
        objectPosition: '50% 45%',
      },
      {
        id: 'com-advisory',
        title: 'Cooperative Farmer Advisories',
        imageUrl: '/images/showcase/community-local-advisory.jpg',
        alt: 'Rural farmers gathering outdoors with local livestock worker to view verified community mobile alerts',
        motion: 'zoom-up',
        objectPosition: '50% 32%',
      },
    ],
  },
  contact: {
    badge: 'Connect With PashuArogya',
    telemetryKind: 'pulse',
    headingId: 'contact-hero-heading',
    title: 'Contact & Onboarding Inquiries',
    subtitle:
      'Reach out regarding veterinary registration, goshala partnerships, pharmacy network integration, or platform guidance across rural healthcare ecosystems.',
    scenes: [
      {
        id: 'cnt-farmer',
        title: 'Community Support',
        imageUrl: '/images/showcase/farmer-mobile-alert.jpg',
        alt: 'Farmer checking digital updates beside dairy cattle',
        motion: 'zoom-right',
      },
      {
        id: 'cnt-vet',
        title: 'Clinician Onboarding',
        imageUrl: '/images/showcase/vet-portrait-clinic.jpg',
        alt: 'Indian veterinarian reviewing platform standards inside clinic',
        motion: 'pan-left',
      },
      {
        id: 'cnt-phm',
        title: 'Pharmacy Verification',
        imageUrl: '/images/showcase/pharmacy-storefront.jpg',
        alt: 'Verified emerald-and-white veterinary medical store',
        motion: 'zoom-up',
      },
    ],
  },
}

export const HOME_PORTAL_SHOWCASE = [
  {
    id: 'portal-farmers',
    route: 'for-farmers' as const,
    title: 'For Farmers',
    badge: 'Rural Caregivers',
    description: 'Voice-ready triage, digital Health Passports & local care.',
    imageUrl: '/images/showcase/hero-dairy-pasture.jpg',
    alt: 'Dairy farmer with healthy Gir cow in green pasture',
  },
  {
    id: 'portal-vets',
    route: 'for-veterinarians' as const,
    title: 'For Veterinarians',
    badge: 'Licensed Doctors',
    description: 'Organized photo & symptom briefs ready for field visits.',
    imageUrl: '/images/showcase/vet-portrait-clinic.jpg',
    alt: 'Female Indian veterinarian reviewing digital case tablet',
  },
  {
    id: 'portal-goshalas',
    route: 'for-goshalas' as const,
    title: 'For Goshalas',
    badge: 'Cattle Sanctuaries',
    description: 'Herd intake logs, shelter nutrition & seasonal checkups.',
    imageUrl: '/images/showcase/goshala-sanctuary-1.jpg',
    alt: 'Peaceful neem-shaded Indian Goshala courtyard',
  },
  {
    id: 'portal-pharmacies',
    route: 'for-pharmacies' as const,
    title: 'For Pharmacies',
    badge: 'Med Dispensaries',
    description: 'Real-time local medicine stock visibility for farmers.',
    imageUrl: '/images/showcase/pharmacy-storefront.jpg',
    alt: 'Modern spotless veterinary pharmacy storefront',
  },
] as const

export const HOME_ECOSYSTEM_GALLERY: readonly PhotoShowcaseItem[] = [
  {
    id: 'eco-gir',
    title: 'Indigenous Dairy Cattle',
    description: 'Longitudinal wellness tracking & seasonal vaccination schedules.',
    badge: 'Herd Care',
    imageUrl: '/images/showcase/pashuarogya-care-banner.jpg',
    alt: 'Healthy cow and calf on green meadow',
  },
  {
    id: 'eco-buffalo',
    title: 'Murrah Dairy Care',
    description: 'Early symptom observation supporting peak herd vitality.',
    badge: 'Dairy Belt',
    imageUrl: '/images/showcase/hero-murrah-buffalo.jpg',
    alt: 'Healthy Murrah buffalo beside fresh green fodder',
  },
  {
    id: 'eco-goats',
    title: 'Goat & Sheep Flocks',
    description: 'Preventive deworming and nutrition routines for small ruminants.',
    badge: 'Flock Health',
    imageUrl: '/images/showcase/hero-goat-sheep-flock.jpg',
    alt: 'Healthy Indian goats and sheep grazing together',
  },
  {
    id: 'eco-clinic',
    title: 'Clinic & Bay Triage',
    description: 'Fast clinician coordination connecting villages to vets.',
    badge: 'Clinical Care',
    imageUrl: '/images/showcase/health-case-care.jpg',
    alt: 'Veterinary team tending cattle inside sheltered clinic bay',
  },
]

export const FARMER_SPECIES_SHOWCASE: readonly PhotoShowcaseItem[] = [
  {
    id: 'fs-cow',
    title: 'Gir & Sahiwal Dairy Cows',
    description: 'Maintain permanent digital Health Passports from calfhood.',
    badge: 'Dairy Cattle',
    imageUrl: '/images/showcase/hero-dairy-pasture.jpg',
    alt: 'Farmer standing beside healthy Gir cow',
  },
  {
    id: 'fs-buffalo',
    title: 'Murrah & Dairy Buffaloes',
    description: 'Catch mastitis, feed drops, and seasonal stress early.',
    badge: 'Buffaloes',
    imageUrl: '/images/showcase/hero-murrah-buffalo.jpg',
    alt: 'Healthy Murrah buffalo at dairy courtyard',
  },
  {
    id: 'fs-goats',
    title: 'Goats & Grazing Flocks',
    description: 'Simple deworming schedules and local pharmacy lookup.',
    badge: 'Small Ruminants',
    imageUrl: '/images/showcase/hero-goat-sheep-flock.jpg',
    alt: 'Healthy Indian goats and sheep in green meadow',
  },
]

export const VET_PRACTICE_SHOWCASE: readonly PhotoShowcaseItem[] = [
  {
    id: 'vp-tablet',
    title: 'Structured Case Intake',
    description: 'Review photos, voice notes, and history before arriving on-site.',
    badge: 'Tele-Triage',
    imageUrl: '/images/showcase/vet-portrait-clinic.jpg',
    alt: 'Indian veterinarian inspecting digital records on tablet',
  },
  {
    id: 'vp-field',
    title: 'On-Field Clinical Care',
    description: 'Reach rural dairy homesteads equipped for targeted treatment.',
    badge: 'Field Visits',
    imageUrl: '/images/showcase/vet-field-checkup.jpg',
    alt: 'Veterinarian examining dairy cow with stethoscope',
  },
  {
    id: 'vp-bay',
    title: 'Guided Recovery Plans',
    description: 'Coordinate prescriptions with verified regional medical stores.',
    badge: 'Continuity',
    imageUrl: '/images/showcase/health-case-care.jpg',
    alt: 'Two veterinary clinicians caring for cow in clinic bay',
  },
]

export const GOSHALA_LIFE_SHOWCASE: readonly PhotoShowcaseItem[] = [
  {
    id: 'gl-yard',
    title: 'Peaceful Shelter Courtyards',
    description: 'Organize sanctuary capacity across open shaded paddocks.',
    badge: 'Welfare',
    imageUrl: '/images/showcase/goshala-sanctuary-1.jpg',
    alt: 'Peaceful sunlit Indian Goshala courtyard',
  },
  {
    id: 'gl-feed',
    title: 'Nutrition & Fodder Routines',
    description: 'Monitor daily feeding care and mineral supplement schedules.',
    badge: 'Daily Care',
    imageUrl: '/images/showcase/goshala-feeding-care.jpg',
    alt: 'Caretaker feeding fresh green fodder to indigenous cows',
  },
  {
    id: 'gl-calf',
    title: 'Maternal & Calf Records',
    description: 'Preserve transfer histories cleanly upon every rescued intake.',
    badge: 'Health Passport',
    imageUrl: '/images/showcase/pashuarogya-care-banner.jpg',
    alt: 'Mother cow and calf grazing on pasture',
  },
]

export const PHARMACY_MEDICINE_SHOWCASE: readonly PhotoShowcaseItem[] = [
  {
    id: 'pm-amox',
    title: 'Amoxicillin 500mg',
    description: 'Prescription antibacterial bolus dispensed with valid vet Rx.',
    badge: 'Antibacterial',
    imageUrl: '/images/medicines/amoxicillin-500mg.jpg',
    alt: 'Amoxicillin 500mg veterinary bolus pack',
  },
  {
    id: 'pm-iver',
    title: 'Ivermectin 10ml',
    description: 'Antiparasitic veterinary injection vial stocked locally.',
    badge: 'Antiparasitic',
    imageUrl: '/images/medicines/ivermectin-10ml.jpg',
    alt: 'Ivermectin 10ml sterile veterinary vial',
  },
  {
    id: 'pm-calc',
    title: 'Calcium Supplement',
    description: 'Chelated liquid calcium & vitamin boost for lactating cattle.',
    badge: 'Supplement',
    imageUrl: '/images/medicines/calcium-supplement.jpg',
    alt: 'Liquid chelated calcium veterinary jar',
  },
  {
    id: 'pm-dew',
    title: 'Dewormer Plus',
    description: 'Oral suspension deworming formula for seasonal herd rounds.',
    badge: 'Anthelmintic',
    imageUrl: '/images/medicines/dewormer-plus.jpg',
    alt: 'Dewormer Plus veterinary oral suspension bottle',
  },
  {
    id: 'pm-min',
    title: 'Mineral Mixture 1kg',
    description: 'Balanced trace mineral powder for daily livestock nutrition.',
    badge: 'Nutrition',
    imageUrl: '/images/medicines/mineral-mixture.jpg',
    alt: 'Mineral Mixture 1kg jar for livestock',
  },
  {
    id: 'pm-vitb',
    title: 'Vitamin B Complex',
    description: 'Supportive recovery injectable solution verified in stores.',
    badge: 'Supportive',
    imageUrl: '/images/medicines/vitamin-b-complex.jpg',
    alt: 'Vitamin B Complex 100ml veterinary bottle',
  },
]

export const COMMUNITY_VISUAL_SHOWCASE: readonly PhotoShowcaseItem[] = [
  {
    id: 'cv-hub',
    title: 'Block-Level Privacy',
    description: 'Aggregated district insights without exposing farm identities.',
    badge: 'Privacy-Safe',
    imageUrl: '/images/showcase/rural-hub-analytics.jpg',
    alt: 'Aerial view of Indian rural agricultural hub',
  },
  {
    id: 'cv-vet',
    title: 'Human-Verified Advisories',
    description: 'Every symptom cluster is reviewed by clinicians before alerts.',
    badge: 'Vet Verified',
    imageUrl: '/images/showcase/vet-portrait-clinic.jpg',
    alt: 'Veterinary doctor reviewing alerts on clinic tablet',
  },
  {
    id: 'cv-farmer',
    title: 'Actionable Village Notices',
    description: 'Timely disinfection & vaccination reminders sent to farmers.',
    badge: 'Early Prevention',
    imageUrl: '/images/showcase/farmer-mobile-alert.jpg',
    alt: 'Farmer checking advisory alert on phone near cow',
  },
]
