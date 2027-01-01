import { useState, type CSSProperties } from 'react'
import { AmbientPageHero } from './AmbientPageHero'
import {
  ChallengeDistanceSymbol,
  ChallengeLateSignSymbol,
  ChallengeLostCardSymbol,
  ChallengeNoStockSymbol,
  HelpPassportSymbol,
  HelpPhotoVoiceSymbol,
  HelpRiskGuideSymbol,
  HelpVetConnectSymbol,
  HelpStoreStockSymbol,
  HelpVaccineAlertSymbol,
  PrevVaccineCalSymbol,
  PrevNutritionDewormSymbol,
  PrevVillageAlertSymbol,
  StartDownloadSymbol,
  StartAnimalCardSymbol,
  StartCaptureSymbol,
  StartProtectSymbol,
  type FarmerSymbolComponent,
} from './icons/ForFarmersSymbols'

interface ForFarmersPageProps {
  onNavigateHome: (sectionId?: string) => void
  onNavigateHowItWorks: () => void
  onNavigateAiHealth: () => void
  onNavigateAbout: () => void
}

interface ChallengeCard {
  id: string
  num: string
  tag: string
  title: string
  desc: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: FarmerSymbolComponent
}

interface HelpCard {
  id: string
  tag: string
  title: string
  desc: string
  tick: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: FarmerSymbolComponent
}

interface PreventiveStep {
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
  Symbol: FarmerSymbolComponent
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

interface VetConnectStep {
  id: string
  num: string
  emoji: string
  tag: string
  title: string
  desc: string
  imageUrl: string
  alt: string
}

interface StartStepItem {
  id: string
  stepNum: string
  title: string
  shortText: string
  actionHint: string
  resultText: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: FarmerSymbolComponent
}

type BoundaryFilter = 'all' | 'ai-helps' | 'doctor-only'
type FaqCategory = 'all' | 'app' | 'vets' | 'stores'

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

const FARMER_CHALLENGES: readonly ChallengeCard[] = [
  {
    id: 'clinic-distance',
    num: '01',
    tag: 'Far Clinic',
    title: 'Vet Clinics Too Far',
    desc: 'Villages sit far from clinics, delaying fast help when animals fall sick.',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    Symbol: ChallengeDistanceSymbol,
  },
  {
    id: 'late-signs',
    num: '02',
    tag: 'Missed Signs',
    title: 'Late Symptom Notice',
    desc: 'Mild dullness, low feed, or early fever get missed until illness worsens.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: ChallengeLateSignSymbol,
  },
  {
    id: 'lost-slips',
    num: '03',
    tag: 'Lost History',
    title: 'Paper Cards Get Lost',
    desc: 'Handwritten vaccine slips tear or vanish before the next vet visit.',
    symBg: '#eef2ff',
    symBorder: '#c7d2fe',
    symRing: '#818cf8',
    Symbol: ChallengeLostCardSymbol,
  },
  {
    id: 'store-stock',
    num: '04',
    tag: 'Unknown Stock',
    title: 'Uncertain Store Stock',
    desc: 'Long market trips go wasted when local medical stores lack medicines.',
    symBg: '#fff7ed',
    symBorder: '#fed7aa',
    symRing: '#fb923c',
    Symbol: ChallengeNoStockSymbol,
  },
]

const FARMER_HELP_CARDS: readonly HelpCard[] = [
  {
    id: 'passport',
    tag: 'Health Card',
    title: 'Digital Animal Passport',
    desc: 'Save photos, breed, tag ID, and vaccine history safely on your phone.',
    tick: 'History never gets lost',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: HelpPassportSymbol,
  },
  {
    id: 'capture',
    tag: 'Photo & Voice',
    title: 'Speak or Click Photo',
    desc: 'Take an animal photo or speak in your own voice — zero typing needed.',
    tick: 'Voice support ready',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: HelpPhotoVoiceSymbol,
  },
  {
    id: 'triage',
    tag: 'Early Check',
    title: 'Instant AI Risk Guide',
    desc: 'See Low, Medium, or Urgent level clearly plus safe comfort tips.',
    tick: 'Fast 1st-aid guide',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: HelpRiskGuideSymbol,
  },
  {
    id: 'vet-link',
    tag: 'Doctor Care',
    title: 'Connect Real Vet Doctors',
    desc: 'Send photos and health history straight to verified local veterinarians.',
    tick: 'Call or shed visit',
    symBg: '#f0fdfa',
    symBorder: '#99f6e4',
    symRing: '#2dd4bf',
    Symbol: HelpVetConnectSymbol,
  },
  {
    id: 'store-find',
    tag: 'Medicine Check',
    title: 'Check Live Store Stock',
    desc: 'See which nearby medical stores have needed medicines before going.',
    tick: 'Save travel & time',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    Symbol: HelpStoreStockSymbol,
  },
  {
    id: 'reminders',
    tag: 'Stay Safe',
    title: 'Auto Vaccine Alerts',
    desc: 'Timely phone reminders for seasonal FMD shots and deworming doses.',
    tick: 'Keep milk yield steady',
    symBg: '#f5f3ff',
    symBorder: '#ddd6fe',
    symRing: '#a78bfa',
    Symbol: HelpVaccineAlertSymbol,
  },
]

const PREVENTIVE_WORKFLOW: readonly PreventiveStep[] = [
  {
    id: 'vaccine-cal',
    stepNum: '01',
    badge: 'Vaccination',
    emoji: '💉',
    title: 'Vaccine Alerts On Time',
    desc: 'Timely reminders before FMD, HS, and seasonal shots are due.',
    tick: 'Seasonal shot reminders',
    detailNote: 'Keeps cows, buffaloes, goats, and sheep protected before seasonal sickness starts.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: PrevVaccineCalSymbol,
  },
  {
    id: 'deworm-feed',
    stepNum: '02',
    badge: 'Wellness',
    emoji: '🌿',
    title: 'Deworming & Nutrition',
    desc: 'Easy schedules for deworming doses, minerals, and clean water.',
    tick: 'Strong milk & health',
    detailNote: 'Regular mineral & deworming routines help maintain strong immunity and milk output.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: PrevNutritionDewormSymbol,
  },
  {
    id: 'village-watch',
    stepNum: '03',
    badge: 'Village Safety',
    emoji: '🔔',
    title: 'Vet-Checked Village Alerts',
    desc: 'Clear community warnings if sickness rises in nearby areas.',
    tick: 'Doctor-checked safety',
    detailNote: 'Vets review local reports first so farmers get honest, verified safety advice.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: PrevVillageAlertSymbol,
  },
]

const FARMER_BOUNDARY_ROWS: readonly BoundaryRow[] = [
  {
    id: 'risk',
    icon: '🔍',
    topic: 'Early Risk Guide',
    aiAllowed: true,
    aiLabel: 'Checks signs & urgency level',
    doctorLabel: 'Confirms real illness',
    quickRule: 'AI checks early clues in seconds — your veterinarian confirms what the illness actually is.',
  },
  {
    id: 'medicine',
    icon: '💊',
    topic: 'Medicines & Doses',
    aiAllowed: false,
    aiLabel: 'Never gives medicine names',
    doctorLabel: 'Writes safe prescriptions',
    quickRule: 'AI never suggests drug doses or antibiotics. Always take treatment orders from a real doctor.',
  },
  {
    id: 'firstaid',
    icon: '🛡️',
    topic: 'First-Aid & Rest',
    aiAllowed: true,
    aiLabel: 'Shows comfort & separation tips',
    doctorLabel: 'Examines animal in person',
    quickRule: 'Follow simple AI comfort or separation steps while waiting to speak with a veterinarian.',
  },
  {
    id: 'card',
    icon: '🪪',
    topic: 'Health Card Log',
    aiAllowed: true,
    aiLabel: 'Reads vaccine & illness history',
    doctorLabel: 'Records official treatment',
    quickRule: 'Your animal card stays updated so every doctor you consult sees accurate vaccine dates.',
  },
]

const EMERGENCY_SIGNS = [
  { icon: '🌡️', label: 'High Fever' },
  { icon: '🫁', label: 'Hard Breathing' },
  { icon: '🫃', label: 'Acute Bloat' },
  { icon: '🐄', label: 'Cannot Stand' },
] as const

const VET_CONNECT_FLOW: readonly VetConnectStep[] = [
  {
    id: 'handoff',
    num: '01',
    emoji: '📤',
    tag: 'Doctor Brief',
    title: 'Send Photos & Card',
    desc: 'Your photos, voice note, and vaccine history go straight to the doctor.',
    imageUrl: '/images/showcase/vet-connect-send.jpg',
    alt: 'Farmer photographing cow on phone with green upload and animal card icons',
  },
  {
    id: 'consult',
    num: '02',
    emoji: '📞',
    tag: 'Consultation',
    title: 'Call or Shed Visit',
    desc: 'Talk with a verified vet by phone or book a visit to your farm.',
    imageUrl: '/images/showcase/vet-connect-consult.jpg',
    alt: 'Veterinarian examining cow on farm beside farmer holding consultation tablet',
  },
  {
    id: 'prescribe',
    num: '03',
    emoji: '📝',
    tag: 'Vet Orders',
    title: 'Doctor Prescriptions',
    desc: 'Vets issue clear medicine orders saved directly on your animal card.',
    imageUrl: '/images/showcase/vet-connect-rx.jpg',
    alt: 'Veterinarian holding tablet showing verified green prescription and pill icon beside medicine bottles',
  },
  {
    id: 'recover',
    num: '04',
    emoji: '💚',
    tag: 'Recovery',
    title: 'Healing Follow-Up',
    desc: 'Share recovery photos until your animal feels healthy again.',
    imageUrl: '/images/showcase/vet-connect-recovery.jpg',
    alt: 'Smiling farmer patting healthy mother cow and calf beside vet with green heart checkmark tablet',
  },
]

const START_STEPS: readonly StartStepItem[] = [
  {
    id: 'download',
    stepNum: 'Step 01',
    title: 'Download & Register',
    shortText: 'Open the Farmer App and sign in with your mobile number.',
    actionHint: 'Simple OTP sign-in — works on any basic Android smartphone.',
    resultText: 'Your personal farm account is ready in under 1 minute.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: StartDownloadSymbol,
  },
  {
    id: 'profile',
    stepNum: 'Step 02',
    title: 'Add Animal Profiles',
    shortText: 'Add species, breed, age, and ear tag to start each health card.',
    actionHint: 'Add cows, buffaloes, goats, sheep, or farm pets easily.',
    resultText: 'Each animal gets a permanent digital Health Passport.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: StartAnimalCardSymbol,
  },
  {
    id: 'capture',
    stepNum: 'Step 03',
    title: 'Capture Observations',
    shortText: 'Snap symptom photos or speak in your voice if an animal looks unwell.',
    actionHint: 'Zero typing needed — tap symptoms or record voice notes.',
    resultText: 'Get an early risk guide and comfort care steps instantly.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: StartCaptureSymbol,
  },
  {
    id: 'protect',
    stepNum: 'Step 04',
    title: 'Connect & Protect',
    shortText: 'Reach local vets, check store stock, and follow vaccine alerts.',
    actionHint: 'Call verified vets and check nearby pharmacy medicine availability.',
    resultText: 'Faster treatment, zero wasted store trips, healthier herd.',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    Symbol: StartProtectSymbol,
  },
]

const FARMER_FAQS: readonly FaqItem[] = [
  {
    id: 'faq-app',
    category: 'app',
    categoryLabel: 'App & Voice',
    emoji: '📱',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'Use the Flutter Farmer App on your phone for photos, voice notes, and health cards.',
    question: 'Is PashuArogya a mobile app for farmers?',
    answer:
      'Yes. Farmers use the PashuArogya mobile app on smartphones to click animal photos, speak symptoms, keep health cards, and reach vets and nearby stores.',
  },
  {
    id: 'faq-voice',
    category: 'app',
    categoryLabel: 'App & Voice',
    emoji: '🎤',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'You can speak in your own language or tap picture options instead of typing.',
    question: 'Can I use the app easily if I cannot type?',
    answer:
      'Yes. You do not need to type long sentences — simply speak your animal symptoms by voice, click clear photos, and tap simple icons.',
  },
  {
    id: 'faq-ai-rx',
    category: 'vets',
    categoryLabel: 'AI & Vets',
    emoji: '🩺',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'Only a qualified veterinary doctor writes prescriptions and chooses medicines.',
    question: 'Can AI prescribe medicines or antibiotics for my cattle?',
    answer:
      'No. AI gives only an early check and comfort tips. Always follow prescriptions from a registered veterinary doctor.',
  },
  {
    id: 'faq-urgent',
    category: 'vets',
    categoryLabel: 'AI & Vets',
    emoji: '🚨',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'For high fever, bloat, or breathing trouble, contact a vet immediately.',
    question: 'What should I do if my animal looks seriously sick?',
    answer:
      'Do not wait for an AI scan if an animal has high fever, trouble breathing, severe bloat, or cannot stand. Call a local veterinary doctor right away.',
  },
  {
    id: 'faq-passport',
    category: 'stores',
    categoryLabel: 'Stores & Card',
    emoji: '🪪',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Your animal’s vaccine dates and records travel with it upon transfer.',
    question: 'Does the Health Passport stay with my animal if I sell or move it?',
    answer:
      'Yes. When an animal transfers to another owner or a goshala sanctuary, its vaccine history and past treatment record move cleanly with it.',
  },
  {
    id: 'faq-pharmacy',
    category: 'stores',
    categoryLabel: 'Stores & Card',
    emoji: '💊',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Check live In-Stock / Low-Stock store status before traveling to town.',
    question: 'How does nearby medical store checking save me time?',
    answer:
      'Before walking or traveling to town, you can check whether verified local veterinary medical stores actually have your needed medicine in stock.',
  },
]

function symbolVars(item: { symBg: string; symBorder: string; symRing: string }): CSSProperties {
  return {
    ['--sym-bg' as string]: item.symBg,
    ['--sym-border' as string]: item.symBorder,
    ['--sym-ring' as string]: item.symRing,
  }
}

export function ForFarmersPage(_props: ForFarmersPageProps) {
  const [selectedSpeciesTag, setSelectedSpeciesTag] = useState<'livestock' | 'flocks' | 'pets'>('livestock')
  const [activePreventiveId, setActivePreventiveId] = useState<string>(PREVENTIVE_WORKFLOW[0].id)
  const [boundaryFilter, setBoundaryFilter] = useState<BoundaryFilter>('all')
  const [activeBoundaryId, setActiveBoundaryId] = useState<string>('risk')
  const [activeVetStepId, setActiveVetStepId] = useState<string>(VET_CONNECT_FLOW[0].id)
  const [activeStartIndex, setActiveStartIndex] = useState(0)
  const [faqCategory, setFaqCategory] = useState<FaqCategory>('all')
  const [activeFaqId, setActiveFaqId] = useState<string>(FARMER_FAQS[0].id)

  const visibleBoundaries = FARMER_BOUNDARY_ROWS.filter((row) => {
    if (boundaryFilter === 'ai-helps') return row.aiAllowed
    if (boundaryFilter === 'doctor-only') return !row.aiAllowed
    return true
  })

  const selectedBoundary =
    visibleBoundaries.find((row) => row.id === activeBoundaryId) ?? visibleBoundaries[0]

  const activePreventive =
    PREVENTIVE_WORKFLOW.find((p) => p.id === activePreventiveId) ?? PREVENTIVE_WORKFLOW[0]

  const activeStartStep = START_STEPS[activeStartIndex]

  const visibleFaqs = FARMER_FAQS.filter(
    (item) => faqCategory === 'all' || item.category === faqCategory,
  )
  const selectedFaq = visibleFaqs.find((f) => f.id === activeFaqId) ?? visibleFaqs[0]
  const selectedFaqIndex = visibleFaqs.findIndex((f) => f.id === selectedFaq.id)

  const heroInteractiveBar = (
    <div className="pa-farmer-hero-interactive">
      <div className="pa-hero-mini-flow" aria-label="Animals and care flow">
        <button
          type="button"
          className={`pa-farmer-hero-chip ${selectedSpeciesTag === 'livestock' ? 'is-active' : ''}`}
          onClick={() => setSelectedSpeciesTag('livestock')}
        >
          <span aria-hidden="true">🐃</span> Cows &amp; Buffaloes
        </button>
        <button
          type="button"
          className={`pa-farmer-hero-chip ${selectedSpeciesTag === 'flocks' ? 'is-active' : ''}`}
          onClick={() => setSelectedSpeciesTag('flocks')}
        >
          <span aria-hidden="true">🐐</span> Goats &amp; Sheep
        </button>
        <button
          type="button"
          className={`pa-farmer-hero-chip ${selectedSpeciesTag === 'pets' ? 'is-active' : ''}`}
          onClick={() => setSelectedSpeciesTag('pets')}
        >
          <span aria-hidden="true">🐾</span> Farm &amp; Home Pets
        </button>
      </div>

      <div className="pa-farmer-hero-note">
        {selectedSpeciesTag === 'livestock' &&
          'Keep lifelong dairy & buffalo vaccine records, scan illness photos, and call nearby vets fast.'}
        {selectedSpeciesTag === 'flocks' &&
          'Track seasonal deworming, hoof/skin checks, and herd reminders for all your goats and sheep.'}
        {selectedSpeciesTag === 'pets' &&
          'Save health cards and find verified clinics and pharmacies for dogs and farm companion animals too.'}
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
      {/* 1. Interactive Farmer Hero (with Buffalo + Goats + Sheep Showcase) */}
      <AmbientPageHero
        pageKey="for-farmers"
        customBadge="Rural Livestock Care"
        customTitle={
          <>
            Better Care for Your Animals,
            <br />
            Greater Confidence for You
          </>
        }
        customSubtitle="Take a photo or speak symptoms — get early risk tips, save health cards, and find vets and stocked stores near your village."
        extraContent={heroInteractiveBar}
      />

      {/* 2. Challenges Rural Farmers Face (Symbol-Only Clean Cards Matching Site Theme) */}
      <section aria-labelledby="challenges-heading" className="pa-challenge-sym-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
            <span className="pa-challenge-eyebrow">Common Farm Problems</span>
            <h2
              id="challenges-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Challenges Rural Farmers Face
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Four real challenges on the ground that delay timely animal care.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {FARMER_CHALLENGES.map((item) => {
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

      {/* 3. How PashuArogya Helps Farmers (Animated Colorful Symbol Cards) */}
      <section aria-labelledby="helps-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.6rem' }}>
            <span className="pa-section-eyebrow">Made Simple For Farmers</span>
            <h2
              id="helps-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              How PashuArogya Helps Farmers
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Easy phone helpers designed for everyday farm use — even without typing.
            </p>
          </div>

          <div className="pa-ai-cap-grid">
            {FARMER_HELP_CARDS.map((feature) => {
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

      {/* 4. Preventive Animal Care Workflow (Interactive Photo + Symbol Flow) */}
      <section aria-labelledby="preventive-care-heading" className="pa-ai-phase-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Proactive Herd Wellness</span>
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
              Preventive Animal Care Workflow
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Keep your animals healthy and protect milk yield with three timely steps.
            </p>
          </div>

          <div className="pa-farmer-prev-row">
            {PREVENTIVE_WORKFLOW.map((step, idx) => {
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
                  {idx < PREVENTIVE_WORKFLOW.length - 1 && (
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

      {/* 5. Understanding the Tool (Interactive Safety Rules & Emergency Call Strip) */}
      <section aria-labelledby="ai-support-heading" className="pa-ai-boundary-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Understanding the Tool</span>
            <h2
              id="ai-support-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Preliminary AI Health Support &amp; Limitations
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Tap any topic below — see simply what AI helps with and what only a real doctor does.
            </p>
          </div>

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Filter farmer tool rules">
            <button
              type="button"
              role="tab"
              aria-selected={boundaryFilter === 'all'}
              className={`pa-ai-filter-btn ${boundaryFilter === 'all' ? 'is-active' : ''}`}
              onClick={() => setBoundaryFilter('all')}
            >
              All Rules (4)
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
              ⛔ Doctor-Only Rules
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
                <div className="pa-ai-emergency-title">Call a Vet Doctor Immediately If You See:</div>
                <div className="pa-ai-emergency-sub">
                  Do not wait for AI scans in serious emergencies.
                </div>
              </div>
            </div>

            <div className="pa-ai-emergency-pills">
              {EMERGENCY_SIGNS.map((sign) => (
                <span key={sign.label} className="pa-ai-emergency-pill">
                  <span aria-hidden="true">{sign.icon}</span>
                  <span>{sign.label}</span>
                </span>
              ))}
            </div>
          </div>
        </div>
      </section>

      {/* 6. Connecting Farmers with Veterinarians (Deep Forest-Emerald 4-Step Connected Flow) */}
      <section aria-labelledby="vet-support-heading" className="pa-ai-benefits-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="pa-ai-benefits-frame">
            <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.5rem' }}>
              <span className="pa-ai-benefits-eyebrow">Qualified Clinical Care</span>
              <h2 id="vet-support-heading" className="pa-ai-benefits-heading">
                Connecting Farmers with Veterinarians
              </h2>
              <p className="pa-ai-benefits-subtitle">
                From your first photo to doctor advice, prescription, and recovery follow-up.
              </p>
            </div>

            <div className="pa-ai-benefits-grid">
              {VET_CONNECT_FLOW.map((card) => {
                const isSelected = activeVetStepId === card.id
                return (
                  <button
                    key={card.id}
                    type="button"
                    aria-pressed={isSelected}
                    className={`pa-farmer-vet-card ${isSelected ? 'is-active' : ''}`}
                    onMouseEnter={() => setActiveVetStepId(card.id)}
                    onClick={() => setActiveVetStepId(card.id)}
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

      {/* 7. Simple Steps to Get Started (Interactive Presentation Step Guide — Clean SRS Flow) */}
      <section aria-labelledby="get-started-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Easy App Guide</span>
            <h2
              id="get-started-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Simple Steps to Get Started
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Start caring for your animals in 4 simple steps — tap any step to see how it works.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {START_STEPS.map((step, idx) => {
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
                    <span className="pa-user-platform-pill">Mobile App</span>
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

          {/* Interactive Selected Step Showcase Bar */}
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
                <span className="pa-flow-io-label">Easy Action:</span>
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

      {/* 8. Interactive Farmer FAQs (Matched to AI Health Spotlight Theme) */}
      <section aria-labelledby="farmers-faq-heading" className="pa-ai-faq-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Common Questions</span>
            <h2
              id="farmers-faq-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Frequently Asked Questions for Farmers
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Pick a topic or tap any question to read a quick, clear answer.
            </p>
          </div>

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Farmer FAQ topics">
            {(
              [
                { id: 'all', label: 'All Questions (6)' },
                { id: 'app', label: '📱 App & Voice' },
                { id: 'vets', label: '🩺 AI & Vets' },
                { id: 'stores', label: '💊 Stores & Card' },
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
