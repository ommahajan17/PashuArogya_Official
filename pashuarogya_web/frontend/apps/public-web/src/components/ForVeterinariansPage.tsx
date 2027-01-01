import { useState, type CSSProperties } from 'react'
import { AmbientPageHero } from './AmbientPageHero'
import {
  VetChallengeLateSymbol,
  VetChallengeHistorySymbol,
  VetChallengeTravelSymbol,
  VetChallengeFollowupSymbol,
  VetTriageBriefSymbol,
  VetPhotoViewSymbol,
  VetPassportSymbol,
  VetRxControlSymbol,
  VetRecoverySymbol,
  VetClusterVerifySymbol,
  VetScheduleSymbol,
  VetRecoveryCheckSymbol,
  VetVerifiedGuidanceSymbol,
  VetGuideRulesSymbol,
  VetUploadCredsSymbol,
  VetVerifyBadgeSymbol,
  VetPracticeAppSymbol,
  type VetSymbolComponent,
} from './icons/ForVeterinariansSymbols'

interface ForVeterinariansPageProps {
  onNavigateHome: (sectionId?: string) => void
  onNavigateHowItWorks: () => void
  onNavigateAiHealth: () => void
  onNavigateForFarmers: () => void
  onNavigateAbout: () => void
}

interface VetChallengeCard {
  id: string
  num: string
  tag: string
  title: string
  desc: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: VetSymbolComponent
}

interface VetSupportCard {
  id: string
  tag: string
  title: string
  desc: string
  tick: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: VetSymbolComponent
}

interface VetPreventiveStep {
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
  Symbol: VetSymbolComponent
}

interface BoundaryRow {
  id: string
  icon: string
  topic: string
  aiPrepares: boolean
  aiLabel: string
  doctorLabel: string
  quickRule: string
}

interface VetChannelCard {
  id: string
  num: string
  emoji: string
  tag: string
  title: string
  desc: string
  imageUrl: string
  alt: string
}

interface VetStartStep {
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
  Symbol: VetSymbolComponent
}

type BoundaryFilter = 'all' | 'ai-prepares' | 'doctor-only'
type FaqCategory = 'all' | 'app' | 'clinical' | 'records'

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

const VET_CHALLENGES: readonly VetChallengeCard[] = [
  {
    id: 'late-calls',
    num: '01',
    tag: 'Late Calls',
    title: 'Late Field Arrivals',
    desc: 'Farmers often contact vets after mild early symptoms turn urgent.',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    Symbol: VetChallengeLateSymbol,
  },
  {
    id: 'missing-records',
    num: '02',
    tag: 'No History',
    title: 'Missing Medical History',
    desc: 'Lost paper slips leave doctors without prior dose or vaccine logs.',
    symBg: '#eef2ff',
    symBorder: '#c7d2fe',
    symRing: '#818cf8',
    Symbol: VetChallengeHistorySymbol,
  },
  {
    id: 'long-travel',
    num: '03',
    tag: 'Blind Trips',
    title: 'Unplanned Rural Travel',
    desc: 'Covering scattered villages without visual previews wastes travel time.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: VetChallengeTravelSymbol,
  },
  {
    id: 'manual-followup',
    num: '04',
    tag: 'Follow-Up',
    title: 'Manual Recovery Checks',
    desc: 'Tracking healing progress across hundreds of farms stays fragmented.',
    symBg: '#fff7ed',
    symBorder: '#fed7aa',
    symRing: '#fb923c',
    Symbol: VetChallengeFollowupSymbol,
  },
]

const VET_SUPPORT_CARDS: readonly VetSupportCard[] = [
  {
    id: 'case-triage',
    tag: 'Case Triage',
    title: 'Pre-Triaged Case Briefs',
    desc: 'Review farmer notes, voice summaries, and urgency bands before consulting.',
    tick: 'Faster case prep',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: VetTriageBriefSymbol,
  },
  {
    id: 'visual-media',
    tag: 'Visual Media',
    title: 'Clear Symptom Photos',
    desc: 'Inspect clear lesion photos, posture signs, and short gait videos first.',
    tick: 'See signs before visit',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: VetPhotoViewSymbol,
  },
  {
    id: 'health-passport',
    tag: 'History',
    title: 'Digital Health Passports',
    desc: 'Read breed, age, past illnesses, deworming, and vaccines in seconds.',
    tick: 'Full herd record',
    symBg: '#f0fdfa',
    symBorder: '#99f6e4',
    symRing: '#2dd4bf',
    Symbol: VetPassportSymbol,
  },
  {
    id: 'rx-control',
    tag: 'Prescriptions',
    title: 'Vet-Signed Prescriptions',
    desc: 'Issue clinical diagnoses and prescriptions strictly under doctor control.',
    tick: 'Full doctor authority',
    symBg: '#f5f3ff',
    symBorder: '#ddd6fe',
    symRing: '#a78bfa',
    Symbol: VetRxControlSymbol,
  },
  {
    id: 'recovery-log',
    tag: 'Follow-Up',
    title: 'Healing & Recovery Log',
    desc: 'Follow post-treatment photo updates without extra long farm drives.',
    tick: 'Monitor healing remotely',
    symBg: '#ecfeff',
    symBorder: '#a5f3fc',
    symRing: '#22d3ee',
    Symbol: VetRecoverySymbol,
  },
  {
    id: 'cluster-verify',
    tag: 'Village Health',
    title: 'Cluster Verification',
    desc: 'Review local symptom spikes clinically before village warnings go out.',
    tick: 'Doctor-approved alerts',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    Symbol: VetClusterVerifySymbol,
  },
]

const VET_BOUNDARY_ROWS: readonly BoundaryRow[] = [
  {
    id: 'intake',
    icon: '🔍',
    topic: 'Case Triage & Brief',
    aiPrepares: true,
    aiLabel: 'Organizes photos & urgency band',
    doctorLabel: 'Confirms clinical diagnosis',
    quickRule: 'AI summarizes farmer inputs & risk band upfront — only a licensed vet makes the medical diagnosis.',
  },
  {
    id: 'rx',
    icon: '💊',
    topic: 'Prescriptions & Doses',
    aiPrepares: false,
    aiLabel: 'Never prescribes drugs or antibiotics',
    doctorLabel: 'Authorizes safe treatment plan',
    quickRule: 'Prescribing pharmaceuticals and antibiotics stays exclusively with registered veterinary doctors.',
  },
  {
    id: 'exam',
    icon: '🩺',
    topic: 'Physical Examination',
    aiPrepares: true,
    aiLabel: 'Shares farmer signs before visit',
    doctorLabel: 'Performs hands-on care & surgery',
    quickRule: 'Digital cues save preparation time — physical examination and treatment remain doctor-led.',
  },
  {
    id: 'records',
    icon: '🪪',
    topic: 'Treatment Records',
    aiPrepares: true,
    aiLabel: 'Surfaces prior vaccines & logs',
    doctorLabel: 'Signs official clinical notes',
    quickRule: 'Attending vets access full historical Health Passports and log verified diagnoses directly.',
  },
  {
    id: 'clusters',
    icon: '🔔',
    topic: 'Outbreak Verification',
    aiPrepares: false,
    aiLabel: 'Never auto-publishes disease alerts',
    doctorLabel: 'Reviews & approves village warnings',
    quickRule: 'Statistical patterns stay unverified internally until vets and administrators confirm them.',
  },
]

const VET_PREVENTIVE_FLOW: readonly VetPreventiveStep[] = [
  {
    id: 'schedules',
    stepNum: '01',
    badge: 'Calendar',
    emoji: '📅',
    title: 'Vaccine & Deworm Drives',
    desc: 'Automated schedules remind farmers before seasonal FMD, HS, and BQ rounds.',
    tick: 'Higher herd immunity',
    detailNote: 'Keeps farmers on schedule so fewer preventable outbreaks turn into emergencies.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: VetScheduleSymbol,
  },
  {
    id: 'recovery',
    stepNum: '02',
    badge: 'Milestones',
    emoji: '📸',
    title: 'Recovery Progress Checks',
    desc: 'Track healing photos and check-ins after consultations without extra travel.',
    tick: 'Easy healing review',
    detailNote: 'Follow-up reminders let owners upload clear healing photos straight into the case thread.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: VetRecoveryCheckSymbol,
  },
  {
    id: 'guidance',
    stepNum: '03',
    badge: 'Vet Approved',
    emoji: '🛡️',
    title: 'Doctor-Verified Guidance',
    desc: 'Ensure farmers follow safe isolation, hygiene, and care steps reviewed by vets.',
    tick: 'Zero unsafe advice',
    detailNote: 'All educational care advisories remain backed by qualified veterinary principles.',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    Symbol: VetVerifiedGuidanceSymbol,
  },
]

const VET_CHANNELS: readonly VetChannelCard[] = [
  {
    id: 'intake',
    num: 'Step A',
    emoji: '📤',
    tag: 'Intake Brief',
    title: 'Structured Case Intake',
    desc: 'Receive animal breed, age, photos, voice notes, and history neatly in one card.',
    imageUrl: '/images/showcase/vet-connect-send.jpg',
    alt: 'Farmer uploading cattle photo and animal health card on mobile phone',
  },
  {
    id: 'remote',
    num: 'Step B',
    emoji: '🩺',
    tag: 'Digital Orders',
    title: 'Remote Triage & Prescriptions',
    desc: 'Prioritize urgent cases, advise remotely, or issue clear digital prescriptions.',
    imageUrl: '/images/showcase/vet-connect-rx.jpg',
    alt: 'Veterinarian holding tablet showing verified green prescription and pill icon',
  },
  {
    id: 'visit',
    num: 'Step C',
    emoji: '🚜',
    tag: 'Field Visit',
    title: 'Planned On-Farm Visits',
    desc: 'Arrive at the shed already knowing the clinical history and supplies required.',
    imageUrl: '/images/showcase/vet-connect-consult.jpg',
    alt: 'Veterinarian inspecting black-and-white cow on farm courtyard beside farmer',
  },
]

const VET_START_STEPS: readonly VetStartStep[] = [
  {
    id: 'guidelines',
    stepNum: 'Step 01',
    badge: 'Clinical Rules',
    title: 'Review Care Standards',
    shortText: 'Review clinical safety guardrails and decision-support boundaries.',
    actionHint: 'AI gives preliminary support only — full diagnostic authority stays yours.',
    resultText: 'Clear ethical alignment across farm & store workflows.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: VetGuideRulesSymbol,
  },
  {
    id: 'credentials',
    stepNum: 'Step 02',
    badge: 'VCI / Council ID',
    title: 'Submit Vet Credentials',
    shortText: 'Upload your VCI or State Veterinary Council registration & degree.',
    actionHint: 'Quick onboarding inside the dedicated Veterinarian Flutter app.',
    resultText: 'Credentials queued cleanly for administrator review.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: VetUploadCredsSymbol,
  },
  {
    id: 'approval',
    stepNum: '03',
    badge: 'Verified Access',
    title: 'Admin License Verification',
    shortText: 'Platform administrators verify credentials before unlocking queues.',
    actionHint: 'Role-based security ensures only licensed doctors treat cases.',
    resultText: 'Trusted Verified Doctor status activated on your account.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: VetVerifyBadgeSymbol,
  },
  {
    id: 'practice',
    stepNum: '04',
    badge: 'Mobile App',
    title: 'Start Field Practice',
    shortText: 'Inspect pre-triaged cases, view passports, and guide rural farmers.',
    actionHint: 'Works seamlessly on phone during clinic hours and village field visits.',
    resultText: 'Less travel guesswork, better clinical outcomes across farms.',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    Symbol: VetPracticeAppSymbol,
  },
]

const VET_FAQS: readonly FaqItem[] = [
  {
    id: 'vet-faq-app',
    category: 'app',
    categoryLabel: 'Vet App & Verification',
    emoji: '📱',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'Doctors use the dedicated Veterinarian Flutter Mobile App built for field care.',
    question: 'Is the PashuArogya Veterinarian tool a mobile app or web portal?',
    answer:
      'Veterinarians use a dedicated Flutter mobile app designed for field visits, quick photo checks, and farm coordination. Pharmacy and Admin teams use web portals.',
  },
  {
    id: 'vet-faq-verify',
    category: 'app',
    categoryLabel: 'Vet App & Verification',
    emoji: '🪪',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'VCI or State Veterinary Council credentials must be verified before case access.',
    question: 'How are veterinarians verified before accessing clinical cases?',
    answer:
      'Every practitioner uploads their VCI or State Veterinary Council registration and degree certificates, which admins verify before unlocking patient queues.',
  },
  {
    id: 'vet-faq-rx',
    category: 'clinical',
    categoryLabel: 'AI & Clinical Limits',
    emoji: '💊',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'AI never diagnoses or prescribes — doctors hold 100% prescription authority.',
    question: 'Does PashuArogya AI ever diagnose illnesses or prescribe antibiotics?',
    answer:
      'No. AI gives only an early symptom summary and risk band. Only licensed veterinary doctors confirm diagnoses and prescribe medicines or antibiotics.',
  },
  {
    id: 'vet-faq-autonomy',
    category: 'clinical',
    categoryLabel: 'AI & Clinical Limits',
    emoji: '🩺',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'Vets review pre-triaged photos, voice notes, and history with full clinical autonomy.',
    question: 'Does the AI override or restrict veterinarian treatment decisions?',
    answer:
      'Never. The system organizes evidence to save intake time while preserving complete professional judgment over exams, prescriptions, and follow-ups.',
  },
  {
    id: 'vet-faq-passport',
    category: 'records',
    categoryLabel: 'Records & Alerts',
    emoji: '📋',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Full vaccine, deworming, and prior treatment history opens with each case.',
    question: 'Can veterinarians see an animal’s past medical and vaccine history?',
    answer:
      'Yes. Each animal’s digital Health Passport gives vets instant access to longitudinal vaccinations, deworming cycles, past treatments, and transfers.',
  },
  {
    id: 'vet-faq-alerts',
    category: 'records',
    categoryLabel: 'Records & Alerts',
    emoji: '🔔',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Licensed doctors review local symptom clusters before community alerts go out.',
    question: 'What role do veterinarians play in village disease alerts?',
    answer:
      'Cluster patterns detected by analytics remain private unverified signals until qualified veterinarians and admins review and verify them for safety notices.',
  },
]

function symbolVars(item: { symBg: string; symBorder: string; symRing: string }): CSSProperties {
  return {
    ['--sym-bg' as string]: item.symBg,
    ['--sym-border' as string]: item.symBorder,
    ['--sym-ring' as string]: item.symRing,
  }
}

export function ForVeterinariansPage(_props: ForVeterinariansPageProps) {
  const [heroFocus, setHeroFocus] = useState<'handoff' | 'autonomy' | 'passport'>('handoff')
  const [boundaryFilter, setBoundaryFilter] = useState<BoundaryFilter>('all')
  const [activeBoundaryId, setActiveBoundaryId] = useState<string>('intake')
  const [activePreventiveId, setActivePreventiveId] = useState<string>(VET_PREVENTIVE_FLOW[0].id)
  const [activeChannelId, setActiveChannelId] = useState<string>(VET_CHANNELS[0].id)
  const [activeStartIndex, setActiveStartIndex] = useState(0)
  const [faqCategory, setFaqCategory] = useState<FaqCategory>('all')
  const [activeFaqId, setActiveFaqId] = useState<string>(VET_FAQS[0].id)

  const visibleBoundaries = VET_BOUNDARY_ROWS.filter((row) => {
    if (boundaryFilter === 'ai-prepares') return row.aiPrepares
    if (boundaryFilter === 'doctor-only') return !row.aiPrepares
    return true
  })

  const selectedBoundary =
    visibleBoundaries.find((row) => row.id === activeBoundaryId) ?? visibleBoundaries[0]

  const activePreventive =
    VET_PREVENTIVE_FLOW.find((p) => p.id === activePreventiveId) ?? VET_PREVENTIVE_FLOW[0]

  const activeStartStep = VET_START_STEPS[activeStartIndex]

  const visibleFaqs = VET_FAQS.filter(
    (item) => faqCategory === 'all' || item.category === faqCategory,
  )
  const selectedFaq = visibleFaqs.find((f) => f.id === activeFaqId) ?? visibleFaqs[0]
  const selectedFaqIndex = visibleFaqs.findIndex((f) => f.id === selectedFaq.id)

  const heroInteractiveBar = (
    <div className="pa-farmer-hero-interactive">
      <div className="pa-hero-mini-flow" aria-label="Doctor workflow pillars">
        <button
          type="button"
          className={`pa-farmer-hero-chip ${heroFocus === 'handoff' ? 'is-active' : ''}`}
          onClick={() => setHeroFocus('handoff')}
        >
          <span aria-hidden="true">🩺</span> Pre-Triaged Cases
        </button>
        <button
          type="button"
          className={`pa-farmer-hero-chip ${heroFocus === 'autonomy' ? 'is-active' : ''}`}
          onClick={() => setHeroFocus('autonomy')}
        >
          <span aria-hidden="true">🛡️</span> Doctor Autonomy
        </button>
        <button
          type="button"
          className={`pa-farmer-hero-chip ${heroFocus === 'passport' ? 'is-active' : ''}`}
          onClick={() => setHeroFocus('passport')}
        >
          <span aria-hidden="true">🪪</span> Digital Passports
        </button>
      </div>

      <div className="pa-hero-spotlight-card">
        <span className="pa-hero-spotlight-dot" aria-hidden="true" />
        <span>
          {heroFocus === 'handoff' &&
            'Inspect farmer symptom photos, voice notes, and AI urgency clues before visiting the shed.'}
          {heroFocus === 'autonomy' &&
            'You retain 100% authority over clinical diagnosis, prescriptions, antibiotics, and treatments.'}
          {heroFocus === 'passport' &&
            'Open complete vaccination, deworming, and prior treatment logs on your mobile app.'}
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
      {/* 1. Interactive Veterinarian Hero */}
      <AmbientPageHero
        pageKey="for-veterinarians"
        customBadge="Clinical Decision Support & Rural Practice"
        customTitle={
          <>
            Supporting Veterinarians
            <br />
            Across Rural Animal Care
          </>
        }
        customSubtitle="Inspect triaged photos, voice notes, and digital health cards before stepping onto the farm."
        extraContent={heroInteractiveBar}
      />

      {/* 2. Challenges in Rural Veterinary Care (Symbol-Only 4-Col Clean Cards) */}
      <section aria-labelledby="vet-challenges-heading" className="pa-challenge-sym-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
            <span className="pa-challenge-eyebrow">Field Realities</span>
            <h2
              id="vet-challenges-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Challenges in Rural Veterinary Care
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Four everyday field bottlenecks that slow down rural veterinary care.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {VET_CHALLENGES.map((item) => {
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

      {/* 3. How PashuArogya Supports Veterinarians (Animated Colorful Doctor Symbols) */}
      <section aria-labelledby="how-it-supports-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.6rem' }}>
            <span className="pa-section-eyebrow">Built For Vet Workflow</span>
            <h2
              id="how-it-supports-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              How PashuArogya Supports Veterinarians
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Six practical mobile helpers that give doctors clear context from case intake to recovery.
            </p>
          </div>

          <div className="pa-ai-cap-grid">
            {VET_SUPPORT_CARDS.map((feature) => {
              const VetSymbol = feature.Symbol
              return (
                <article key={feature.id} className="pa-farmer-help-card">
                  <div
                    className="pa-ai-cap-sym"
                    style={symbolVars(feature)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <VetSymbol />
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

      {/* 4. AI-Assisted Health Assessment & Clinical Boundaries (Interactive Explorer) */}
      <section aria-labelledby="ai-boundary-heading" className="pa-ai-boundary-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Safety &amp; Clinical Autonomy</span>
            <h2
              id="ai-boundary-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              AI-Assisted Health Assessment &amp; Clinical Boundaries
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Tap any clinical area — compare what AI prepares upfront vs. what stays strictly with the doctor.
            </p>
          </div>

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Filter vet boundary rules">
            <button
              type="button"
              role="tab"
              aria-selected={boundaryFilter === 'all'}
              className={`pa-ai-filter-btn ${boundaryFilter === 'all' ? 'is-active' : ''}`}
              onClick={() => setBoundaryFilter('all')}
            >
              Compare All (5)
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={boundaryFilter === 'ai-prepares'}
              className={`pa-ai-filter-btn ${boundaryFilter === 'ai-prepares' ? 'is-active' : ''}`}
              onClick={() => setBoundaryFilter('ai-prepares')}
            >
              ✅ What AI Prepares
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={boundaryFilter === 'doctor-only'}
              className={`pa-ai-filter-btn ${boundaryFilter === 'doctor-only' ? 'is-active' : ''}`}
              onClick={() => setBoundaryFilter('doctor-only')}
            >
              🛡️ Strictly Doctor-Only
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
                        className={`pa-ai-role-pill ${row.aiPrepares ? 'is-allow' : 'is-stop'}`}
                      >
                        <span aria-hidden="true">{row.aiPrepares ? '✓' : '✕'}</span>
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
                <div className="pa-ai-emergency-title">Mandatory Clinical Integrity Rule</div>
                <div className="pa-ai-emergency-sub">
                  AI provides preliminary triage support only — it never prescribes drugs, approves antibiotics, or replaces a physical veterinary exam.
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 5. Preventive Care and Follow-Up Workflows (Interactive 3-Step Animated Symbol Flow) */}
      <section aria-labelledby="preventive-care-heading" className="pa-ai-phase-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Proactive Health Management</span>
            <h2
              id="preventive-care-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Preventive Care &amp; Follow-Up Workflows
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Keep herds immunized and monitor recovery smoothly across three coordinated steps.
            </p>
          </div>

          <div className="pa-farmer-prev-row">
            {VET_PREVENTIVE_FLOW.map((step, idx) => {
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
                  {idx < VET_PREVENTIVE_FLOW.length - 1 && (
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
              <span>Step {activePreventive.stepNum} Focus</span>
            </div>
            <p className="pa-ai-spotlight-text">{activePreventive.detailNote}</p>
          </div>
        </div>
      </section>

      {/* 6. Connecting Farmers and Veterinarians (Deep Forest-Emerald Panel with Bespoke Photos) */}
      <section aria-labelledby="vet-connection-heading" className="pa-ai-benefits-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="pa-ai-benefits-frame">
            <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.5rem' }}>
              <span className="pa-ai-benefits-eyebrow">Connected Care Channels</span>
              <h2 id="vet-connection-heading" className="pa-ai-benefits-heading">
                Connecting Farmers &amp; Veterinarians
              </h2>
              <p className="pa-ai-benefits-subtitle">
                From structured case handoff to remote orders and planned on-farm veterinary visits.
              </p>
            </div>

            <div className="pa-vet-channels-grid">
              {VET_CHANNELS.map((card) => {
                const isSelected = activeChannelId === card.id
                return (
                  <button
                    key={card.id}
                    type="button"
                    aria-pressed={isSelected}
                    className={`pa-farmer-vet-card ${isSelected ? 'is-active' : ''}`}
                    onMouseEnter={() => setActiveChannelId(card.id)}
                    onClick={() => setActiveChannelId(card.id)}
                  >
                    <div className="pa-farmer-vet-banner">
                      <img
                        src={card.imageUrl}
                        alt={card.alt}
                        className="pa-eco-img"
                        loading="lazy"
                      />
                      <span className="pa-farmer-vet-badge" aria-hidden="true">
                        {card.emoji}
                      </span>
                    </div>

                    <div className="pa-farmer-vet-body">
                      <div className="pa-farmer-challenge-top">
                        <span className="pa-user-step-pill">{card.num}</span>
                        <span className="pa-ai-benefit-stat">{card.tag}</span>
                      </div>
                      <h3 className="pa-farmer-vet-title">{card.title}</h3>
                      <p className="pa-farmer-vet-desc">{card.desc}</p>
                    </div>
                  </button>
                )
              })}
            </div>
          </div>
        </div>
      </section>

      {/* 7. Getting Started as a Veterinarian (Interactive 4-Step Guide) */}
      <section aria-labelledby="getting-started-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Verified Onboarding</span>
            <h2
              id="getting-started-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Getting Started as a Veterinarian
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Four clear steps from credential review to verified field consultations on the app.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {VET_START_STEPS.map((step, idx) => {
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

      {/* 8. Interactive Veterinarian FAQs (Matched to For Farmers & AI Health Spotlight Theme) */}
      <section aria-labelledby="vet-faq-heading" className="pa-ai-faq-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Clarity &amp; Governance</span>
            <h2
              id="vet-faq-heading"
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

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Veterinarian FAQ topics">
            {(
              [
                { id: 'all', label: 'All Questions (6)' },
                { id: 'app', label: '📱 Vet App & Verification' },
                { id: 'clinical', label: '🩺 AI & Clinical Limits' },
                { id: 'records', label: '📋 Records & Alerts' },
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
