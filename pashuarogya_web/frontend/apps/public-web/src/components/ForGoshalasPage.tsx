import { useState, type CSSProperties } from 'react'
import { AmbientPageHero } from './AmbientPageHero'
import {
  GoshalaCapacitySymbol,
  GoshalaLostHistorySymbol,
  GoshalaSpreadRiskSymbol,
  GoshalaVetSyncSymbol,
  GoshalaIntakeSymbol,
  GoshalaPassportSymbol,
  GoshalaShedSpaceSymbol,
  GoshalaEarlyTriageSymbol,
  GoshalaHerdScheduleSymbol,
  GoshalaDoctorVisitSymbol,
  GoshalaQuarantineSymbol,
  GoshalaHerdVaccineSymbol,
  GoshalaSeniorCareSymbol,
  GoshalaStartDocsSymbol,
  GoshalaStartTrustSymbol,
  GoshalaStartVerifySymbol,
  GoshalaStartAppSymbol,
  type GoshalaSymbolComponent,
} from './icons/ForGoshalasSymbols'

interface ForGoshalasPageProps {
  onNavigateHome: (sectionId?: string) => void
  onNavigateHowItWorks: () => void
  onNavigateAiHealth: () => void
  onNavigateForFarmers: () => void
  onNavigateForVeterinarians: () => void
  onNavigateAbout: () => void
}

interface GoshalaChallengeCard {
  id: string
  num: string
  tag: string
  title: string
  desc: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: GoshalaSymbolComponent
}

interface GoshalaHelpCard {
  id: string
  tag: string
  title: string
  desc: string
  tick: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: GoshalaSymbolComponent
}

interface GoshalaPreventiveStep {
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
  Symbol: GoshalaSymbolComponent
}

interface BoundaryRow {
  id: string
  icon: string
  topic: string
  aiAllowed: boolean
  aiLabel: string
  doctorLabel: string
  quickRule: string
}

interface GoshalaVetSupportStep {
  id: string
  num: string
  emoji: string
  tag: string
  title: string
  desc: string
  imageUrl: string
  alt: string
}

interface GoshalaStartStep {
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
  Symbol: GoshalaSymbolComponent
}

type BoundaryFilter = 'all' | 'ai-helps' | 'doctor-only'
type FaqCategory = 'all' | 'shelter' | 'clinical' | 'passports'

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

const GOSHALA_CHALLENGES: readonly GoshalaChallengeCard[] = [
  {
    id: 'intake-volume',
    num: '01',
    tag: 'Shed Limits',
    title: 'Sudden Cattle Arrivals',
    desc: 'Unexpected rescue intakes strain shelter shed capacity and feed budgets.',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    Symbol: GoshalaCapacitySymbol,
  },
  {
    id: 'lost-history',
    num: '02',
    tag: 'No History',
    title: 'Unknown Rescue Records',
    desc: 'Rescued cows arrive without vaccine slips or past treatment dates.',
    symBg: '#eef2ff',
    symBorder: '#c7d2fe',
    symRing: '#818cf8',
    Symbol: GoshalaLostHistorySymbol,
  },
  {
    id: 'herd-spread',
    num: '03',
    tag: 'Infection Risk',
    title: 'Shared Shed Contagion',
    desc: 'Close housing allows fevers or skin illness to spread if missed early.',
    symBg: '#fff7ed',
    symBorder: '#fed7aa',
    symRing: '#fb923c',
    Symbol: GoshalaSpreadRiskSymbol,
  },
  {
    id: 'manual-sync',
    num: '04',
    tag: 'Paper Work',
    title: 'Vet Visit Delays',
    desc: 'Paper ledgers make herd vaccines and follow-up visits easy to miss.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: GoshalaVetSyncSymbol,
  },
]

const GOSHALA_HELP_CARDS: readonly GoshalaHelpCard[] = [
  {
    id: 'intake-log',
    tag: 'Intake Log',
    title: 'Structured Animal Intake',
    desc: 'Register rescued cows with age, condition photos, and shed bay easily.',
    tick: 'Clean intake dossier',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: GoshalaIntakeSymbol,
  },
  {
    id: 'passport-transfer',
    tag: 'Continuity',
    title: 'Health Passport Transfer',
    desc: 'Preserve vaccine dates and medical history cleanly upon shelter transfer.',
    tick: 'Zero history lost',
    symBg: '#f0fdfa',
    symBorder: '#99f6e4',
    symRing: '#2dd4bf',
    Symbol: GoshalaPassportSymbol,
  },
  {
    id: 'shed-capacity',
    tag: 'Space Control',
    title: 'Live Shelter Capacity',
    desc: 'Share current shed beds and manage incoming rescue admissions safely.',
    tick: 'Balanced herd care',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: GoshalaShedSpaceSymbol,
  },
  {
    id: 'early-screen',
    tag: 'Early Screen',
    title: 'Early Symptom Checks',
    desc: 'Upload photos to flag urgency early and isolate unwell cows fast.',
    tick: 'Protects main shed',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: GoshalaEarlyTriageSymbol,
  },
  {
    id: 'herd-schedules',
    tag: 'Herd Care',
    title: 'Group Vaccine Calendars',
    desc: 'Keep FMD, HS, BQ vaccines and deworming schedules tracked for herds.',
    tick: 'Never miss drives',
    symBg: '#f5f3ff',
    symBorder: '#ddd6fe',
    symRing: '#a78bfa',
    Symbol: GoshalaHerdScheduleSymbol,
  },
  {
    id: 'vet-visits',
    tag: 'Vet Visits',
    title: 'Prepared Vet Coordination',
    desc: 'Send clear photos and vitals upfront so doctors bring the right medicines.',
    tick: 'Faster sanctuary visits',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    Symbol: GoshalaDoctorVisitSymbol,
  },
]

const GOSHALA_PREVENTIVE_FLOW: readonly GoshalaPreventiveStep[] = [
  {
    id: 'quarantine',
    stepNum: '01',
    badge: 'Biosecurity',
    emoji: '🛡️',
    title: 'New Intake Quarantine',
    desc: 'Track isolation days, temperature, and skin checks before main shed entry.',
    tick: 'Shields healthy herds',
    detailNote: 'Keeps incoming rescues safely observed before joining communal fodder yards.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: GoshalaQuarantineSymbol,
  },
  {
    id: 'herd-vaccines',
    stepNum: '02',
    badge: 'Immunization',
    emoji: '💉',
    title: 'Herd Vaccines & Deworming',
    desc: 'Stay on schedule for seasonal vaccines and deworming across every bay.',
    tick: 'Strong herd immunity',
    detailNote: 'Automated reminders help shelter managers schedule mass immunization camps on time.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: GoshalaHerdVaccineSymbol,
  },
  {
    id: 'senior-care',
    stepNum: '03',
    badge: 'Special Care',
    emoji: '💗',
    title: 'Senior & Recovery Care',
    desc: 'Monitor aging, weak, or injured cattle needing extra fodder and wound care.',
    tick: 'Dedicated daily care',
    detailNote: 'Individual care notes follow frail animals through recovery and supplement cycles.',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    Symbol: GoshalaSeniorCareSymbol,
  },
]

const GOSHALA_BOUNDARIES: readonly BoundaryRow[] = [
  {
    id: 'intake-screen',
    icon: '🔍',
    topic: 'Intake Screening',
    aiAllowed: true,
    aiLabel: 'Organizes photos & urgency band',
    doctorLabel: 'Confirms clinical health state',
    quickRule: 'AI helps caretakers flag visual symptoms quickly — a licensed vet confirms actual diagnosis.',
  },
  {
    id: 'isolation',
    icon: '🚧',
    topic: 'Isolation Guidance',
    aiAllowed: true,
    aiLabel: 'Prompts early bay separation',
    doctorLabel: 'Directs treatment & tests',
    quickRule: 'Early caution tips tell caretakers to isolate symptomatic animals while contacting a vet.',
  },
  {
    id: 'medicines',
    icon: '💊',
    topic: 'Drugs & Antibiotics',
    aiAllowed: false,
    aiLabel: 'Never prescribes medicines',
    doctorLabel: 'Writes shelter prescriptions',
    quickRule: 'Only registered veterinary doctors can authorize medications and antibiotics for goshala animals.',
  },
  {
    id: 'physical-exam',
    icon: '🩺',
    topic: 'Hands-On Exam',
    aiAllowed: false,
    aiLabel: 'Never replaces clinic visits',
    doctorLabel: 'Conducts shed examinations',
    quickRule: 'Urgent, contagious, or worsening cases always require immediate in-person vet supervision.',
  },
]

const GOSHALA_VET_SUPPORT: readonly GoshalaVetSupportStep[] = [
  {
    id: 'requests',
    num: 'Step A',
    emoji: '📤',
    tag: 'Case Request',
    title: 'Send Herd Case Briefs',
    desc: 'Staff send symptom notes, photos, and vitals so vets judge urgency early.',
    imageUrl: '/images/showcase/vet-connect-send.jpg',
    alt: 'Caretaker sending livestock photo and card update on smartphone',
  },
  {
    id: 'shed-visits',
    num: 'Step B',
    emoji: '🩺',
    tag: 'Shed Visit',
    title: 'Prepared Shelter Visits',
    desc: 'Doctors arrive knowing which cattle need exams, dressings, or senior care.',
    imageUrl: '/images/showcase/vet-connect-consult.jpg',
    alt: 'Veterinarian examining cow on shelter yard beside caretaker',
  },
  {
    id: 'prescriptions',
    num: 'Step C',
    emoji: '📝',
    tag: 'Vet Orders',
    title: 'Authorized Prescriptions',
    desc: 'Visiting doctors record digital treatment orders neatly onto passports.',
    imageUrl: '/images/showcase/vet-connect-rx.jpg',
    alt: 'Veterinarian holding digital prescription tablet beside medicine bottles',
  },
  {
    id: 'recovery',
    num: 'Step D',
    emoji: '🏡',
    tag: 'Protection',
    title: 'Herd Recovery & Safety',
    desc: 'Follow-up logs and early warnings protect healthy cattle across sheds.',
    imageUrl: '/images/showcase/goshala-sanctuary-1.jpg',
    alt: 'Peaceful sunlit Indian Goshala sanctuary yard protecting healthy cattle',
  },
]

const GOSHALA_START_STEPS: readonly GoshalaStartStep[] = [
  {
    id: 'standards',
    stepNum: 'Step 01',
    badge: 'Care Rules',
    title: 'Review Shelter Guide',
    shortText: 'Read shelter care workflows, biosecurity steps, and AI safety boundaries.',
    actionHint: 'Understand how digital health cards work across incoming rescues.',
    resultText: 'Shared care standards across caretakers and visiting vets.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: GoshalaStartDocsSymbol,
  },
  {
    id: 'trust-info',
    stepNum: 'Step 02',
    badge: 'Trust Profile',
    title: 'Submit Shelter Details',
    shortText: 'Add trust registration proof, sanctuary location, and total shed capacity.',
    actionHint: 'Quick digital submission inside the Goshala mobile onboarding.',
    resultText: 'Sanctuary profile submitted neatly for admin verification.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: GoshalaStartTrustSymbol,
  },
  {
    id: 'verify',
    stepNum: 'Step 03',
    badge: 'Admin Check',
    title: 'Admin Verification',
    shortText: 'Platform admins confirm trust credentials and shelter limits safely.',
    actionHint: 'Protects animal welfare across verified goshalas and farms.',
    resultText: 'Trusted Verified Sanctuary badge enabled on your account.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: GoshalaStartVerifySymbol,
  },
  {
    id: 'herd-app',
    stepNum: 'Step 04',
    badge: 'Mobile App',
    title: 'Start Herd Tracking',
    shortText: 'Log cattle intakes, transfer passports, and coordinate vet rounds daily.',
    actionHint: 'Designed for simple shed-side use on any Android phone.',
    resultText: 'Every cow cared for with clear records and timely vet help.',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    Symbol: GoshalaStartAppSymbol,
  },
]

const GOSHALA_FAQS: readonly FaqItem[] = [
  {
    id: 'gsh-faq-app',
    category: 'shelter',
    categoryLabel: 'Shelter App & Verify',
    emoji: '📱',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'Shelter teams use the dedicated Goshala Mobile App directly inside cattle sheds.',
    question: 'Is the PashuArogya Goshala tool a mobile app or a website?',
    answer:
      'Caretakers use the Flutter Goshala Mobile App right inside cattle sheds to log animal intake, capture photos, and manage herd schedules.',
  },
  {
    id: 'gsh-faq-verify',
    category: 'shelter',
    categoryLabel: 'Shelter App & Verify',
    emoji: '🛡️',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'Admins verify trust registration, location, and capacity before activation.',
    question: 'How are Goshalas verified on PashuArogya?',
    answer:
      'Platform administrators check the sanctuary trust or society certificate, address, and shed capacity before enabling Goshala operations.',
  },
  {
    id: 'gsh-faq-ai',
    category: 'clinical',
    categoryLabel: 'Herd AI & Vets',
    emoji: '🩺',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'AI gives early screening tips only — licensed vets diagnose and treat animals.',
    question: 'Can AI diagnose illnesses or prescribe medicines inside our shelter?',
    answer:
      'No. AI supports caretakers with early symptom checks and isolation cautions, while all clinical diagnoses and prescriptions come from veterinarians.',
  },
  {
    id: 'gsh-faq-visits',
    category: 'clinical',
    categoryLabel: 'Herd AI & Vets',
    emoji: '🚑',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'Vets review photos, vitals, and symptom timelines before arriving at the shelter.',
    question: 'How do Goshalas coordinate on-site veterinary visits?',
    answer:
      'Caretakers send structured herd requests with photos and symptom notes so visiting doctors know urgent priorities and supplies needed upfront.',
  },
  {
    id: 'gsh-faq-intake',
    category: 'passports',
    categoryLabel: 'Health Passports',
    emoji: '🪪',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Rescued animals get fresh digital intake records or seamless passport transfers.',
    question: 'How does digital intake work for newly rescued or transferred cattle?',
    answer:
      'Staff log species, breed, estimated age, and photos cleanly. If the animal already had a PashuArogya Health Passport, vaccines transfer seamlessly.',
  },
  {
    id: 'gsh-faq-capacity',
    category: 'passports',
    categoryLabel: 'Health Passports',
    emoji: '🏠',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Shelters keep live shed capacity updated to coordinate farmer admission requests.',
    question: 'Can shelters manage shed capacity and incoming transfer requests?',
    answer:
      'Yes. Goshala teams track available shed spaces, accept or hold incoming admission requests, and log communal herd care in one view.',
  },
]

function symbolVars(item: { symBg: string; symBorder: string; symRing: string }): CSSProperties {
  return {
    ['--sym-bg' as string]: item.symBg,
    ['--sym-border' as string]: item.symBorder,
    ['--sym-ring' as string]: item.symRing,
  }
}

export function ForGoshalasPage(_props: ForGoshalasPageProps) {
  const [heroFocus, setHeroFocus] = useState<'intake' | 'passport' | 'herd'>('intake')
  const [activePreventiveId, setActivePreventiveId] = useState<string>(GOSHALA_PREVENTIVE_FLOW[0].id)
  const [boundaryFilter, setBoundaryFilter] = useState<BoundaryFilter>('all')
  const [activeBoundaryId, setActiveBoundaryId] = useState<string>('intake-screen')
  const [activeVetCardId, setActiveVetCardId] = useState<string>(GOSHALA_VET_SUPPORT[0].id)
  const [activeStartIndex, setActiveStartIndex] = useState(0)
  const [faqCategory, setFaqCategory] = useState<FaqCategory>('all')
  const [activeFaqId, setActiveFaqId] = useState<string>(GOSHALA_FAQS[0].id)

  const activePreventive =
    GOSHALA_PREVENTIVE_FLOW.find((s) => s.id === activePreventiveId) ?? GOSHALA_PREVENTIVE_FLOW[0]

  const visibleBoundaries = GOSHALA_BOUNDARIES.filter((row) => {
    if (boundaryFilter === 'ai-helps') return row.aiAllowed
    if (boundaryFilter === 'doctor-only') return !row.aiAllowed
    return true
  })

  const selectedBoundary =
    visibleBoundaries.find((row) => row.id === activeBoundaryId) ?? visibleBoundaries[0]

  const activeStartStep = GOSHALA_START_STEPS[activeStartIndex]

  const visibleFaqs = GOSHALA_FAQS.filter(
    (item) => faqCategory === 'all' || item.category === faqCategory,
  )
  const selectedFaq = visibleFaqs.find((f) => f.id === activeFaqId) ?? visibleFaqs[0]
  const selectedFaqIndex = visibleFaqs.findIndex((f) => f.id === selectedFaq.id)

  const heroInteractiveBar = (
    <div className="pa-farmer-hero-interactive">
      <div className="pa-hero-mini-flow" aria-label="Goshala care workflow pillars">
        <button
          type="button"
          className={`pa-farmer-hero-chip ${heroFocus === 'intake' ? 'is-active' : ''}`}
          onClick={() => setHeroFocus('intake')}
        >
          <span aria-hidden="true">🏠</span> Shelter Intake
        </button>
        <button
          type="button"
          className={`pa-farmer-hero-chip ${heroFocus === 'passport' ? 'is-active' : ''}`}
          onClick={() => setHeroFocus('passport')}
        >
          <span aria-hidden="true">🪪</span> Transfer Passports
        </button>
        <button
          type="button"
          className={`pa-farmer-hero-chip ${heroFocus === 'herd' ? 'is-active' : ''}`}
          onClick={() => setHeroFocus('herd')}
        >
          <span aria-hidden="true">📅</span> Herd Vaccines
        </button>
      </div>

      <div className="pa-hero-spotlight-card">
        <span className="pa-hero-spotlight-dot" aria-hidden="true" />
        <span>
          {heroFocus === 'intake' &&
            'Register rescued cattle quickly with condition photos, shed bay capacity, and intake quarantine logs.'}
          {heroFocus === 'passport' &&
            'Carry lifelong vaccination dates and prior veterinary treatments across transfers without losing paper slips.'}
          {heroFocus === 'herd' &&
            'Schedule group vaccinations, deworming drives, and prepared vet visits across all sanctuary sheds.'}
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
      {/* 1. Interactive Sanctuary Hero */}
      <AmbientPageHero
        pageKey="for-goshalas"
        customBadge="Sanctuary & Shelter Care"
        customTitle={
          <>
            Better Animal Care for
            <br />
            Every Goshala
          </>
        }
        customSubtitle="Manage shelter capacity, preserve rescued animal health cards, spot early signs, and coordinate visiting doctors cleanly."
        extraContent={heroInteractiveBar}
      />

      {/* 2. Challenges Goshalas Face (Symbol-Only 4-Col Clean Cards) */}
      <section aria-labelledby="goshala-challenges-heading" className="pa-challenge-sym-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
            <span className="pa-challenge-eyebrow">Shelter Realities</span>
            <h2
              id="goshala-challenges-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Challenges Goshalas Face
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Four everyday shelter obstacles that strain sanctuary resources and herd safety.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {GOSHALA_CHALLENGES.map((item) => {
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

      {/* 3. How PashuArogya Helps Goshalas (Animated Colorful Sanctuary Symbols) */}
      <section aria-labelledby="how-goshala-helps-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.6rem' }}>
            <span className="pa-section-eyebrow">Made Simple For Shelters</span>
            <h2
              id="how-goshala-helps-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              How PashuArogya Helps Goshalas
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Practical digital helpers built for daily cattle intake, shed capacity, and herd health.
            </p>
          </div>

          <div className="pa-ai-cap-grid">
            {GOSHALA_HELP_CARDS.map((feature) => {
              const FeatureSymbol = feature.Symbol
              return (
                <article key={feature.id} className="pa-farmer-help-card">
                  <div
                    className="pa-ai-cap-sym"
                    style={symbolVars(feature)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <FeatureSymbol />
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

      {/* 4. Preventive Healthcare & Health Monitoring (Interactive 3-Step Flow) */}
      <section aria-labelledby="preventive-goshala-heading" className="pa-ai-phase-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Proactive Herd Biosecurity</span>
            <h2
              id="preventive-goshala-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Preventive Healthcare &amp; Health Monitoring
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Protect vulnerable shelter cattle before illness spreads across sheds.
            </p>
          </div>

          <div className="pa-farmer-prev-row">
            {GOSHALA_PREVENTIVE_FLOW.map((step, idx) => {
              const active = step.id === activePreventive.id
              const PrevSymbol = step.Symbol
              return (
                <div key={step.id} className="pa-farmer-prev-slot">
                  <button
                    type="button"
                    aria-pressed={active}
                    className={`pa-farmer-prev-card ${active ? 'is-active' : ''}`}
                    onMouseEnter={() => setActivePreventiveId(step.id)}
                    onClick={() => setActivePreventiveId(step.id)}
                  >
                    <div className="pa-farmer-challenge-top">
                      <span className="pa-user-step-pill">Step {step.stepNum}</span>
                      <span className="pa-user-platform-pill">{step.badge}</span>
                    </div>

                    <div
                      className="pa-user-symbol-stage"
                      style={symbolVars(step)}
                      aria-hidden="true"
                    >
                      <span className="pa-flow-symbol-ring" />
                      <PrevSymbol />
                    </div>

                    <h3 className="pa-farmer-prev-title">{step.title}</h3>
                    <p className="pa-farmer-prev-desc">{step.desc}</p>

                    <span className="pa-farmer-help-tick">
                      <span aria-hidden="true">✓</span>
                      <span>{step.tick}</span>
                    </span>
                  </button>
                  {idx < GOSHALA_PREVENTIVE_FLOW.length - 1 && (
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
              <span aria-hidden="true">{activePreventive.emoji}</span>
              <span>Step {activePreventive.stepNum} Highlight</span>
            </div>
            <p className="pa-ai-spotlight-text">{activePreventive.detailNote}</p>
          </div>
        </div>
      </section>

      {/* 5. AI-Assisted Health Support & Clinical Safety (Interactive Boundary Explorer) */}
      <section aria-labelledby="ai-goshala-heading" className="pa-ai-boundary-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Preliminary Triage Support</span>
            <h2
              id="ai-goshala-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              AI-Assisted Health Support &amp; Clinical Safety
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Tap any topic — see clearly what helps shelter staff vs. what stays strictly with doctors.
            </p>
          </div>

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Filter goshala safety rules">
            <button
              type="button"
              role="tab"
              aria-selected={boundaryFilter === 'all'}
              className={`pa-ai-filter-btn ${boundaryFilter === 'all' ? 'is-active' : ''}`}
              onClick={() => setBoundaryFilter('all')}
            >
              Compare All (4)
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={boundaryFilter === 'ai-helps'}
              className={`pa-ai-filter-btn ${boundaryFilter === 'ai-helps' ? 'is-active' : ''}`}
              onClick={() => setBoundaryFilter('ai-helps')}
            >
              ✅ What AI Helps With
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={boundaryFilter === 'doctor-only'}
              className={`pa-ai-filter-btn ${boundaryFilter === 'doctor-only' ? 'is-active' : ''}`}
              onClick={() => setBoundaryFilter('doctor-only')}
            >
              🛡️ Doctor-Only Care
            </button>
          </div>

          <div className="pa-ai-boundary-board">
            <div className="pa-ai-boundary-list">
              {visibleBoundaries.map((row) => {
                const isSelected = selectedBoundary.id === row.id
                return (
                  <button
                    key={row.id}
                    type="button"
                    aria-pressed={isSelected}
                    className={`pa-ai-boundary-row ${isSelected ? 'is-active' : ''}`}
                    onClick={() => setActiveBoundaryId(row.id)}
                  >
                    <div className="pa-ai-boundary-topic">
                      <span className="pa-ai-boundary-icon" aria-hidden="true">
                        {row.icon}
                      </span>
                      <span className="pa-ai-boundary-name">{row.topic}</span>
                    </div>

                    <div className="pa-ai-boundary-chips">
                      <span
                        className={`pa-ai-role-pill ${row.aiAllowed ? 'is-allow' : 'is-stop'}`}
                      >
                        <span aria-hidden="true">{row.aiAllowed ? '✓' : '✕'}</span>
                        <span>AI: {row.aiLabel}</span>
                      </span>

                      <span className="pa-ai-role-pill is-vet">
                        <span aria-hidden="true">🩺</span>
                        <span>Doctor: {row.doctorLabel}</span>
                      </span>
                    </div>
                  </button>
                )
              })}
            </div>

            <div className="pa-ai-boundary-spotlight" aria-live="polite">
              <div className="pa-ai-spotlight-badge">
                <span aria-hidden="true">{selectedBoundary.icon}</span>
                <span>{selectedBoundary.topic}</span>
              </div>
              <p className="pa-ai-spotlight-text">{selectedBoundary.quickRule}</p>
            </div>
          </div>

          <div className="pa-ai-emergency-strip">
            <div className="pa-ai-emergency-head">
              <span className="pa-ai-emergency-bang" aria-hidden="true">
                !
              </span>
              <div>
                <div className="pa-ai-emergency-title">Veterinary Safety Rule for Shelters</div>
                <div className="pa-ai-emergency-sub">
                  AI triage is preliminary support only — isolate acute or contagious animals and consult a qualified veterinarian immediately.
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 6. Veterinary Support for Goshala Herds (Forest-Emerald Panel + Aligned 4-Col Photo Cards) */}
      <section aria-labelledby="vet-support-goshala-heading" className="pa-ai-benefits-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="pa-ai-benefits-frame">
            <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.5rem' }}>
              <span className="pa-ai-benefits-eyebrow">Professional Collaboration</span>
              <h2 id="vet-support-goshala-heading" className="pa-ai-benefits-heading">
                Veterinary Support for Goshala Herds
              </h2>
              <p className="pa-ai-benefits-subtitle">
                Connecting animal sanctuaries smoothly with verified veterinary doctors and herd biosecurity.
              </p>
            </div>

            <div className="pa-ai-benefits-grid">
              {GOSHALA_VET_SUPPORT.map((item) => {
                const active = activeVetCardId === item.id
                return (
                  <button
                    key={item.id}
                    type="button"
                    aria-pressed={active}
                    className={`pa-farmer-vet-card ${active ? 'is-active' : ''}`}
                    onMouseEnter={() => setActiveVetCardId(item.id)}
                    onClick={() => setActiveVetCardId(item.id)}
                  >
                    <div className="pa-farmer-vet-banner">
                      <img
                        src={item.imageUrl}
                        alt={item.alt}
                        className="pa-eco-img"
                        loading="lazy"
                      />
                      <span className="pa-farmer-vet-badge" aria-hidden="true">
                        {item.emoji}
                      </span>
                    </div>

                    <div className="pa-farmer-vet-body">
                      <div className="pa-farmer-challenge-top">
                        <span className="pa-user-step-pill">{item.num}</span>
                        <span className="pa-ai-benefit-stat">{item.tag}</span>
                      </div>
                      <h3 className="pa-farmer-vet-title">{item.title}</h3>
                      <p className="pa-farmer-vet-desc">{item.desc}</p>
                    </div>
                  </button>
                )
              })}
            </div>
          </div>
        </div>
      </section>

      {/* 7. Getting Started as a Goshala (Interactive 4-Step Presentation Flow) */}
      <section aria-labelledby="goshala-getting-started-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Sanctuary Onboarding</span>
            <h2
              id="goshala-getting-started-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Getting Started as a Goshala
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Four simple steps from sanctuary registration verification to daily mobile herd tracking.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {GOSHALA_START_STEPS.map((step, idx) => {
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

      {/* 8. Interactive Goshala FAQs (Matched Category-Colored Spotlight Theme) */}
      <section aria-labelledby="goshala-faq-heading" className="pa-ai-faq-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Clarity &amp; Operations</span>
            <h2
              id="goshala-faq-heading"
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

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Goshala FAQ topics">
            {(
              [
                { id: 'all', label: 'All Questions (6)' },
                { id: 'shelter', label: '🏠 Shelter App & Verify' },
                { id: 'clinical', label: '🩺 Herd AI & Vets' },
                { id: 'passports', label: '🪪 Health Passports' },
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
