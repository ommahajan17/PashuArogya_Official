import { useState, type CSSProperties } from 'react'
import { AmbientPageHero } from './AmbientPageHero'
import {
  AiUploadSymbol,
  AiBrainScanSymbol,
  AiActionOutputSymbol,
  CapPhotoHighlightSymbol,
  CapMultimodalSymbol,
  CapRiskLevelSymbol,
  CapPassportSyncSymbol,
  CapVetBriefSymbol,
  CapCommunityRadarSymbol,
  BenFastActionSymbol,
  BenCostSaveSymbol,
  BenBetterVisitSymbol,
  BenHerdSafetySymbol,
  type AiSymbolComponent,
} from './icons/AiHealthSymbols'

interface AiHealthPageProps {
  onNavigateHome: (sectionId?: string) => void
  onNavigateHowItWorks: () => void
  onNavigateAbout: () => void
  onNavigateForFarmers?: () => void
}

interface PhaseItem {
  id: string
  stepNum: string
  badge: string
  title: string
  shortText: string
  points: string[]
  symBg: string
  symBorder: string
  symRing: string
  Symbol: AiSymbolComponent
}

interface CapabilityCard {
  id: string
  tag: string
  title: string
  desc: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: AiSymbolComponent
}

interface BenefitCard {
  id: string
  stat: string
  title: string
  desc: string
  symBg: string
  symBorder: string
  symRing: string
  Symbol: AiSymbolComponent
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

type BoundaryFilter = 'all' | 'ai-helps' | 'doctor-only'
type FaqCategory = 'all' | 'safety' | 'usage' | 'alerts'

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

const ASSESSMENT_PHASES: readonly PhaseItem[] = [
  {
    id: 'input',
    stepNum: '01',
    badge: 'Input',
    title: 'Share Symptoms',
    shortText: 'Upload a clear photo, short video, or voice note beside your animal profile.',
    points: ['Photo or short video', 'Speak in your local language', 'Links to Health Passport'],
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: AiUploadSymbol,
  },
  {
    id: 'scan',
    stepNum: '02',
    badge: 'AI Check',
    title: 'Smart AI Scan',
    shortText: 'AI checks visible signs and past vaccine history to spot early risk signals.',
    points: ['Highlights visual signs', 'Shows Low / Medium / Urgent risk', 'Checks vaccine timeline'],
    symBg: '#f5f3ff',
    symBorder: '#ddd6fe',
    symRing: '#a78bfa',
    Symbol: AiBrainScanSymbol,
  },
  {
    id: 'output',
    stepNum: '03',
    badge: 'Care & Vet',
    title: 'Tips & Vet Report',
    shortText: 'Get safe first-aid care steps and a ready summary for a verified vet doctor.',
    points: ['Immediate care & rest tips', 'Isolation notice if needed', 'Clear summary for vet review'],
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: AiActionOutputSymbol,
  },
]

const AI_CAPABILITIES: readonly CapabilityCard[] = [
  {
    id: 'photo-check',
    tag: 'Photo Check',
    title: 'Spot Visible Signs',
    desc: 'Flags skin spots, swelling, or posture changes fast.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: CapPhotoHighlightSymbol,
  },
  {
    id: 'easy-upload',
    tag: 'Easy Input',
    title: 'Photo, Video or Voice',
    desc: 'Speak or upload media instead of typing long text.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: CapMultimodalSymbol,
  },
  {
    id: 'risk-levels',
    tag: 'Urgency Guide',
    title: 'Clear Risk Levels',
    desc: 'Shows Low, Medium, or Urgent priority at a glance.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: CapRiskLevelSymbol,
  },
  {
    id: 'passport-sync',
    tag: 'Passport Sync',
    title: 'Reads Health History',
    desc: 'Checks past vaccines and illness records automatically.',
    symBg: '#f0fdfa',
    symBorder: '#99f6e4',
    symRing: '#2dd4bf',
    Symbol: CapPassportSyncSymbol,
  },
  {
    id: 'doctor-brief',
    tag: 'Doctor Brief',
    title: 'Fast Vet Summary',
    desc: 'Organizes photos and timeline cleanly for your doctor.',
    symBg: '#f5f3ff',
    symBorder: '#ddd6fe',
    symRing: '#a78bfa',
    Symbol: CapVetBriefSymbol,
  },
  {
    id: 'safety-watch',
    tag: 'Vet Verified',
    title: 'Village Trend Watch',
    desc: 'Flags rising local cases for doctor review before alerts.',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    Symbol: CapCommunityRadarSymbol,
  },
]

const EARLY_BENEFITS: readonly BenefitCard[] = [
  {
    id: 'fast-help',
    stat: 'Save Time',
    title: 'Help Arrives Faster',
    desc: 'Spot early signs and call a vet before illness worsens.',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    Symbol: BenFastActionSymbol,
  },
  {
    id: 'lower-cost',
    stat: 'Cost Protection',
    title: 'Lower Care Costs',
    desc: 'Catching mild issues early helps avoid emergencies.',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    Symbol: BenCostSaveSymbol,
  },
  {
    id: 'better-visit',
    stat: 'Clear Evidence',
    title: 'Better Vet Visits',
    desc: 'Doctors see photos and history cleanly right away.',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    Symbol: BenBetterVisitSymbol,
  },
  {
    id: 'herd-safe',
    stat: 'Herd Safety',
    title: 'Protect Other Animals',
    desc: 'Prompt separation tips help stop illness spreading.',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    Symbol: BenHerdSafetySymbol,
  },
]

const BOUNDARY_ROWS: readonly BoundaryRow[] = [
  {
    id: 'check',
    icon: '🔍',
    topic: 'Symptom Check',
    aiAllowed: true,
    aiLabel: 'Spots early signs & risk level',
    doctorLabel: 'Confirms real diagnosis',
    quickRule: 'AI highlights visible clues fast — only a veterinary doctor gives the final medical diagnosis.',
  },
  {
    id: 'medicine',
    icon: '💊',
    topic: 'Medicines & Doses',
    aiAllowed: false,
    aiLabel: 'Never prescribes medicines',
    doctorLabel: 'Writes safe prescriptions',
    quickRule: 'AI never suggests drug doses or antibiotics. Only a licensed vet can prescribe treatment.',
  },
  {
    id: 'exam',
    icon: '🩺',
    topic: 'Checkup & Care',
    aiAllowed: true,
    aiLabel: 'Gives first-aid comfort tips',
    doctorLabel: 'Examines animal physically',
    quickRule: 'Use AI tips for safe immediate comfort or isolation while arranging a real vet checkup.',
  },
  {
    id: 'history',
    icon: '🪪',
    topic: 'Health Records',
    aiAllowed: true,
    aiLabel: 'Reads past vaccines & cases',
    doctorLabel: 'Logs medical treatments',
    quickRule: 'Your animal Health Passport keeps vaccines and doctor treatment history accurate in one place.',
  },
  {
    id: 'alerts',
    icon: '🔔',
    topic: 'Village Alerts',
    aiAllowed: false,
    aiLabel: 'Never auto-sends outbreak alerts',
    doctorLabel: 'Reviews & approves notices',
    quickRule: 'AI only flags local clusters internally; vets and admins verify alerts before farmers receive them.',
  },
]

const EMERGENCY_SIGNS = [
  { icon: '🌡️', label: 'High Fever' },
  { icon: '🫁', label: 'Breathing Trouble' },
  { icon: '🫃', label: 'Acute Bloat' },
  { icon: '🐄', label: 'Cannot Stand' },
] as const

const FAQS: readonly FaqItem[] = [
  {
    id: 'faq-vet-replace',
    category: 'safety',
    categoryLabel: 'Safety & Limits',
    emoji: '🩺',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'Licensed veterinary doctors always lead the final diagnosis and treatment.',
    question: 'Is PashuArogya AI a replacement for a veterinary doctor?',
    answer:
      'No. AI only gives a quick early check and risk guide. A licensed veterinary doctor must confirm the condition and decide the treatment.',
  },
  {
    id: 'faq-prescribe',
    category: 'safety',
    categoryLabel: 'Safety & Limits',
    emoji: '🛡️',
    accentBg: '#ecfdf5',
    accentBorder: '#a7f3d0',
    accentText: '#15803d',
    keyPoint: 'Only a registered veterinary doctor writes prescriptions or antibiotic doses.',
    question: 'Can the AI suggest or prescribe medicines and antibiotics?',
    answer:
      'No. The AI never prescribes medicines, doses, or antibiotics. Only a registered veterinary doctor writes prescriptions.',
  },
  {
    id: 'faq-media',
    category: 'usage',
    categoryLabel: 'How to Upload',
    emoji: '📸',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'Share skin photos, walking videos, voice notes, and simple tap checks.',
    question: 'What photos or symptoms can farmers upload?',
    answer:
      'You can upload clear photos of skin, eyes, hooves, or swelling, a short walking/breathing video, voice notes, and simple checklist taps.',
  },
  {
    id: 'faq-voice',
    category: 'usage',
    categoryLabel: 'How to Upload',
    emoji: '🎤',
    accentBg: '#eff6ff',
    accentBorder: '#bfdbfe',
    accentText: '#1d4ed8',
    keyPoint: 'Record spoken observations directly in supported regional languages.',
    question: 'Can farmers speak instead of typing symptom details?',
    answer:
      'Yes. Farmers can record spoken observations in supported local languages instead of typing long text.',
  },
  {
    id: 'faq-passport',
    category: 'alerts',
    categoryLabel: 'Records & Alerts',
    emoji: '🪪',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Past vaccines, breed, age, and earlier illness notes stay linked automatically.',
    question: 'How does past animal health history help the check?',
    answer:
      'When your animal has a Health Passport, AI automatically checks breed, age, past vaccines, and earlier illnesses for better context.',
  },
  {
    id: 'faq-alerts',
    category: 'alerts',
    categoryLabel: 'Records & Alerts',
    emoji: '🔔',
    accentBg: '#fffbeb',
    accentBorder: '#fde68a',
    accentText: '#b45309',
    keyPoint: 'Veterinarians and admins verify local patterns before community alerts go out.',
    question: 'Does AI send village disease warnings automatically?',
    answer:
      'No. AI spots rising local patterns privately first, then licensed vets and moderators verify before sending village alerts.',
  },
]

function symbolVars(item: { symBg: string; symBorder: string; symRing: string }): CSSProperties {
  return {
    ['--sym-bg' as string]: item.symBg,
    ['--sym-border' as string]: item.symBorder,
    ['--sym-ring' as string]: item.symRing,
  }
}

export function AiHealthPage(_props: AiHealthPageProps) {
  const [activePhaseIndex, setActivePhaseIndex] = useState(0)
  const [boundaryFilter, setBoundaryFilter] = useState<BoundaryFilter>('all')
  const [activeBoundaryId, setActiveBoundaryId] = useState<string>('check')
  const [faqCategory, setFaqCategory] = useState<FaqCategory>('all')
  const [activeFaqId, setActiveFaqId] = useState<string>(FAQS[0].id)

  const visibleBoundaries = BOUNDARY_ROWS.filter((row) => {
    if (boundaryFilter === 'ai-helps') return row.aiAllowed
    if (boundaryFilter === 'doctor-only') return !row.aiAllowed
    return true
  })

  const selectedBoundary =
    visibleBoundaries.find((row) => row.id === activeBoundaryId) ?? visibleBoundaries[0]

  const visibleFaqs = FAQS.filter(
    (item) => faqCategory === 'all' || item.category === faqCategory,
  )
  const selectedFaq = visibleFaqs.find((f) => f.id === activeFaqId) ?? visibleFaqs[0]
  const selectedFaqIndex = visibleFaqs.findIndex((f) => f.id === selectedFaq.id)

  const heroFlowPreview = (
    <div className="pa-hero-mini-flow" aria-label="AI check steps">
      <span className="pa-hero-mini-pill">
        <span aria-hidden="true">📸</span> Photo or Voice
      </span>
      <span className="pa-hero-mini-arrow" aria-hidden="true">
        →
      </span>
      <span className="pa-hero-mini-pill">
        <span aria-hidden="true">🤖</span> AI Risk Check
      </span>
      <span className="pa-hero-mini-arrow" aria-hidden="true">
        →
      </span>
      <span className="pa-hero-mini-pill">
        <span aria-hidden="true">🩺</span> Vet Review
      </span>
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
      {/* 1. Split Hero with AI Scan Visual Showcase */}
      <AmbientPageHero pageKey="ai-health" extraContent={heroFlowPreview} />

      {/* 2. How AI Health Assessment Works (Interactive 3-Step Pipeline) */}
      <section aria-labelledby="how-ai-works-heading" className="pa-ai-phase-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.75rem' }}>
            <span className="pa-section-eyebrow">Simple 3-Step Check</span>
            <h2
              id="how-ai-works-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              How AI Health Assessment Works
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              From farm photo to structured vet report in three clear steps.
            </p>
          </div>

          <div className="pa-ai-phase-grid">
            {ASSESSMENT_PHASES.map((phase, idx) => {
              const active = idx === activePhaseIndex
              const PhaseSymbol = phase.Symbol
              return (
                <button
                  key={phase.id}
                  type="button"
                  aria-pressed={active}
                  className={`pa-ai-phase-card ${active ? 'is-active' : ''}`}
                  onMouseEnter={() => setActivePhaseIndex(idx)}
                  onClick={() => setActivePhaseIndex(idx)}
                >
                  <div className="pa-ai-phase-top">
                    <span className="pa-user-step-pill">Step {phase.stepNum}</span>
                    <span className="pa-user-platform-pill">{phase.badge}</span>
                  </div>

                  <div className="pa-ai-phase-head">
                    <span
                      className="pa-ai-sym-box"
                      style={symbolVars(phase)}
                      aria-hidden="true"
                    >
                      <span className="pa-flow-symbol-ring" />
                      <PhaseSymbol />
                    </span>
                    <div className="pa-ai-phase-titles">
                      <h3 className="pa-ai-phase-title">{phase.title}</h3>
                      <p className="pa-ai-phase-short">{phase.shortText}</p>
                    </div>
                  </div>

                  <ul className="pa-eco-point-list" style={{ marginTop: '0.35rem' }}>
                    {phase.points.map((pt) => (
                      <li key={pt} className="pa-eco-point-item">
                        <span className="pa-eco-point-check" aria-hidden="true">
                          ✓
                        </span>
                        <span>{pt}</span>
                      </li>
                    ))}
                  </ul>
                </button>
              )
            })}
          </div>
        </div>
      </section>

      {/* 3. Key AI Health Capabilities (3x2 Distinct Animated Symbol Grid) */}
      <section aria-labelledby="capabilities-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.65rem' }}>
            <span className="pa-section-eyebrow">Smart &amp; Easy Tools</span>
            <h2
              id="capabilities-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Key AI Health Capabilities
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Six simple helpers built for rural speed and safe veterinary triage.
            </p>
          </div>

          <div className="pa-ai-cap-grid">
            {AI_CAPABILITIES.map((cap) => {
              const CapSymbol = cap.Symbol
              return (
                <article key={cap.id} className="pa-ai-cap-card">
                  <div
                    className="pa-ai-cap-sym"
                    style={symbolVars(cap)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <CapSymbol />
                  </div>

                  <div className="pa-ai-cap-body">
                    <span className="pa-eco-eyebrow">{cap.tag}</span>
                    <h3 className="pa-ai-cap-title">{cap.title}</h3>
                    <p className="pa-ai-cap-desc">{cap.desc}</p>
                  </div>
                </article>
              )
            })}
          </div>
        </div>
      </section>

      {/* 4. Benefits of Early Detection & Triage (Distinct Deep-Forest Theme + 4-Col Alignment) */}
      <section aria-labelledby="benefits-heading" className="pa-ai-benefits-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="pa-ai-benefits-frame">
            <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.5rem' }}>
              <span className="pa-ai-benefits-eyebrow">Early Care Impact</span>
              <h2 id="benefits-heading" className="pa-ai-benefits-heading">
                Benefits of Early Detection &amp; Triage
              </h2>
              <p className="pa-ai-benefits-subtitle">
                Spot health changes sooner, avoid sudden emergencies, and protect your whole herd.
              </p>
            </div>

            <div className="pa-ai-benefits-grid">
              {EARLY_BENEFITS.map((benefit, idx) => {
                const BenSymbol = benefit.Symbol
                return (
                  <article key={benefit.id} className="pa-ai-benefit-card">
                    <div className="pa-ai-benefit-top">
                      <span className="pa-user-step-pill">0{idx + 1}</span>
                      <span className="pa-ai-benefit-stat">{benefit.stat}</span>
                    </div>

                    <div
                      className="pa-ai-benefit-sym"
                      style={symbolVars(benefit)}
                      aria-hidden="true"
                    >
                      <span className="pa-flow-symbol-ring" />
                      <BenSymbol />
                    </div>

                    <h3 className="pa-ai-benefit-title">{benefit.title}</h3>
                    <p className="pa-ai-benefit-desc">{benefit.desc}</p>
                  </article>
                )
              })}
            </div>
          </div>
        </div>
      </section>

      {/* 5. Veterinary Support & Clinical Boundaries (Interactive Keyword Explorer) */}
      <section aria-labelledby="vet-support-heading" className="pa-ai-boundary-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Safe Clinical Rules</span>
            <h2
              id="vet-support-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Veterinary Support &amp; Clinical Boundaries
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Tap any topic below — see in seconds what AI assists with and what only doctors decide.
            </p>
          </div>

          {/* Filter Pills */}
          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Filter clinical boundaries">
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

          {/* Interactive Keyword Matrix */}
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

            {/* Live Selected Rule Spotlight */}
            <div className="pa-ai-boundary-spotlight" aria-live="polite">
              <div className="pa-ai-spotlight-badge">
                <span aria-hidden="true">{selectedBoundary.icon}</span>
                <span>{selectedBoundary.topic} Rule</span>
              </div>
              <p className="pa-ai-spotlight-text">{selectedBoundary.quickRule}</p>
            </div>
          </div>

          {/* Clean Emergency Strip */}
          <div className="pa-ai-emergency-strip">
            <div className="pa-ai-emergency-head">
              <span className="pa-ai-emergency-bang" aria-hidden="true">
                !
              </span>
              <div>
                <div className="pa-ai-emergency-title">Urgent Emergency Rule</div>
                <div className="pa-ai-emergency-sub">
                  If you notice these signs, skip AI wait and call a local veterinarian right away:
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

      {/* 6. Interactive Frequently Asked Questions */}
      <section aria-labelledby="faq-heading" className="pa-ai-faq-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '660px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Clear Answers</span>
            <h2
              id="faq-heading"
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

          {/* FAQ Category Filter Pills */}
          <div className="pa-ai-boundary-filters" role="tablist" aria-label="FAQ topics">
            {(
              [
                { id: 'all', label: 'All Questions (6)' },
                { id: 'safety', label: '🛡️ Safety & Limits' },
                { id: 'usage', label: '📸 How to Upload' },
                { id: 'alerts', label: '🪪 Records & Alerts' },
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

          {/* Split Interactive FAQ Selector + Colorful Answer Spotlight */}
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

                    {/* Inline answer automatically shown inside item on mobile screens */}
                    {isSelected && (
                      <div className="pa-ai-faq-inline-answer">
                        <p>{faq.answer}</p>
                        <div
                          className="pa-ai-faq-keypoint"
                          style={{
                            backgroundColor: faq.accentBg,
                            borderColor: faq.accentBorder,
                            color: '#123324',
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

            {/* Desktop Featured Colorful Interactive Answer Card */}
            <aside
              key={selectedFaq.id}
              className="pa-ai-faq-spotlight"
              style={{ ['--faq-accent' as string]: selectedFaq.accentText }}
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
