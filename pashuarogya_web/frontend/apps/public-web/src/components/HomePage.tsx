import { useState, type CSSProperties } from 'react'
import type { AppNavRoute } from './Header'
import { Hero } from './Hero'
import { FeatureBar } from './FeatureBar'

interface HomePageProps {
  onNavigate?: (route: AppNavRoute, sectionId?: string) => void
  onNavigateHowItWorks?: () => void
}

interface CareStoryStep {
  id: string
  stepNum: string
  title: string
  shortText: string
  emoji: string
  animClass: 'anim-float' | 'anim-pop' | 'anim-wave'
  showScanBeam?: boolean
  symBg: string
  symBorder: string
  symRing: string
  badge: string
  caption: string
  imageUrl: string
  alt: string
}

const CARE_JOURNEY_STEPS: readonly CareStoryStep[] = [
  {
    id: 'capture',
    stepNum: '01',
    title: 'Report & Share Symptoms',
    shortText: 'Select your animal and share photos, short video, voice, or symptoms.',
    emoji: '📸',
    animClass: 'anim-pop',
    showScanBeam: true,
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
    badge: 'Step 1 • Easy Reporting',
    caption: 'Photo, video, voice & symptoms beside your animal',
    imageUrl: '/images/showcase/workflow-app-capture.jpg',
    alt: 'Farmer taking a photo of tagged livestock with smartphone app in green pasture',
  },
  {
    id: 'triage',
    stepNum: '02',
    title: 'AI Check & Doctor Help',
    shortText: 'Get an early risk guide and connect directly with verified doctors.',
    emoji: '🤖',
    animClass: 'anim-pop',
    showScanBeam: true,
    symBg: '#f5f3ff',
    symBorder: '#ddd6fe',
    symRing: '#a78bfa',
    badge: 'Step 2 • Guidance & Doctor Care',
    caption: 'Preliminary AI check shared clearly with verified doctors',
    imageUrl: '/images/showcase/vet-portrait-clinic.jpg',
    alt: 'Veterinary doctor reviewing animal health report on digital tablet',
  },
  {
    id: 'pharmacy',
    stepNum: '03',
    title: 'Medicine Stock & Reminders',
    shortText: 'Check nearby store stock, track recovery, and get vaccine reminders.',
    emoji: '💊',
    animClass: 'anim-float',
    symBg: '#f0fdf4',
    symBorder: '#bbf7d0',
    symRing: '#4ade80',
    badge: 'Step 3 • Medicines & Prevention',
    caption: 'Live store availability plus ongoing preventive alerts',
    imageUrl: '/images/showcase/pharmacy-dispensing.jpg',
    alt: 'Medical store pharmacist checking veterinary medicines at clean counter',
  },
]

const SUPPORTED_ANIMAL_SCOPE = [
  { emoji: '🐄', label: 'Cows & Buffaloes' },
  { emoji: '🐐', label: 'Goats & Sheep' },
  { emoji: '🐃', label: 'Calves & Farm Livestock' },
  { emoji: '🐾', label: 'Farm & Home Pets' },
] as const

const ECOSYSTEM_CARDS: Array<{
  id: string
  eyebrow: string
  title: string
  points: string[]
  imageUrl: string
  alt: string
}> = [
  {
    id: 'farmers',
    eyebrow: '🧑‍🌾 Farmers & Owners',
    title: 'Health Card & Early Check',
    points: [
      'Easy health check',
      'Vaccines & records',
    ],
    imageUrl: '/images/showcase/workflow-app-flow.jpg',
    alt: 'Farmer holding digital animal health card beside cattle on village farm',
  },
  {
    id: 'vets',
    eyebrow: '🩺 Veterinary Doctors',
    title: 'Fast Doctor Consultation',
    points: [
      'View photos & history',
      'Share treatment advice',
    ],
    imageUrl: '/images/showcase/health-case-care.jpg',
    alt: 'Veterinary doctors examining animal health inside clean sheltered clinic bay',
  },
  {
    id: 'goshalas',
    eyebrow: '🏠 Goshalas & Shelters',
    title: 'Animal Shelter Care',
    points: [
      'Track shelter space',
      'Group care & vaccines',
    ],
    imageUrl: '/images/showcase/goshala-feeding-care.jpg',
    alt: 'Caretaker feeding green fodder to rescued cattle inside sunlit Goshala shed',
  },
  {
    id: 'pharmacies',
    eyebrow: '💊 Medical Stores',
    title: 'Nearby Medicine Stock',
    points: [
      'Check medicine stock',
      'Find nearby stores',
    ],
    imageUrl: '/images/showcase/pharmacy-storefront.jpg',
    alt: 'Clean green-and-white veterinary medical store shelves stocked with medicines',
  },
]

const PLATFORM_PILLARS: Array<{
  id: string
  number: string
  title: string
  description: string
  emoji: string
  badgeText: string
  animClass: 'anim-float' | 'anim-pop' | 'anim-wave'
  symBg: string
  symBorder: string
  symRing: string
}> = [
  {
    id: 'passport-continuity',
    number: '01',
    title: 'Digital Health Passport',
    description:
      'Vaccine dates, past illnesses, and treatment notes stay organized for every animal across visits or transfers.',
    emoji: '🛡️',
    badgeText: '🪪 Lifetime Record',
    animClass: 'anim-float',
    symBg: '#ecfdf5',
    symBorder: '#a7f3d0',
    symRing: '#34d399',
  },
  {
    id: 'clinician-safety',
    number: '02',
    title: 'Preliminary AI, Doctor-Led Care',
    description:
      'AI gives early guidance only — qualified veterinary doctors confirm diagnosis and write prescriptions.',
    emoji: '🩺',
    badgeText: '✅ Doctor-Led Safety',
    animClass: 'anim-wave',
    symBg: '#eff6ff',
    symBorder: '#bfdbfe',
    symRing: '#60a5fa',
  },
  {
    id: 'store-and-alert-rules',
    number: '03',
    title: 'Verified Stores & Safe Alerts',
    description:
      'Medical stores share live medicine availability only; doctors and moderators review local health notices first.',
    emoji: '🌾',
    badgeText: '🤝 Trusted Network',
    animClass: 'anim-pop',
    symBg: '#fffbeb',
    symBorder: '#fde68a',
    symRing: '#f59e0b',
  },
]

function symbolVars(bg: string, border: string, ring: string): CSSProperties {
  return {
    ['--sym-bg' as string]: bg,
    ['--sym-border' as string]: border,
    ['--sym-ring' as string]: ring,
  }
}

export function HomePage({ onNavigate, onNavigateHowItWorks }: HomePageProps) {
  const [activeStepIndex, setActiveStepIndex] = useState(0)
  const activeStep = CARE_JOURNEY_STEPS[activeStepIndex]

  return (
    <div id="home" style={{ width: '100%' }}>
      <Hero
        onNavigateHowItWorks={onNavigateHowItWorks}
        onNavigateAiHealth={() => onNavigate?.('ai-health')}
      />

      <FeatureBar onNavigate={onNavigate} />

      {/* Section 1: Minimal Visual 3-Step Workflow Overview */}
      <section
        id="services"
        aria-labelledby="home-story-heading"
        className="pa-home-section pa-home-section--soft"
        style={{ scrollMarginTop: '88px' }}
      >
        <div className="container">
          <div className="pa-section-header">
            <span className="pa-section-eyebrow">Live Workflow Overview</span>
            <h2 id="home-story-heading" className="pa-section-title">
              How PashuArogya Works in 3 Steps
            </h2>
            <p className="pa-section-subtitle">
              Tap each step — clear symbols and real scenes show how animal care moves cleanly from
              reporting to treatment.
            </p>
          </div>

          <div className="pa-story-split">
            <div className="pa-story-tabs" role="tablist" aria-label="Care workflow steps">
              {CARE_JOURNEY_STEPS.map((step, idx) => {
                const active = idx === activeStepIndex
                return (
                  <button
                    key={step.id}
                    type="button"
                    role="tab"
                    aria-selected={active}
                    className={`pa-story-tab ${active ? 'is-active' : ''}`}
                    onClick={() => setActiveStepIndex(idx)}
                  >
                    <span
                      className="pa-story-sym-box"
                      style={symbolVars(step.symBg, step.symBorder, step.symRing)}
                      aria-hidden="true"
                    >
                      <span className="pa-flow-symbol-ring" />
                      {step.showScanBeam && <span className="pa-flow-scan-beam" />}
                      <span className={`pa-story-emoji ${step.animClass}`}>{step.emoji}</span>
                    </span>

                    <div className="pa-story-tab-body">
                      <div className="pa-story-tab-top">
                        <span className="pa-story-step-pill">Step {step.stepNum}</span>
                        {active && <span className="pa-story-active-dot" aria-hidden="true" />}
                      </div>
                      <div className="pa-story-tab-title">{step.title}</div>
                      <p className="pa-story-tab-desc">{step.shortText}</p>
                    </div>
                  </button>
                )
              })}

              <div className="pa-story-footer-row">
                <a
                  href="#/how-it-works"
                  className="pa-story-full-link"
                  onClick={(e) => {
                    if (onNavigateHowItWorks) {
                      e.preventDefault()
                      onNavigateHowItWorks()
                    }
                  }}
                >
                  <span>Explore All 7 Visual Steps</span>
                  <span aria-hidden="true">→</span>
                </a>
              </div>
            </div>

            <div className="pa-story-stage" aria-live="polite">
              {CARE_JOURNEY_STEPS.map((step, idx) => {
                const active = idx === activeStepIndex
                return (
                  <div
                    key={step.id}
                    className={`pa-reel-slide ${active ? 'is-active' : ''}`}
                    aria-hidden={!active}
                  >
                    <img
                      src={step.imageUrl}
                      alt={step.alt}
                      className="pa-reel-img motion-zoom-right"
                    />
                  </div>
                )
              })}
              <div className="pa-story-stage-scrim" aria-hidden="true" />
              <div className="pa-story-stage-overlay">
                <div>
                  <span className="pa-story-stage-pill">{activeStep.badge}</span>
                  <div className="pa-story-stage-caption">{activeStep.caption}</div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Section 2: Welcoming Public Website Connected Ecosystem */}
      <section aria-labelledby="home-bento-heading" className="pa-home-section">
        <div className="container">
          <div className="pa-section-header">
            <span className="pa-section-eyebrow">Connected Ecosystem</span>
            <h2 id="home-bento-heading" className="pa-section-title">
              Who PashuArogya Connects
            </h2>
            <p className="pa-section-subtitle">
              One caring community linking animal owners, veterinary doctors, goshalas, and nearby
              medical stores.
            </p>
          </div>

          {/* Clean Animals & Pets Bar */}
          <div className="pa-eco-species-strip" aria-label="Animals supported">
            <span className="pa-eco-species-heading">Animals We Care For:</span>
            <div className="pa-eco-species-pills">
              {SUPPORTED_ANIMAL_SCOPE.map((item) => (
                <span key={item.label} className="pa-eco-species-pill">
                  <span aria-hidden="true">{item.emoji}</span>
                  <span>{item.label}</span>
                </span>
              ))}
            </div>
          </div>

          {/* Clean Aligned 4-Column Informational Stakeholder Cards */}
          <div className="pa-eco-cards-row">
            {ECOSYSTEM_CARDS.map((card) => (
              <article key={card.id} className="pa-eco-card">
                <div className="pa-eco-thumb-banner">
                  <img
                    src={card.imageUrl}
                    alt={card.alt}
                    className="pa-eco-img"
                    loading="lazy"
                  />
                </div>

                <div className="pa-eco-body">
                  <span className="pa-eco-eyebrow">{card.eyebrow}</span>
                  <h3 className="pa-eco-title">{card.title}</h3>
                  <ul className="pa-eco-point-list">
                    {card.points.map((pt) => (
                      <li key={pt} className="pa-eco-point-item">
                        <span className="pa-eco-point-check" aria-hidden="true">
                          ✓
                        </span>
                        <span>{pt}</span>
                      </li>
                    ))}
                  </ul>
                </div>
              </article>
            ))}
          </div>
        </div>
      </section>

      {/* Section 3: Enhanced Usability & Clinical Boundaries Symbol Cards */}
      <section
        aria-labelledby="home-pillars-heading"
        className="home-overview-section"
      >
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="home-pillars-head">
            <span className="pa-section-eyebrow">Trust &amp; Clinical Rules</span>
            <h2
              id="home-pillars-heading"
              className="pa-section-title"
              style={{ marginBottom: '0.4rem' }}
            >
              Built on Rural Usability &amp; Clinical Boundaries
            </h2>
            <p className="pa-section-subtitle">
              Clear rules keeping every health check simple, safe, and verified by real doctors.
            </p>
          </div>

          <div className="pa-boundary-grid">
            {PLATFORM_PILLARS.map((pillar) => (
              <div key={pillar.id} className="pa-boundary-card">
                <div className="pa-boundary-card-top">
                  <span
                    className="pa-boundary-sym"
                    style={symbolVars(pillar.symBg, pillar.symBorder, pillar.symRing)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <span className={`pa-story-emoji ${pillar.animClass}`}>{pillar.emoji}</span>
                  </span>
                  <span className="pa-story-step-pill">{pillar.number}</span>
                </div>

                <h3 className="pa-boundary-title">{pillar.title}</h3>
                <p className="pa-boundary-desc">{pillar.description}</p>
                <span className="pa-boundary-pill">{pillar.badgeText}</span>
              </div>
            ))}
          </div>
        </div>
      </section>
    </div>
  )
}
