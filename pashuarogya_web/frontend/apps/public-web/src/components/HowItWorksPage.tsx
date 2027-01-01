import { useEffect, useState, type CSSProperties } from 'react'
import { AmbientPageHero } from './AmbientPageHero'
import {
  FarmerSymbol,
  VetDoctorSymbol,
  GoshalaShelterSymbol,
  PharmacyStoreSymbol,
  PreventiveShieldSymbol,
  VillageAlertSymbol,
  type ConnectedUserIconComponent,
} from './icons/ConnectedUserSymbols'

interface HowItWorksPageProps {
  onNavigateHome: (sectionId?: string) => void
  onNavigateAbout: () => void
  onNavigateAiHealth?: () => void
}

interface FlowStepItem {
  stepNumber: string
  title: string
  shortText: string
  mainEmoji: string
  badgeEmoji: string
  animClass: 'anim-float' | 'anim-pop' | 'anim-wave'
  showScanBeam?: boolean
  symBg: string
  symBorder: string
  symRing: string
  farmerAction: string
  appAction: string
  outcome: string
}

const FLOW_STEPS: readonly FlowStepItem[] = [
  {
    stepNumber: '01',
    title: 'Register Animal',
    shortText: 'Create digital cow passport',
    mainEmoji: '🐄',
    badgeEmoji: '🏷️',
    animClass: 'anim-float',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    farmerAction: 'Add ear tag & breed',
    appAction: 'Builds health ID card',
    outcome: 'Lifelong record saved',
  },
  {
    stepNumber: '02',
    title: 'Snap Symptoms',
    shortText: 'Take photo, video, or voice',
    mainEmoji: '📸',
    badgeEmoji: '🎤',
    animClass: 'anim-pop',
    showScanBeam: true,
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    farmerAction: 'Click photo of issue',
    appAction: 'Links signs to animal',
    outcome: 'Clear symptom file',
  },
  {
    stepNumber: '03',
    title: 'AI Quick Check',
    shortText: 'Instant early risk signal',
    mainEmoji: '🤖',
    badgeEmoji: '⚡',
    animClass: 'anim-pop',
    showScanBeam: true,
    symBg: '#f5f3ff',
    symBorder: '#ddd6fe',
    symRing: '#a78bfa',
    farmerAction: 'Tap Run AI Check',
    appAction: 'Scans signs & history',
    outcome: 'Preliminary risk tier',
  },
  {
    stepNumber: '04',
    title: 'Safe Care Tips',
    shortText: 'Immediate comfort guidance',
    mainEmoji: '📋',
    badgeEmoji: '✅',
    animClass: 'anim-float',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    farmerAction: 'Read simple action card',
    appAction: 'Shows isolate & rest tips',
    outcome: 'Safe care before vet arrives',
  },
  {
    stepNumber: '05',
    title: 'Connect Vet',
    shortText: 'Share report with doctor',
    mainEmoji: '👨‍⚕️',
    badgeEmoji: '📲',
    animClass: 'anim-wave',
    symBg: '#ecfeff',
    symBorder: '#a5f3fc',
    symRing: '#22d3ee',
    farmerAction: 'Book call or visit',
    appAction: 'Sends case & passport',
    outcome: 'Doctor prescription ready',
  },
  {
    stepNumber: '06',
    title: 'Find Medicine',
    shortText: 'Check nearby store stock',
    mainEmoji: '💊',
    badgeEmoji: '📍',
    animClass: 'anim-pop',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    farmerAction: 'Search prescribed medicine',
    appAction: 'Checks live store stock',
    outcome: 'Pick up with zero wasted trip',
  },
  {
    stepNumber: '07',
    title: 'Stay Protected',
    shortText: 'Vaccine & recovery alerts',
    mainEmoji: '🛡️',
    badgeEmoji: '🔔',
    animClass: 'anim-float',
    symBg: '#fff1f2',
    symBorder: '#fecdd3',
    symRing: '#fb7185',
    farmerAction: 'Log recovery status',
    appAction: 'Updates vaccine calendar',
    outcome: 'Timely herd protection alerts',
  },
]

interface ConnectedUserCardItem {
  id: string
  stepNum: string
  shortLabel: string
  role: string
  platform: string
  desc: string
  tag: string
  flowAction: string
  symBg: string
  symBorder: string
  symRing: string
  badgeEmoji: string
  Symbol: ConnectedUserIconComponent
}

const CONNECTED_USERS: readonly ConnectedUserCardItem[] = [
  {
    id: 'farmers',
    stepNum: '01',
    shortLabel: 'Farmer',
    role: 'Rural Farmers',
    platform: 'Mobile App',
    desc: 'Register animals, snap symptoms, book vets, and check local medicine stock.',
    tag: 'Early Care & Alerts',
    flowAction: 'Reports Symptoms',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    badgeEmoji: '📱',
    Symbol: FarmerSymbol,
  },
  {
    id: 'vets',
    stepNum: '02',
    shortLabel: 'Vet Doctor',
    role: 'Veterinary Doctors',
    platform: 'Vet Portal',
    desc: 'View photo history, give digital advice, and schedule farm visits.',
    tag: 'Verified Advice',
    flowAction: 'Sends Guidance',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    badgeEmoji: '🩺',
    Symbol: VetDoctorSymbol,
  },
  {
    id: 'goshalas',
    stepNum: '03',
    shortLabel: 'Goshala',
    role: 'Goshalas & Shelters',
    platform: 'Herd App',
    desc: 'Manage shelter tags, shed intake, and group vaccination drives.',
    tag: 'Herd & Shed Tracking',
    flowAction: 'Tracks Herd Care',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
    badgeEmoji: '🏠',
    Symbol: GoshalaShelterSymbol,
  },
  {
    id: 'pharmacies',
    stepNum: '04',
    shortLabel: 'Pharmacy',
    role: 'Veterinary Pharmacies',
    platform: 'Web Store',
    desc: 'Keep live medicine stock updated for nearby farmers and prescriptions.',
    tag: 'Live Store Stock',
    flowAction: 'Confirms Stock',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    badgeEmoji: '💊',
    Symbol: PharmacyStoreSymbol,
  },
]

interface ProtectionCardItem {
  id: string
  num: string
  eyebrow: string
  title: string
  subtitle: string
  footerNote: string
  symBg: string
  symBorder: string
  symRing: string
  badgeEmoji: string
  Symbol: ConnectedUserIconComponent
  features: Array<{
    icon: string
    label: string
    hint: string
  }>
}

const PROTECTION_MODULES: readonly ProtectionCardItem[] = [
  {
    id: 'preventive-reminders',
    num: '01',
    eyebrow: 'Herd Care',
    title: 'Preventive Reminders',
    subtitle: 'Stay on schedule before seasonal illness starts.',
    footerNote: 'Automatic alerts once an animal is registered',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
    badgeEmoji: '📅',
    Symbol: PreventiveShieldSymbol,
    features: [
      {
        icon: '💉',
        label: 'Vaccine Calendar',
        hint: 'Timely vaccination alerts for every animal',
      },
      {
        icon: '🌿',
        label: 'Deworming Alerts',
        hint: 'Regular seasonal care and health reminders',
      },
      {
        icon: '🪪',
        label: 'Portable Passport',
        hint: 'Digital health record stays with the animal',
      },
    ],
  },
  {
    id: 'community-notices',
    num: '02',
    eyebrow: 'Regional Safety',
    title: 'Verified Community Notices',
    subtitle: 'Early village warnings reviewed by veterinary doctors.',
    footerNote: 'Doctor-checked alerts — farm identity stays private',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    badgeEmoji: '🔔',
    Symbol: VillageAlertSymbol,
    features: [
      {
        icon: '📊',
        label: 'Early Trend Watch',
        hint: 'Spotting rising local symptoms early',
      },
      {
        icon: '🩺',
        label: 'Vet-Checked Alerts',
        hint: 'Doctors review notices before alerts go out',
      },
      {
        icon: '🔒',
        label: 'Farm Privacy Safe',
        hint: 'Your personal farm and phone stay private',
      },
    ],
  },
]

function symbolVars(item: { symBg: string; symBorder: string; symRing: string }): CSSProperties {
  return {
    ['--sym-bg' as string]: item.symBg,
    ['--sym-border' as string]: item.symBorder,
    ['--sym-ring' as string]: item.symRing,
  }
}

export function HowItWorksPage(_props: HowItWorksPageProps) {
  const [activeIndex, setActiveIndex] = useState(0)
  const [isAutoPlaying, setIsAutoPlaying] = useState(true)
  const [isHovering, setIsHovering] = useState(false)
  const [activeUserIndex, setActiveUserIndex] = useState(0)
  const [activeProtectId, setActiveProtectId] = useState<string>('preventive-reminders')

  useEffect(() => {
    if (!isAutoPlaying || isHovering) return
    const timer = window.setInterval(() => {
      setActiveIndex((prev) => (prev + 1) % FLOW_STEPS.length)
    }, 2600)
    return () => window.clearInterval(timer)
  }, [isAutoPlaying, isHovering])

  const activeStep = FLOW_STEPS[activeIndex]
  const topRowSteps = FLOW_STEPS.slice(0, 4)
  const bottomRowSteps = FLOW_STEPS.slice(4)

  const heroFlowPreview = (
    <div className="pa-hero-mini-flow" aria-label="4-stage app overview">
      <span className="pa-hero-mini-pill">
        <span aria-hidden="true">🐄</span> Register
      </span>
      <span className="pa-hero-mini-arrow" aria-hidden="true">
        →
      </span>
      <span className="pa-hero-mini-pill">
        <span aria-hidden="true">📸</span> Scan
      </span>
      <span className="pa-hero-mini-arrow" aria-hidden="true">
        →
      </span>
      <span className="pa-hero-mini-pill">
        <span aria-hidden="true">🤖</span> AI Triage
      </span>
      <span className="pa-hero-mini-arrow" aria-hidden="true">
        →
      </span>
      <span className="pa-hero-mini-pill">
        <span aria-hidden="true">🛡️</span> Protected
      </span>
    </div>
  )

  function renderStepCard(step: FlowStepItem, index: number, showConnectorAfter: boolean) {
    const isActive = index === activeIndex
    return (
      <div key={step.stepNumber} className="pa-flow-node-slot">
        <button
          type="button"
          className={`pa-flow-card ${isActive ? 'is-active' : ''}`}
          onClick={() => {
            setActiveIndex(index)
            setIsAutoPlaying(false)
          }}
          aria-pressed={isActive}
        >
          <div className="pa-flow-card-top">
            <span className="pa-flow-step-num">{step.stepNumber}</span>
            <span className="pa-flow-live-dot" aria-hidden="true" />
          </div>

          <div
            className="pa-flow-symbol-stage"
            style={symbolVars(step)}
            aria-hidden="true"
          >
            <span className="pa-flow-symbol-ring" />
            {step.showScanBeam && <span className="pa-flow-scan-beam" />}
            <span className={`pa-flow-emoji ${step.animClass}`}>{step.mainEmoji}</span>
            <span className="pa-flow-corner-badge">{step.badgeEmoji}</span>
          </div>

          <h3 className="pa-flow-card-title">{step.title}</h3>
          <p className="pa-flow-card-short">{step.shortText}</p>
        </button>

        {showConnectorAfter && (
          <span className="pa-flow-connector" aria-hidden="true">
            →
          </span>
        )}
      </div>
    )
  }

  return (
    <article
      style={{
        width: '100%',
        backgroundColor: '#FFFFFF',
        color: 'var(--color-text-main)',
      }}
    >
      {/* 1. Split Hero with Workflow-Focused Photos */}
      <AmbientPageHero pageKey="how-it-works" extraContent={heroFlowPreview} />

      {/* 2. Simple Visual Animated 7-Step Flow */}
      <section
        aria-labelledby="process-heading"
        style={{
          paddingTop: '4.25rem',
          paddingBottom: '4.5rem',
          backgroundColor: '#FFFFFF',
          borderBottom: '1px solid var(--color-border)',
        }}
      >
        <div
          className="container"
          style={{
            maxWidth: '1140px',
            margin: '0 auto',
            paddingLeft: '1.5rem',
            paddingRight: '1.5rem',
          }}
        >
          <div style={{ textAlign: 'center', maxWidth: '680px', margin: '0 auto 2.75rem' }}>
            <span className="pa-section-eyebrow">Visual App Guide</span>
            <h2
              id="process-heading"
              style={{
                fontSize: 'clamp(1.8rem, 2.6vw, 2.4rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.65rem',
              }}
            >
              7-Step Animal Care Flow
            </h2>
            <p style={{ fontSize: '1rem', color: 'var(--color-text-muted)', lineHeight: 1.5 }}>
              Understand the complete app in seconds — tap any symbol card or follow the live tour.
            </p>

            <div className="pa-flow-controls">
              <button
                type="button"
                className={`pa-flow-play-btn ${!isAutoPlaying ? 'is-paused' : ''}`}
                onClick={() => setIsAutoPlaying((prev) => !prev)}
              >
                <span aria-hidden="true">{isAutoPlaying ? '⏸' : '▶'}</span>
                <span>{isAutoPlaying ? 'Pause Tour' : 'Play Auto Flow'}</span>
              </button>

              <div className="pa-flow-progress-dots" role="tablist" aria-label="Jump to step">
                {FLOW_STEPS.map((s, idx) => (
                  <button
                    key={s.stepNumber}
                    type="button"
                    role="tab"
                    aria-selected={idx === activeIndex}
                    aria-label={`Step ${s.stepNumber}: ${s.title}`}
                    className={`pa-flow-dot-step ${idx === activeIndex ? 'is-active' : ''}`}
                    onClick={() => {
                      setActiveIndex(idx)
                      setIsAutoPlaying(false)
                    }}
                  />
                ))}
              </div>
            </div>
          </div>

          {/* Interactive Connected Visual Flow Pipeline */}
          <div
            className="pa-flow-board"
            onMouseEnter={() => setIsHovering(true)}
            onMouseLeave={() => setIsHovering(false)}
          >
            {/* Row 1: Steps 01 -> 02 -> 03 -> 04 */}
            <div className="pa-flow-row">
              {topRowSteps.map((step, idx) =>
                renderStepCard(step, idx, idx < topRowSteps.length - 1),
              )}
            </div>

            {/* Clean Visual Direction Connector between Row 1 and Row 2 */}
            <div className="pa-flow-bridge" aria-hidden="true">
              <span className="pa-flow-bridge-line" />
              <span className="pa-flow-bridge-pill">
                <span>Step 04</span>
                <span>↘</span>
                <span>Doctor &amp; Medicine Care</span>
              </span>
              <span className="pa-flow-bridge-line" />
            </div>

            {/* Row 2: Steps 05 -> 06 -> 07 */}
            <div className="pa-flow-row">
              {bottomRowSteps.map((step, idx) =>
                renderStepCard(step, idx + 4, idx < bottomRowSteps.length - 1),
              )}
            </div>
          </div>

          {/* Clean Light-Green & Forest-Green Highlighted Step Detail Banner */}
          <div
            key={activeStep.stepNumber}
            className="pa-flow-spotlight"
            aria-live="polite"
          >
            <div className="pa-flow-spotlight-left">
              <div
                className="pa-flow-spotlight-badge"
                style={symbolVars(activeStep)}
                aria-hidden="true"
              >
                {activeStep.mainEmoji}
              </div>
              <div>
                <span className="pa-flow-spotlight-pill">
                  Step {activeStep.stepNumber} Active
                </span>
                <div className="pa-flow-spotlight-title">{activeStep.title}</div>
              </div>
            </div>

            <div className="pa-flow-spotlight-chips">
              <span className="pa-flow-io-chip">
                <span aria-hidden="true">👆</span>
                <span className="pa-flow-io-label">You:</span>
                <span>{activeStep.farmerAction}</span>
              </span>
              <span className="pa-flow-io-chip is-app">
                <span aria-hidden="true">⚡</span>
                <span className="pa-flow-io-label">App:</span>
                <span>{activeStep.appAction}</span>
              </span>
              <span className="pa-flow-io-chip is-result">
                <span aria-hidden="true">✅</span>
                <span className="pa-flow-io-label">Result:</span>
                <span>{activeStep.outcome}</span>
              </span>
            </div>
          </div>

          {/* Concise AI Safety Boundary Pill */}
          <div className="pa-flow-safety-strip">
            <span aria-hidden="true">🩺</span>
            <span>
              <strong>Safety Note:</strong> AI checks give preliminary triage guidance only — always
              contact a licensed veterinarian for serious or urgent symptoms.
            </span>
          </div>
        </div>
      </section>

      {/* 3. Who Uses PashuArogya (Aligned 4-Column Connected Role Cards) */}
      <section aria-labelledby="who-uses-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">4 Connected Users</span>
            <h2
              id="who-uses-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Who Uses PashuArogya
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Everyone works together on one simple platform — hover or tap a card to explore each role.
            </p>
          </div>

          <div className="pa-connected-users-grid">
            {CONNECTED_USERS.map((user, idx) => {
              const isActive = idx === activeUserIndex
              const UserSymbol = user.Symbol
              return (
                <button
                  key={user.id}
                  type="button"
                  aria-pressed={isActive}
                  className={`pa-user-card ${isActive ? 'is-active' : ''}`}
                  onMouseEnter={() => setActiveUserIndex(idx)}
                  onClick={() => setActiveUserIndex(idx)}
                >
                  <div className="pa-user-card-top">
                    <span className="pa-user-step-pill">{user.stepNum}</span>
                    <span className="pa-user-platform-pill">{user.platform}</span>
                  </div>

                  <div
                    className="pa-user-symbol-stage"
                    style={symbolVars(user)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <UserSymbol />
                    <span className="pa-user-corner-badge">{user.badgeEmoji}</span>
                  </div>

                  <h3 className="pa-user-card-title">{user.role}</h3>
                  <p className="pa-user-card-desc">{user.desc}</p>

                  <span className="pa-user-card-chip">
                    <span aria-hidden="true">✓</span>
                    <span>{user.tag}</span>
                  </span>
                </button>
              )
            })}
          </div>

          {/* Connected Workflow Chain Synchronized with User Cards */}
          <div className="pa-users-sync-strip" aria-label="How all 4 roles work together">
            {CONNECTED_USERS.map((user, idx) => {
              const active = idx === activeUserIndex
              return (
                <div key={user.id} className="pa-users-sync-slot">
                  <button
                    type="button"
                    className={`pa-users-sync-node ${active ? 'is-active' : ''}`}
                    onClick={() => setActiveUserIndex(idx)}
                  >
                    <span aria-hidden="true">{user.badgeEmoji}</span>
                    <span>{user.shortLabel}:</span>
                    <strong>{user.flowAction}</strong>
                  </button>
                  {idx < CONNECTED_USERS.length - 1 && (
                    <span className="pa-users-sync-arrow" aria-hidden="true">
                      →
                    </span>
                  )}
                </div>
              )
            })}
          </div>
        </div>
      </section>

      {/* 4. Proactive Protection Summary (Green & Light-Green Structured Protection Cards) */}
      <section aria-labelledby="preventive-community-heading" className="pa-protect-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Always Protected</span>
            <h2
              id="preventive-community-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.6rem',
              }}
            >
              Preventive Care &amp; Village Alerts
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Keep your herd healthy before emergencies happen.
            </p>
          </div>

          <div className="pa-protect-grid">
            {PROTECTION_MODULES.map((mod) => {
              const active = activeProtectId === mod.id
              const ModSymbol = mod.Symbol
              return (
                <div
                  key={mod.id}
                  className={`pa-protect-card ${active ? 'is-active' : ''}`}
                  onMouseEnter={() => setActiveProtectId(mod.id)}
                  onClick={() => setActiveProtectId(mod.id)}
                >
                  <div className="pa-protect-card-head">
                    <div
                      className="pa-protect-symbol-stage"
                      style={symbolVars(mod)}
                      aria-hidden="true"
                    >
                      <span className="pa-flow-symbol-ring" />
                      <ModSymbol />
                      <span className="pa-user-corner-badge">{mod.badgeEmoji}</span>
                    </div>

                    <div className="pa-protect-head-text">
                      <div className="pa-protect-head-badges">
                        <span className="pa-protect-eyebrow">{mod.eyebrow}</span>
                        <span className="pa-user-step-pill">{mod.num}</span>
                      </div>
                      <h3 className="pa-protect-title">{mod.title}</h3>
                      <p className="pa-protect-subtitle">{mod.subtitle}</p>
                    </div>
                  </div>

                  <ul className="pa-protect-list">
                    {mod.features.map((feat) => (
                      <li key={feat.label} className="pa-protect-list-row">
                        <span className="pa-protect-row-icon" aria-hidden="true">
                          {feat.icon}
                        </span>
                        <div className="pa-protect-row-copy">
                          <span className="pa-protect-row-title">{feat.label}</span>
                          <span className="pa-protect-row-hint">{feat.hint}</span>
                        </div>
                        <span className="pa-protect-row-check" aria-hidden="true">
                          ✓
                        </span>
                      </li>
                    ))}
                  </ul>

                  <div className="pa-protect-footer">
                    <span className="pa-protect-footer-dot" aria-hidden="true" />
                    <span>{mod.footerNote}</span>
                  </div>
                </div>
              )
            })}
          </div>
        </div>
      </section>
    </article>
  )
}
