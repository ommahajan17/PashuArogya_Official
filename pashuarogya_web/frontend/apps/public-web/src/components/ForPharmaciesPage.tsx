import { useState, type CSSProperties } from 'react'
import { AmbientPageHero } from './AmbientPageHero'
import { VisualPhotoCard } from './VisualPhotoCard'
import { PHARMACY_MEDICINE_SHOWCASE } from '../data/publicMediaData'
import {
  PharmaTravelSymbol,
  PharmaEmptyShelfSymbol,
  PharmaDelayRiskSymbol,
  PharmaUnsafeSubSymbol,
  PharmaProfileSymbol,
  PharmaCatalogSymbol,
  PharmaDiscoverySymbol,
  PharmaInquirySymbol,
  PharmaTimestampSymbol,
  PharmaDesktopSymbol,
  PharmaRxMedsSymbol,
  PharmaDewormSymbol,
  PharmaMineralSymbol,
  PharmaStartRulesSymbol,
  PharmaStartLicenseSymbol,
  PharmaStartVerifySymbol,
  PharmaStartPortalSymbol,
  type PharmacySymbolComponent,
} from './icons/ForPharmaciesSymbols'

interface ForPharmaciesPageProps {
  onNavigateHome: (sectionId?: string) => void
  onNavigateHowItWorks: () => void
  onNavigateAiHealth: () => void
  onNavigateForFarmers: () => void
  onNavigateForVeterinarians: () => void
  onNavigateForGoshalas: () => void
  onNavigateAbout: () => void
}

interface PharmaChallengeCard {
  id: string
  num: string
  tag: string
  title: string
  desc: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: PharmacySymbolComponent
}

interface PharmaHelpCard {
  id: string
  tag: string
  title: string
  desc: string
  tick: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: PharmacySymbolComponent
}

interface PharmaInputCategory {
  id: string
  stepNum: string
  badge: string
  emoji: string
  title: string
  desc: string
  tick: string
  detailNote: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: PharmacySymbolComponent
}

interface ComplianceRow {
  id: string
  icon: string
  topic: string
  isAllowed: boolean
  platformRule: string
  legalRule: string
  quickRule: string
}

interface ParticipationStage {
  id: string
  num: string
  emoji: string
  status: string
  desc: string
}

interface PharmaStartStep {
  id: string
  stepNum: string
  badge: string
  title: string
  shortText: string
  actionHint: string
  resultText: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: PharmacySymbolComponent
}

type ComplianceFilter = 'all' | 'discovery' | 'strict-rx'
type FaqCategory = 'all' | 'portal' | 'rx' | 'onboarding'

interface FaqItem {
  id: string
  category: Exclude<FaqCategory, 'all'>
  categoryLabel: string
  emoji: string
  accentBg: string
  accentBorder: string
  accentText: string
  keyPoint: string
  question: string
  answer: string
}

const PHARMA_CHALLENGES: readonly PharmaChallengeCard[] = [
  {
    id: 'distance-town',
    num: '01',
    tag: 'Far Travel',
    title: 'Long Market Town Trips',
    desc: 'Farmers travel 15–30 km to sub-district stores just to check stock.',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    Symbol: PharmaTravelSymbol,
  },
  {
    id: 'out-of-stock',
    num: '02',
    tag: 'Zero Visibility',
    title: 'Wasted Empty-Shelf Visits',
    desc: 'Owners walk into stores only to find key medicines temporarily out.',
    symBg: '#fff7ed',
    symBorder: '#fed7aa',
    symRing: '#fb923c',
    Symbol: PharmaEmptyShelfSymbol,
  },
  {
    id: 'acute-delay',
    num: '03',
    tag: 'Urgent Loss',
    title: 'Acute Illness Delays',
    desc: 'Time lost hopping between multiple shops worsens sudden fevers.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: PharmaDelayRiskSymbol,
  },
  {
    id: 'unsafe-sub',
    num: '04',
    tag: 'Rx Safety',
    title: 'Improper Self-Medication',
    desc: 'Missing local medicines push caretakers toward unverified substitutes.',
    symBg: '#eef2ff',
    symBorder: '#c7d2fe',
    symRing: '#818cf8',
    Symbol: PharmaUnsafeSubSymbol,
  },
]

const PHARMA_SUPPORT_CARDS: readonly PharmaHelpCard[] = [
  {
    id: 'store-profile',
    tag: 'Store Profile',
    title: 'Verified Store Identity',
    desc: 'Display medical store name, license verification, address, and store hours.',
    tick: 'Verified rural trust',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: PharmaProfileSymbol,
  },
  {
    id: 'stock-catalog',
    tag: 'Catalog',
    title: 'Live Availability Toggles',
    desc: 'Update In Stock, Low Stock, or Out of Stock status in seconds.',
    tick: 'Clear store status',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: PharmaCatalogSymbol,
  },
  {
    id: 'farmer-reach',
    tag: 'Footfall',
    title: 'Nearby Farmer Discovery',
    desc: 'Village cattle owners confirm needed medicine availability before traveling.',
    tick: 'More ready visitors',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: PharmaDiscoverySymbol,
  },
  {
    id: 'inquiries',
    tag: 'Inquiries',
    title: 'Farmer Request Inbox',
    desc: 'Reply clearly when nearby farmers or vets ask for medicine availability.',
    tick: 'Fast farmer replies',
    symBg: '#f0fdfa',
    symBorder: '#99f6e4',
    symRing: '#2dd4bf',
    Symbol: PharmaInquirySymbol,
  },
  {
    id: 'timestamps',
    tag: 'Freshness',
    title: 'Trusted Update Timestamps',
    desc: 'Every listing shows an automatic system timestamp proving stock freshness.',
    tick: 'Real-time accuracy',
    symBg: '#f5f3ff',
    symBorder: '#ddd6fe',
    symRing: '#a78bfa',
    Symbol: PharmaTimestampSymbol,
  },
  {
    id: 'web-app',
    tag: 'Web Portal',
    title: 'Counter Web Console',
    desc: 'Run stock edits, open/closed toggles, and inquiries on your counter browser.',
    tick: 'Built for desktop use',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    Symbol: PharmaDesktopSymbol,
  },
]

const PHARMA_INPUT_TYPES: readonly PharmaInputCategory[] = [
  {
    id: 'rx-meds',
    stepNum: '01',
    badge: 'Vet Prescribed',
    emoji: '💊',
    title: 'Prescribed Medicines',
    desc: 'Help owners confirm stock of vet-ordered antibiotics, dressings, and infusions.',
    tick: 'Strict Rx required',
    detailNote: 'Scheduled drugs are dispensed strictly at the store against a valid veterinary prescription.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: PharmaRxMedsSymbol,
  },
  {
    id: 'deworm',
    stepNum: '02',
    badge: 'Parasite Care',
    emoji: '💧',
    title: 'Routine Dewormers & Care',
    desc: 'Let dairy farmers check local stock of seasonal cattle dewormers ahead of time.',
    tick: 'Saves market trips',
    detailNote: 'Farmers check seasonal dewormer syrups and tick solutions locally before leaving home.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: PharmaDewormSymbol,
  },
  {
    id: 'nutrition',
    stepNum: '03',
    badge: 'Dairy Nutrition',
    emoji: '🌿',
    title: 'Minerals & Supplements',
    desc: 'Connect farmers cleanly with calcium tonics, mineral jars, and liver support.',
    tick: 'Steady herd output',
    detailNote: 'Supports daily dairy immunity and nutritional supplementation alongside farm diets.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: PharmaMineralSymbol,
  },
]

const PHARMA_COMPLIANCE_ROWS: readonly ComplianceRow[] = [
  {
    id: 'discovery',
    icon: '🔍',
    topic: 'Stock Discovery',
    isAllowed: true,
    platformRule: 'Shows local store availability & hours',
    legalRule: 'Actual dispensing happens in-store',
    quickRule: 'PashuArogya informs farmers where medicines are available — it is NOT an online e-commerce checkout.',
  },
  {
    id: 'antibiotics',
    icon: '💊',
    topic: 'Antibiotics & Scheduled Drugs',
    isAllowed: false,
    platformRule: 'Never auto-approved for purchase',
    legalRule: 'Requires valid veterinarian prescription',
    quickRule: 'Pharmacies dispense scheduled veterinary medicines and antibiotics strictly against valid vet Rx.',
  },
  {
    id: 'dosage',
    icon: '⚖️',
    topic: 'Medical Advice & Dosing',
    isAllowed: false,
    platformRule: 'No self-medication dosage guidance',
    legalRule: 'Prescribed exclusively by licensed vets',
    quickRule: 'Platform stock listings never replace clinical examinations or official veterinary dosage directions.',
  },
  {
    id: 'status',
    icon: '🕒',
    topic: 'Stock States & Hours',
    isAllowed: true,
    platformRule: 'Updates IN_STOCK, LOW, OUT & UNKNOWN',
    legalRule: 'Includes verified store timestamp',
    quickRule: 'Live store open toggles and availability badges keep nearby farmers informed before they travel.',
  },
]

const PARTICIPATION_STAGES: readonly ParticipationStage[] = [
  {
    id: 'reg',
    num: '01',
    emoji: '📝',
    status: 'Registration',
    desc: 'Submit store name, owner contact, and mobile verification.',
  },
  {
    id: 'docs',
    num: '02',
    emoji: '🪪',
    status: 'Documentation',
    desc: 'Upload retail drug licence, pharmacist ID, and shop proof.',
  },
  {
    id: 'review',
    num: '03',
    emoji: '🛡️',
    status: 'Admin Review',
    desc: 'Admins verify licences, credentials, and store location.',
  },
  {
    id: 'access',
    num: '04',
    emoji: '✅',
    status: 'Verified Access',
    desc: 'Full Pharmacy Web App catalogue & request queue unlocked.',
  },
  {
    id: 'visible',
    num: '05',
    emoji: '🌾',
    status: 'Farmer Visibility',
    desc: 'Live medicine stock appears cleanly in the Farmer Mobile App.',
  },
]

const PHARMA_START_STEPS: readonly PharmaStartStep[] = [
  {
    id: 'rules',
    stepNum: 'Step 01',
    badge: 'Standards',
    title: 'Review Medicine Rules',
    shortText: 'Review prescription safety laws and responsible antimicrobial standards.',
    actionHint: 'Understand informational availability vs. regulated dispensing.',
    resultText: 'Safe regulatory compliance across every listed medicine.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: PharmaStartRulesSymbol,
  },
  {
    id: 'docs',
    stepNum: 'Step 02',
    badge: 'Licences',
    title: 'Prepare Drug Licences',
    shortText: 'Keep retail drug licence, pharmacist proof, and tax registration ready.',
    actionHint: 'Register cleanly online using the Pharmacy Onboarding button above.',
    resultText: 'Complete store dossier submitted for admin inspection.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: PharmaStartLicenseSymbol,
  },
  {
    id: 'verify',
    stepNum: 'Step 03',
    badge: 'Approval',
    title: 'Admin Store Check',
    shortText: 'Platform administrators verify business documents before approval.',
    actionHint: 'Ensures only genuine veterinary dispensaries serve farmers.',
    resultText: 'Verified Store badge activated for your medical store.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: PharmaStartVerifySymbol,
  },
  {
    id: 'manage',
    stepNum: 'Step 04',
    badge: 'Web Portal',
    title: 'Manage Live Stock',
    shortText: 'Update store status, medicine catalogue, and farmer inquiries daily.',
    actionHint: 'Run cleanly from your shop computer via the Pharmacy Web App.',
    resultText: 'More rural farmers find your stocked medicines faster.',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    Symbol: PharmaStartPortalSymbol,
  },
]

const PHARMA_FAQS: readonly FaqItem[] = [
  {
    id: 'phm-faq-web',
    category: 'portal',
    categoryLabel: 'Store Web Portal',
    emoji: '💻',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'Medical stores manage inventory and inquiries inside the React Pharmacy Web App.',
    question: 'Is the Pharmacy module a web portal or a mobile app?',
    answer:
      'Pharmacies use an authenticated React web portal designed for store desktop computers, while farmers check your listed stock in their mobile app.',
  },
  {
    id: 'phm-faq-states',
    category: 'portal',
    categoryLabel: 'Store Web Portal',
    emoji: '🕒',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'Supports In Stock, Low Stock, Out of Stock, and Unknown with system timestamps.',
    question: 'What medicine availability statuses can our store display?',
    answer:
      'Stores set canonical states — In Stock, Low Stock, Out of Stock, or Unknown — each displaying a fresh system timestamp.',
  },
  {
    id: 'phm-faq-ecom',
    category: 'rx',
    categoryLabel: 'Prescriptions & Stock',
    emoji: '🏪',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'Informational discovery only — all purchases happen physically at your store.',
    question: 'Does PashuArogya sell medicines online or take payment checkout?',
    answer:
      'No. The platform shows live stock availability so farmers visit your verified medical shop directly for purchasing and dispensing.',
  },
  {
    id: 'phm-faq-rx',
    category: 'rx',
    categoryLabel: 'Prescriptions & Stock',
    emoji: '🛡️',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'All scheduled drugs and antibiotics require a verified veterinary prescription.',
    question: 'Can antibiotics or scheduled medicines be issued without a vet prescription?',
    answer:
      'Never. All scheduled veterinary medicines and antibiotics require a valid practitioner prescription before pharmacy counter dispensing.',
  },
  {
    id: 'phm-faq-verify',
    category: 'onboarding',
    categoryLabel: 'Register & Verify',
    emoji: '🪪',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Drug licence, owner identity, and address are checked before store activation.',
    question: 'How are medical stores verified before becoming visible to farmers?',
    answer:
      'Administrators examine your retail drug licence, pharmacist credentials, and business registration before enabling live Farmer App discovery.',
  },
  {
    id: 'phm-faq-signup',
    category: 'onboarding',
    categoryLabel: 'Register & Verify',
    emoji: '📝',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Use the Pharmacy Portal menu in the top-right corner of the Home page.',
    question: 'How do new medical stores register and connect to the portal?',
    answer:
      'Visit the Home page and click Pharmacy Portal in the top-right corner to sign up with store and licence details, or log in to an existing account.',
  },
]

function symbolVars(item: { symBg: string; symBorder: string; symRing: string }): CSSProperties {
  return {
    ['--sym-bg' as string]: item.symBg,
    ['--sym-border' as string]: item.symBorder,
    ['--sym-ring' as string]: item.symRing,
  }
}

export function ForPharmaciesPage(_props: ForPharmaciesPageProps) {
  const [heroFocus, setHeroFocus] = useState<'stock' | 'rx' | 'web'>('stock')
  const [activeInputId, setActiveInputId] = useState<string>(PHARMA_INPUT_TYPES[0].id)
  const [complianceFilter, setComplianceFilter] = useState<ComplianceFilter>('all')
  const [activeComplianceId, setActiveComplianceId] = useState<string>('discovery')
  const [activeStageId, setActiveStageId] = useState<string>(PARTICIPATION_STAGES[0].id)
  const [activeStartIndex, setActiveStartIndex] = useState(0)
  const [faqCategory, setFaqCategory] = useState<FaqCategory>('all')
  const [activeFaqId, setActiveFaqId] = useState<string>(PHARMA_FAQS[0].id)

  const activeInput =
    PHARMA_INPUT_TYPES.find((i) => i.id === activeInputId) ?? PHARMA_INPUT_TYPES[0]

  const visibleCompliance = PHARMA_COMPLIANCE_ROWS.filter((row) => {
    if (complianceFilter === 'discovery') return row.isAllowed
    if (complianceFilter === 'strict-rx') return !row.isAllowed
    return true
  })

  const selectedCompliance =
    visibleCompliance.find((row) => row.id === activeComplianceId) ?? visibleCompliance[0]

  const activeStartStep = PHARMA_START_STEPS[activeStartIndex]

  const visibleFaqs = PHARMA_FAQS.filter(
    (item) => faqCategory === 'all' || item.category === faqCategory,
  )
  const selectedFaq = visibleFaqs.find((f) => f.id === activeFaqId) ?? visibleFaqs[0]
  const selectedFaqIndex = visibleFaqs.findIndex((f) => f.id === selectedFaq.id)

  const heroInteractiveBar = (
    <div className="pa-farmer-hero-interactive">
      <div className="pa-hero-mini-flow" aria-label="Pharmacy portal highlights">
        <button
          type="button"
          className={`pa-farmer-hero-chip ${heroFocus === 'stock' ? 'is-active' : ''}`}
          onClick={() => setHeroFocus('stock')}
        >
          <span aria-hidden="true">💊</span> Live Stock Visibility
        </button>
        <button
          type="button"
          className={`pa-farmer-hero-chip ${heroFocus === 'rx' ? 'is-active' : ''}`}
          onClick={() => setHeroFocus('rx')}
        >
          <span aria-hidden="true">🛡️</span> Prescription Rules
        </button>
        <button
          type="button"
          className={`pa-farmer-hero-chip ${heroFocus === 'web' ? 'is-active' : ''}`}
          onClick={() => setHeroFocus('web')}
        >
          <span aria-hidden="true">💻</span> Counter Web Portal
        </button>
      </div>

      <div className="pa-hero-spotlight-card">
        <span className="pa-hero-spotlight-dot" aria-hidden="true" />
        <span>
          {heroFocus === 'stock' &&
            'Show In-Stock, Low-Stock & open hours so local farmers visit knowing needed medicines are available.'}
          {heroFocus === 'rx' &&
            'Uphold responsible antimicrobial safety — scheduled drugs require valid practitioner prescriptions.'}
          {heroFocus === 'web' &&
            'Manage your medicine catalogue and farmer requests cleanly from any medical store browser.'}
        </span>
      </div>
    </div>
  )

  return (
    <article
      style={{
        width: '100%',
        backgroundColor: '#FFFFFF',
        color: 'var(--color-text-main)',
      }}
    >
      {/* 1. Interactive Pharmacy Hero + Portal Auth CTAs */}
      <AmbientPageHero
        pageKey="for-pharmacies"
        customBadge="Veterinary Pharmacy Network"
        customTitle={
          <>
            Trusted Local Care with
            <br />
            Verified Pharmacy Stock
          </>
        }
        customSubtitle="Show live medicine availability to nearby farmers while maintaining strict prescription compliance and verified store trust."
        extraContent={heroInteractiveBar}
      />

      {/* 1b. Essential Veterinary Medicines Catalogue Strip (3x2 Showcase) */}
      <section
        aria-label="Common veterinary medicines stocked across partner stores"
        style={{
          padding: '3.75rem 0',
          backgroundColor: '#F5FAF6',
          borderBottom: '1px solid var(--color-border)',
        }}
      >
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="pa-section-header">
            <span className="pa-section-eyebrow">Verified Dispensary Stock</span>
            <h2 className="pa-section-title">
              Veterinary Therapeutics &amp; Herd Nutrition in Local Stores
            </h2>
          </div>

          <div className="pa-photo-grid pa-photo-grid--three">
            {PHARMACY_MEDICINE_SHOWCASE.map((item) => (
              <VisualPhotoCard
                key={item.id}
                title={item.title}
                description={item.description}
                badge={item.badge}
                imageUrl={item.imageUrl}
                alt={item.alt}
              />
            ))}
          </div>
        </div>
      </section>

      {/* 2. Challenges in Animal Healthcare Access (Symbol-Only 4-Col Clean Cards) */}
      <section aria-labelledby="pharmacy-challenges-heading" className="pa-challenge-sym-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
            <span className="pa-challenge-eyebrow">Supply Realities</span>
            <h2
              id="pharmacy-challenges-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Challenges in Animal Healthcare Access
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Four medicine access problems that hurt farmers and local medical stores alike.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {PHARMA_CHALLENGES.map((item) => {
              const ChallengeSymbol = item.Symbol
              return (
                <article key={item.id} className="pa-challenge-sym-card">
                  <div className="pa-challenge-sym-top">
                    <span className="pa-challenge-num-pill">{item.num}</span>
                    <span className="pa-challenge-tag-pill">{item.tag}</span>
                  </div>

                  <div
                    className="pa-challenge-sym-stage"
                    style={symbolVars(item)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <ChallengeSymbol />
                  </div>

                  <h3 className="pa-challenge-sym-title">{item.title}</h3>
                  <p className="pa-challenge-sym-desc">{item.desc}</p>
                </article>
              )
            })}
          </div>
        </div>
      </section>

      {/* 3. How PashuArogya Supports Pharmacies (Animated Colorful Pharmacy Symbols) */}
      <section aria-labelledby="how-pharmacy-supports-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.6rem' }}>
            <span className="pa-section-eyebrow">Built For Store Counters</span>
            <h2
              id="how-pharmacy-supports-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              How PashuArogya Supports Pharmacies
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Six simple web tools connecting trusted veterinary stores directly with local cattle owners.
            </p>
          </div>

          <div className="pa-ai-cap-grid">
            {PHARMA_SUPPORT_CARDS.map((feature) => {
              const StoreSymbol = feature.Symbol
              return (
                <article key={feature.id} className="pa-farmer-help-card">
                  <div
                    className="pa-ai-cap-sym"
                    style={symbolVars(feature)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <StoreSymbol />
                  </div>

                  <div className="pa-farmer-help-body">
                    <span className="pa-eco-eyebrow">{feature.tag}</span>
                    <h3 className="pa-ai-cap-title">{feature.title}</h3>
                    <p className="pa-ai-cap-desc">{feature.desc}</p>
                    <span className="pa-farmer-help-tick">
                      <span aria-hidden="true">✓</span>
                      <span>{feature.tick}</span>
                    </span>
                  </div>
                </article>
              )
            })}
          </div>
        </div>
      </section>

      {/* 4. Medicine & Animal Nutrition Access (Interactive 3-Step Animated Symbol Flow) */}
      <section aria-labelledby="medicine-nutrition-heading" className="pa-ai-phase-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Essential Livestock Inputs</span>
            <h2
              id="medicine-nutrition-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Medicine &amp; Animal Nutrition Access
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Transparent local discovery across prescribed medicines, dewormers, and dairy supplements.
            </p>
          </div>

          <div className="pa-farmer-prev-row">
            {PHARMA_INPUT_TYPES.map((item, idx) => {
              const active = item.id === activeInput.id
              const ItemSymbol = item.Symbol
              return (
                <div key={item.id} className="pa-farmer-prev-slot">
                  <button
                    type="button"
                    aria-pressed={active}
                    className={`pa-farmer-prev-card ${active ? 'is-active' : ''}`}
                    onMouseEnter={() => setActiveInputId(item.id)}
                    onClick={() => setActiveInputId(item.id)}
                  >
                    <div className="pa-farmer-challenge-top">
                      <span className="pa-user-step-pill">{item.stepNum}</span>
                      <span className="pa-user-platform-pill">{item.badge}</span>
                    </div>

                    <div
                      className="pa-user-symbol-stage"
                      style={symbolVars(item)}
                      aria-hidden="true"
                    >
                      <span className="pa-flow-symbol-ring" />
                      <ItemSymbol />
                    </div>

                    <h3 className="pa-farmer-prev-title">{item.title}</h3>
                    <p className="pa-farmer-prev-desc">{item.desc}</p>

                    <span className="pa-farmer-help-tick">
                      <span aria-hidden="true">✓</span>
                      <span>{item.tick}</span>
                    </span>
                  </button>
                  {idx < PHARMA_INPUT_TYPES.length - 1 && (
                    <span className="pa-flow-connector" aria-hidden="true">
                      →
                    </span>
                  )}
                </div>
              )
            })}
          </div>

          <div className="pa-ai-boundary-spotlight" aria-live="polite" style={{ marginTop: '1.35rem' }}>
            <div className="pa-ai-spotlight-badge">
              <span aria-hidden="true">{activeInput.emoji}</span>
              <span>{activeInput.title}</span>
            </div>
            <p className="pa-ai-spotlight-text">{activeInput.detailNote}</p>
          </div>
        </div>
      </section>

      {/* 5. Responsible Veterinary Care & Statutory Boundaries (Interactive Explorer) */}
      <section aria-labelledby="responsible-care-heading" className="pa-ai-boundary-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Statutory Integrity &amp; Safety</span>
            <h2
              id="responsible-care-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Responsible Veterinary Care &amp; Statutory Boundaries
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Tap any rule — see clearly how medicine discovery respects veterinary prescription laws.
            </p>
          </div>

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Filter compliance rules">
            <button
              type="button"
              role="tab"
              aria-selected={complianceFilter === 'all'}
              className={`pa-ai-filter-btn ${complianceFilter === 'all' ? 'is-active' : ''}`}
              onClick={() => setComplianceFilter('all')}
            >
              Compare All (4)
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={complianceFilter === 'discovery'}
              className={`pa-ai-filter-btn ${complianceFilter === 'discovery' ? 'is-active' : ''}`}
              onClick={() => setComplianceFilter('discovery')}
            >
              💊 Stock Discovery
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={complianceFilter === 'strict-rx'}
              className={`pa-ai-filter-btn ${complianceFilter === 'strict-rx' ? 'is-active' : ''}`}
              onClick={() => setComplianceFilter('strict-rx')}
            >
              🛡️ Prescription Laws
            </button>
          </div>

          <div className="pa-ai-boundary-board">
            <div className="pa-ai-boundary-list">
              {visibleCompliance.map((row) => {
                const isSelected = selectedCompliance.id === row.id
                return (
                  <button
                    key={row.id}
                    type="button"
                    aria-pressed={isSelected}
                    className={`pa-ai-boundary-row ${isSelected ? 'is-active' : ''}`}
                    onClick={() => setActiveComplianceId(row.id)}
                  >
                    <div className="pa-ai-boundary-topic">
                      <span className="pa-ai-boundary-icon" aria-hidden="true">
                        {row.icon}
                      </span>
                      <span className="pa-ai-boundary-name">{row.topic}</span>
                    </div>

                    <div className="pa-ai-boundary-chips">
                      <span
                        className={`pa-ai-role-pill ${row.isAllowed ? 'is-allow' : 'is-stop'}`}
                      >
                        <span aria-hidden="true">{row.isAllowed ? '✓' : '✕'}</span>
                        <span>Platform: {row.platformRule}</span>
                      </span>

                      <span className="pa-ai-role-pill is-vet">
                        <span aria-hidden="true">🩺</span>
                        <span>Rule: {row.legalRule}</span>
                      </span>
                    </div>
                  </button>
                )
              })}
            </div>

            <div className="pa-ai-boundary-spotlight" aria-live="polite">
              <div className="pa-ai-spotlight-badge">
                <span aria-hidden="true">{selectedCompliance.icon}</span>
                <span>{selectedCompliance.topic}</span>
              </div>
              <p className="pa-ai-spotlight-text">{selectedCompliance.quickRule}</p>
            </div>
          </div>

          <div className="pa-ai-emergency-strip">
            <div className="pa-ai-emergency-head">
              <span className="pa-ai-emergency-bang" aria-hidden="true">
                !
              </span>
              <div>
                <div className="pa-ai-emergency-title">Mandatory Pharmacy Compliance Notice</div>
                <div className="pa-ai-emergency-sub">
                  PashuArogya does not prescribe medicines, process payments, or replace licensed veterinarians — antibiotics require valid vet prescriptions.
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 6. Pharmacy Participation Workflow (5-Step Balanced Forest-Emerald Panel) */}
      <section aria-labelledby="pharmacy-participation-heading" className="pa-ai-benefits-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="pa-ai-benefits-frame">
            <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.5rem' }}>
              <span className="pa-ai-benefits-eyebrow">Verified Verification Flow</span>
              <h2 id="pharmacy-participation-heading" className="pa-ai-benefits-heading">
                Pharmacy Participation Workflow
              </h2>
              <p className="pa-ai-benefits-subtitle">
                Five clear stages ensuring only genuine, licensed veterinary stores join the network.
              </p>
            </div>

            <div className="pa-pharma-5step-grid">
              {PARTICIPATION_STAGES.map((stage) => {
                const isSelected = activeStageId === stage.id
                return (
                  <button
                    key={stage.id}
                    type="button"
                    aria-pressed={isSelected}
                    className={`pa-ai-benefit-card ${isSelected ? 'is-active' : ''}`}
                    style={{ cursor: 'pointer' }}
                    onMouseEnter={() => setActiveStageId(stage.id)}
                    onClick={() => setActiveStageId(stage.id)}
                  >
                    <div className="pa-ai-benefit-top">
                      <span className="pa-user-step-pill">{stage.num}</span>
                      <span className="pa-ai-benefit-stat">Verified</span>
                    </div>

                    <div
                      className="pa-ai-benefit-sym"
                      style={{
                        ['--sym-bg' as string]: '#ecfdf5',
                        ['--sym-border' as string]: '#a7f3d0',
                        ['--sym-ring' as string]: '#34d399',
                        fontSize: '2rem',
                      }}
                      aria-hidden="true"
                    >
                      <span className="pa-flow-symbol-ring" />
                      <span>{stage.emoji}</span>
                    </div>

                    <h3 className="pa-ai-benefit-title">{stage.status}</h3>
                    <p className="pa-ai-benefit-desc">{stage.desc}</p>
                  </button>
                )
              })}
            </div>
          </div>
        </div>
      </section>

      {/* 7. Getting Started as a Veterinary Pharmacy (CTA Card + 4-Step Guide) */}
      <section aria-labelledby="pharmacy-getting-started-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Partner Store Onboarding</span>
            <h2
              id="pharmacy-getting-started-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Getting Started as a Veterinary Pharmacy
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Four quick steps to verify your store licences and open your Pharmacy Web Console.
            </p>
          </div>

          {/* Partner Onboarding CTA Card */}
          <div
            style={{
              backgroundColor: '#EDF7F0',
              border: '1.5px solid #9EC9AE',
              borderRadius: '20px',
              padding: '1.35rem 1.65rem',
              margin: '0 auto 2.25rem',
              display: 'flex',
              flexWrap: 'wrap',
              alignItems: 'center',
              justifyContent: 'space-between',
              gap: '1.25rem',
            }}
          >
            <div style={{ flex: '1 1 320px' }}>
              <div
                style={{
                  fontSize: '0.76rem',
                  fontWeight: 800,
                  textTransform: 'uppercase',
                  letterSpacing: '0.06em',
                  color: '#1B4332',
                  marginBottom: '0.25rem',
                }}
              >
                Partner Onboarding Access
              </div>
              <p style={{ fontSize: '0.94rem', color: '#143826', margin: 0, lineHeight: 1.5 }}>
                Ready to connect your medical store? Visit the <strong>Home</strong> page and open{' '}
                <strong>Pharmacy Portal</strong> in the top-right corner to log in or register.
              </p>
            </div>
          </div>

          <div className="pa-farmer-4col-grid">
            {PHARMA_START_STEPS.map((step, idx) => {
              const active = idx === activeStartIndex
              const StepSymbol = step.Symbol
              return (
                <button
                  key={step.id}
                  type="button"
                  aria-pressed={active}
                  className={`pa-user-card ${active ? 'is-active' : ''}`}
                  onMouseEnter={() => setActiveStartIndex(idx)}
                  onClick={() => setActiveStartIndex(idx)}
                >
                  <div className="pa-user-card-top">
                    <span className="pa-user-step-pill">{step.stepNum}</span>
                    <span className="pa-user-platform-pill">{step.badge}</span>
                  </div>

                  <div
                    className="pa-user-symbol-stage"
                    style={symbolVars(step)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <StepSymbol />
                  </div>

                  <h3 className="pa-user-card-title">{step.title}</h3>
                  <p className="pa-user-card-desc">{step.shortText}</p>
                </button>
              )
            })}
          </div>

          <div className="pa-flow-spotlight" style={{ marginTop: '1.65rem' }} aria-live="polite">
            <div className="pa-flow-spotlight-left">
              <div
                className="pa-flow-spotlight-badge"
                style={symbolVars(activeStartStep)}
                aria-hidden="true"
              >
                {activeStartStep.stepNum.replace('Step ', '')}
              </div>
              <div>
                <span className="pa-flow-spotlight-pill">{activeStartStep.stepNum} Guide</span>
                <div className="pa-flow-spotlight-title">{activeStartStep.title}</div>
              </div>
            </div>

            <div className="pa-flow-spotlight-chips">
              <span className="pa-flow-io-chip">
                <span className="pa-flow-io-label">Process:</span>
                <span>{activeStartStep.actionHint}</span>
              </span>
              <span className="pa-flow-io-chip is-result">
                <span aria-hidden="true">✓</span>
                <span>{activeStartStep.resultText}</span>
              </span>
            </div>
          </div>
        </div>
      </section>

      {/* 8. Interactive Pharmacy FAQs (Matched Category-Colored Spotlight Theme) */}
      <section aria-labelledby="pharmacy-faq-heading" className="pa-ai-faq-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Clarity &amp; Compliance</span>
            <h2
              id="pharmacy-faq-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Frequently Asked Questions
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Pick a topic or tap any question to read a quick, clear answer.
            </p>
          </div>

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Pharmacy FAQ topics">
            {(
              [
                { id: 'all', label: 'All Questions (6)' },
                { id: 'portal', label: '💻 Store Web Portal' },
                { id: 'rx', label: '🛡️ Prescriptions & Stock' },
                { id: 'onboarding', label: '🪪 Register & Verify' },
              ] as const
            ).map((cat) => (
              <button
                key={cat.id}
                type="button"
                role="tab"
                aria-selected={faqCategory === cat.id}
                className={`pa-ai-filter-btn ${faqCategory === cat.id ? 'is-active' : ''}`}
                onClick={() => setFaqCategory(cat.id)}
              >
                {cat.label}
              </button>
            ))}
          </div>

          <div className="pa-ai-faq-split">
            <div className="pa-ai-faq-list">
              {visibleFaqs.map((faq) => {
                const isSelected = selectedFaq.id === faq.id
                return (
                  <button
                    key={faq.id}
                    type="button"
                    aria-expanded={isSelected}
                    className={`pa-ai-faq-btn ${isSelected ? 'is-active' : ''}`}
                    onClick={() => setActiveFaqId(faq.id)}
                  >
                    <div className="pa-ai-faq-btn-row">
                      <span
                        className="pa-ai-faq-emoji-box"
                        style={{
                          backgroundColor: faq.accentBg,
                          borderColor: faq.accentBorder,
                        }}
                        aria-hidden="true"
                      >
                        {faq.emoji}
                      </span>
                      <div className="pa-ai-faq-btn-content">
                        <span
                          className="pa-ai-faq-cat-pill"
                          style={{ color: faq.accentText }}
                        >
                          {faq.categoryLabel}
                        </span>
                        <div className="pa-ai-faq-q-text">{faq.question}</div>
                      </div>
                    </div>

                    {isSelected && (
                      <div className="pa-ai-faq-inline-answer">
                        <p>{faq.answer}</p>
                        <div
                          className="pa-ai-faq-keypoint"
                          style={{
                            backgroundColor: faq.accentBg,
                            borderColor: faq.accentBorder,
                          }}
                        >
                          <span aria-hidden="true">✓</span>
                          <span>{faq.keyPoint}</span>
                        </div>
                      </div>
                    )}
                  </button>
                )
              })}
            </div>

            <aside
              key={selectedFaq.id}
              className="pa-ai-faq-spotlight"
              aria-live="polite"
            >
              <div
                className="pa-ai-faq-spotlight-banner"
                style={{
                  backgroundColor: selectedFaq.accentBg,
                  borderColor: selectedFaq.accentBorder,
                }}
              >
                <div className="pa-ai-faq-spotlight-meta">
                  <span
                    className="pa-ai-faq-spotlight-emoji"
                    style={{ borderColor: selectedFaq.accentBorder }}
                    aria-hidden="true"
                  >
                    {selectedFaq.emoji}
                  </span>
                  <span
                    className="pa-ai-faq-cat-badge"
                    style={{ color: selectedFaq.accentText }}
                  >
                    {selectedFaq.categoryLabel}
                  </span>
                </div>

                <span className="pa-user-step-pill">
                  {selectedFaqIndex + 1} / {visibleFaqs.length}
                </span>
              </div>

              <div className="pa-ai-faq-spotlight-content">
                <h3 className="pa-ai-faq-spotlight-title">{selectedFaq.question}</h3>
                <p className="pa-ai-faq-spotlight-body">{selectedFaq.answer}</p>

                <div
                  className="pa-ai-faq-keypoint"
                  style={{
                    backgroundColor: selectedFaq.accentBg,
                    borderColor: selectedFaq.accentBorder,
                  }}
                >
                  <span className="pa-ai-faq-key-check" aria-hidden="true">
                    ✓
                  </span>
                  <span>{selectedFaq.keyPoint}</span>
                </div>

                <div className="pa-ai-faq-nav">
                  <button
                    type="button"
                    className="pa-ai-faq-nav-btn"
                    onClick={() => {
                      const prevIdx =
                        (selectedFaqIndex - 1 + visibleFaqs.length) % visibleFaqs.length
                      setActiveFaqId(visibleFaqs[prevIdx].id)
                    }}
                  >
                    Previous
                  </button>

                  <div className="pa-ai-faq-progress" aria-hidden="true">
                    {visibleFaqs.map((item) => (
                      <span
                        key={item.id}
                        className={`pa-ai-faq-step-bar ${
                          item.id === selectedFaq.id ? 'is-active' : ''
                        }`}
                      />
                    ))}
                  </div>

                  <button
                    type="button"
                    className="pa-ai-faq-nav-btn is-primary"
                    onClick={() => {
                      const nextIdx = (selectedFaqIndex + 1) % visibleFaqs.length
                      setActiveFaqId(visibleFaqs[nextIdx].id)
                    }}
                  >
                    Next Question
                  </button>
                </div>
              </div>
            </aside>
          </div>
        </div>
      </section>
    </article>
  )
}
