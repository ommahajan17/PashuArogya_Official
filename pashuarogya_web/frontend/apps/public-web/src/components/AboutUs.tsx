import type { CSSProperties } from 'react'
import { useState } from 'react'
import { AmbientPageHero } from './AmbientPageHero'
import {
  AboutEcosystemCircleIcon,
  AboutImpactCircleIcon,
  AboutMissionSymbol,
  AboutVisionCircleIcon,
  AboutVisionSymbol,
  type AboutSymbolComponent,
} from './icons/AboutSymbols'
import {
  FarmerSymbol,
  GoshalaShelterSymbol,
  PharmacyStoreSymbol,
  VetDoctorSymbol,
  type ConnectedUserIconComponent,
} from './icons/ConnectedUserSymbols'
import {
  ChallengeDistanceSymbol,
  ChallengeLateSignSymbol,
  ChallengeLostCardSymbol,
  ChallengeNoStockSymbol,
  type FarmerSymbolComponent,
} from './icons/ForFarmersSymbols'

interface AboutUsProps {
  onNavigateHome: (sectionId?: string) => void
  onNavigateHowItWorks?: () => void
}

interface IntroPillar {
  id: string
  title: string
  desc: string
  Icon: AboutSymbolComponent
}

interface MissionVisionCard {
  id: string
  eyebrow: string
  title: string
  summary: string
  accentBg: string
  accentBorder: string
  bullets: readonly string[]
  footerChip: string
  Symbol: AboutSymbolComponent
}

interface ChallengeItem {
  id: string
  num: string
  tag: string
  title: string
  desc: string
  accentBg: string
  accentBorder: string
  Symbol: FarmerSymbolComponent
}

interface ApproachCard {
  id: string
  num: string
  tag: string
  emoji: string
  title: string
  desc: string
  imageUrl: string
  alt: string
}

interface ServeRoleCard {
  id: string
  step: string
  role: string
  platform: string
  badgeEmoji: string
  desc: string
  chip: string
  accentBg: string
  accentBorder: string
  Symbol: ConnectedUserIconComponent
}

function symbolVars(item: { accentBg: string; accentBorder: string }): CSSProperties {
  return {
    '--sym-bg': item.accentBg,
    '--sym-border': item.accentBorder,
  } as CSSProperties
}

/* --- Section 2: "About PashuArogya" Split Intro Pillars (Zero Mission/Vision Repetition) --- */
const ABOUT_PILLARS: readonly IntroPillar[] = [
  {
    id: 'focus',
    title: 'Preventive Care First',
    desc: 'Helps every rural household spot symptoms early and maintain digital cattle vaccine cards.',
    Icon: AboutVisionCircleIcon,
  },
  {
    id: 'impact',
    title: 'Our Impact',
    desc: 'Cuts treatment delays by pairing early photo triage with verified doctor visits and store stock.',
    Icon: AboutImpactCircleIcon,
  },
  {
    id: 'pashuarogya',
    title: 'Our PashuArogya',
    desc: 'Unites rural owners, licensed veterinarians, goshalas, and medical stores cleanly on one platform.',
    Icon: AboutEcosystemCircleIcon,
  },
]

/* Showcase preview numbers matching user-requested layout (annotated in footer bar pending live backend counts) */
const SHOWCASE_ECOSYSTEM_STATS = [
  { count: '25K+', emoji: '🌾', label: 'Farmers', sub: 'Mobile Triage & Cards' },
  { count: '500+', emoji: '🏠', label: 'Goshalas', sub: 'Sanctuary Herd Care' },
  { count: '1K+', emoji: '🩺', label: 'Veterinarians', sub: 'Clinical Handoff & Rx' },
  { count: '250+', emoji: '💊', label: 'Pharmacies', sub: 'Verified Stock Status' },
] as const

/* --- Section 3: Our Mission & Our Vision (Shown Once on the Entire Page) --- */
const MISSION_VISION_CARDS: readonly MissionVisionCard[] = [
  {
    id: 'mission',
    eyebrow: 'Our Purpose',
    title: 'Our Mission',
    summary:
      'Make preventive animal care easy and reachable for rural farmers through early checks, doctor handoff, and stock clarity.',
    accentBg: '#ECFDF5',
    accentBorder: '#A7F3D0',
    bullets: [
      'Early AI observation support from photos & voice',
      'Direct clinical handoff to licensed veterinarians',
      'Local pharmacy stock checks before traveling',
    ],
    footerChip: 'Healthier Animals • Stronger Farmers',
    Symbol: AboutMissionSymbol,
  },
  {
    id: 'vision',
    eyebrow: 'Future Horizon',
    title: 'Our Vision',
    summary:
      'Build a connected rural healthcare network where every farm animal carries a digital Health Passport and receives timely care.',
    accentBg: '#F0F9FF',
    accentBorder: '#BAE6FD',
    bullets: [
      'Lifetime digital vaccine & treatment cards per animal',
      'Doctor-verified village alerts that stop spread early',
      'Connected care across farms, vets, shelters & shops',
    ],
    footerChip: 'Preventive Care • Connected Villages',
    Symbol: AboutVisionSymbol,
  },
]

/* --- Section 4: Valid Animal Health Challenges --- */
const ABOUT_CHALLENGES: readonly ChallengeItem[] = [
  {
    id: 'distance',
    num: '01',
    tag: 'Clinic Distance',
    title: 'Far Veterinary Clinics',
    desc: 'Rural livestock owners often live kilometers from clinics, delaying fast veterinary help.',
    accentBg: '#FFF1F2',
    accentBorder: '#FECDD3',
    Symbol: ChallengeDistanceSymbol,
  },
  {
    id: 'delayed',
    num: '02',
    tag: 'Early Warning',
    title: 'Missed Early Signs',
    desc: 'Mild appetite loss, fever, or coat changes get overlooked until sickness worsens.',
    accentBg: '#FFFBEB',
    accentBorder: '#FDE68A',
    Symbol: ChallengeLateSignSymbol,
  },
  {
    id: 'records',
    num: '03',
    tag: 'Paper Loss',
    title: 'Lost Vaccine Slips',
    desc: 'Paper cards tear or go missing, leaving vets without past dose or illness history.',
    accentBg: '#F5F3FF',
    accentBorder: '#DDD6FE',
    Symbol: ChallengeLostCardSymbol,
  },
  {
    id: 'pharmacy',
    num: '04',
    tag: 'Stock Gaps',
    title: 'Wasted Store Trips',
    desc: 'Farmers walk or travel miles to town only to find prescribed medicines out of stock.',
    accentBg: '#FFF7ED',
    accentBorder: '#FED7AA',
    Symbol: ChallengeNoStockSymbol,
  },
]

/* --- Section 5: Technology & Clinical Integrity (4 Matched Photos + Minimal Theory) --- */
const APPROACH_CARDS: readonly ApproachCard[] = [
  {
    id: 'ai-support',
    num: '01',
    tag: 'Preliminary Check',
    emoji: '🤖',
    title: 'AI Observation Support',
    desc: 'Snap a cow photo or speak signs for fast early risk guidance.',
    imageUrl: '/images/showcase/ai-symptom-scan.jpg',
    alt: 'Rural farmer scanning cow inside mobile smartphone AI viewfinder',
  },
  {
    id: 'preventive-care',
    num: '02',
    tag: 'Herd Wellness',
    emoji: '💉',
    title: 'Preventive Care Schedules',
    desc: 'Automatic vaccine dates, deworming reminders, and seasonal nutrition tips.',
    imageUrl: '/images/showcase/community-digital-herd.jpg',
    alt: 'Ear-tagged indigenous cattle and buffalo calf eating fresh green fodder in clean shed',
  },
  {
    id: 'vet-handoff',
    num: '03',
    tag: 'Doctor Review',
    emoji: '🩺',
    title: 'Certified Vet Handoff',
    desc: 'Clear symptom photos and animal history go straight to licensed doctors.',
    imageUrl: '/images/showcase/ai-vet-triage-screen.jpg',
    alt: 'Veterinarian reviewing digital triage tablet beside dairy cow',
  },
  {
    id: 'community-alerts',
    num: '04',
    tag: 'Village Protection',
    emoji: '🔔',
    title: 'Vet-Verified Area Notices',
    desc: 'Doctors verify area patterns before nearby cattle owners receive alerts.',
    imageUrl: '/images/showcase/community-local-advisory.jpg',
    alt: 'Rural dairy farmers reviewing community livestock alert outdoors together',
  },
]

/* --- Section 6: Who We Serve --- */
const SERVE_ROLES: readonly ServeRoleCard[] = [
  {
    id: 'farmers',
    step: '01',
    role: 'Rural Farmers',
    platform: 'Mobile App',
    badgeEmoji: '🌾',
    desc: 'Early photo checkups, digital cattle cards, vet booking, and nearby medicine stock.',
    chip: 'Everyday Herd Care',
    accentBg: '#ECFDF5',
    accentBorder: '#A7F3D0',
    Symbol: FarmerSymbol,
  },
  {
    id: 'veterinarians',
    step: '02',
    role: 'Veterinarians',
    platform: 'Mobile App',
    badgeEmoji: '🩺',
    desc: 'Pre-triaged symptom histories, vaccine records, appointments, and clinical prescriptions.',
    chip: 'Full Clinical Authority',
    accentBg: '#EFF6FF',
    accentBorder: '#BFDBFE',
    Symbol: VetDoctorSymbol,
  },
  {
    id: 'goshalas',
    step: '03',
    role: 'Goshalas & Shelters',
    platform: 'Mobile App',
    badgeEmoji: '🏠',
    desc: 'Rescue intake dossiers, resident herd cards, vaccine camps, and safe transfers.',
    chip: 'Sanctuary Herd Welfare',
    accentBg: '#FFFBEB',
    accentBorder: '#FDE68A',
    Symbol: GoshalaShelterSymbol,
  },
  {
    id: 'pharmacies',
    step: '04',
    role: 'Veterinary Pharmacies',
    platform: 'Web App',
    badgeEmoji: '💊',
    desc: 'Verified medical store profiles and transparent stock availability updates.',
    chip: 'Verified Stock Visibility',
    accentBg: '#F0FDFA',
    accentBorder: '#99F6E4',
    Symbol: PharmacyStoreSymbol,
  },
]

export function AboutUs(_props: AboutUsProps) {
  const [heroFocus, setHeroFocus] = useState<'trust' | 'triage' | 'records'>('trust')
  const [activePillarId, setActivePillarId] = useState<string>(ABOUT_PILLARS[0].id)
  const [activeApproachId, setActiveApproachId] = useState<string>(APPROACH_CARDS[0].id)
  const [activeRoleIdx, setActiveRoleIdx] = useState<number>(0)

  const heroInteractiveBar = (
    <div className="pa-farmer-hero-interactive">
      <div style={{ display: 'flex', flexWrap: 'wrap', gap: '0.5rem' }}>
        {[
          { id: 'trust' as const, label: '🤝 Clinician & Farmer Trust' },
          { id: 'triage' as const, label: '📸 Early AI Check' },
          { id: 'records' as const, label: '🪪 Digital Herd Cards' },
        ].map((item) => {
          const active = heroFocus === item.id
          return (
            <button
              key={item.id}
              type="button"
              aria-pressed={active}
              className={`pa-farmer-hero-chip ${active ? 'is-active' : ''}`}
              onClick={() => setHeroFocus(item.id)}
            >
              {item.label}
            </button>
          )
        })}
      </div>

      <div className="pa-hero-spotlight-card">
        <span className="pa-hero-spotlight-dot" aria-hidden="true" />
        <span>
          {heroFocus === 'trust' &&
            'Licensed veterinary doctors guide diagnoses and prescriptions while keeping farmers informed at every step.'}
          {heroFocus === 'triage' &&
            'Capture clear photos or speak livestock symptoms from the shed before deciding on a clinic visit.'}
          {heroFocus === 'records' &&
            'Every cow, buffalo, goat, or sanctuary rescue maintains organized digital vaccine and treatment dates.'}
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
      {/* 1. Ambient Hero (Clinical & Farmer Trust Focused — No Duplicate Mission/Vision) */}
      <AmbientPageHero
        pageKey="about"
        customBadge="About PashuArogya"
        customTitle={
          <>
            About PashuArogya
            <br />
            Preventive Rural Animal Care
          </>
        }
        customSubtitle="Connecting livestock farmers, verified veterinarians, goshalas, and pharmacies through early AI guidance, digital health cards, and preventive village care."
        extraContent={heroInteractiveBar}
      />

      {/* 2. "About PashuArogya" Split Card + Farmer with Cow Photo + Counts Above Symbols */}
      <section aria-labelledby="about-pashuarogya-intro" className="pa-about-intro-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="pa-about-feature-card">
            <div className="pa-about-split-grid">
              {/* Left Copy & 3 Distinct Foundation Highlights */}
              <div>
                <span className="pa-section-eyebrow">Connected Livestock Platform</span>
                <h2 id="about-pashuarogya-intro" className="pa-about-intro-title">
                  About PashuArogya
                </h2>
                <p className="pa-about-intro-sub">
                  Simple, accessible, and preventive rural animal healthcare built on early AI cues and
                  trusted veterinary guidance.
                </p>

                <div className="pa-about-pillars">
                  {ABOUT_PILLARS.map((pillar) => {
                    const isSelected = pillar.id === activePillarId
                    const PillarIcon = pillar.Icon
                    return (
                      <button
                        key={pillar.id}
                        type="button"
                        aria-pressed={isSelected}
                        className={`pa-about-pillar-row ${isSelected ? 'is-active' : ''}`}
                        onMouseEnter={() => setActivePillarId(pillar.id)}
                        onClick={() => setActivePillarId(pillar.id)}
                      >
                        <span className="pa-about-pillar-icon" aria-hidden="true">
                          <PillarIcon />
                        </span>
                        <div>
                          <h3 className="pa-about-pillar-title">{pillar.title}</h3>
                          <p className="pa-about-pillar-desc">{pillar.desc}</p>
                        </div>
                      </button>
                    )
                  })}
                </div>
              </div>

              {/* Right Farmer & Cow Image */}
              <div className="pa-about-farmer-photo">
                <img
                  src="/images/showcase/hero-dairy-pasture.jpg"
                  alt="Smiling Indian dairy farmer standing proudly beside a healthy brown Gir cow on lush green pasture"
                  loading="lazy"
                />
                <div className="pa-about-photo-caption">
                  <span>🐄 Rural Farmers &amp; Livestock Care</span>
                  <span style={{ color: '#A7F3D0' }}>Preventive First</span>
                </div>
              </div>
            </div>

            {/* Requested 4 Counts Above Symbols (Farmers, Goshalas, Veterinarians, Pharmacies) */}
            <div className="pa-about-scope-bar">
              {SHOWCASE_ECOSYSTEM_STATS.map((item) => (
                <div key={item.label} className="pa-about-scope-cell">
                  <span className="pa-about-scope-num">{item.count}</span>
                  <span className="pa-about-scope-sym-row">
                    <span style={{ fontSize: '1.15rem', lineHeight: 1 }} aria-hidden="true">
                      {item.emoji}
                    </span>
                    <span className="pa-about-scope-label">{item.label}</span>
                  </span>
                  <span className="pa-about-scope-sub">{item.sub}</span>
                </div>
              ))}
            </div>

            <div className="pa-about-preview-strip">
              Sample target metrics shown for layout preview — live platform totals sync once public backend stats connect.
            </div>
          </div>
        </div>
      </section>

      {/* 3. Our Mission & Our Vision (Shown Once Only on This Page) */}
      <section aria-label="Mission and Vision" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '620px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Purpose &amp; Direction</span>
            <h2
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.55rem',
              }}
            >
              Our Mission &amp; Our Vision
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Built around preventive herd protection and clinical integrity.
            </p>
          </div>

          <div className="pa-protect-grid">
            {MISSION_VISION_CARDS.map((card) => {
              const CardSymbol = card.Symbol
              return (
                <article key={card.id} className="pa-protect-card is-active">
                  <div className="pa-protect-card-head">
                    <div
                      className="pa-protect-symbol-stage"
                      style={symbolVars(card)}
                      aria-hidden="true"
                    >
                      <span className="pa-flow-symbol-ring" />
                      <CardSymbol />
                    </div>
                    <div className="pa-protect-head-text">
                      <span className="pa-protect-eyebrow">{card.eyebrow}</span>
                      <h3 className="pa-protect-title">{card.title}</h3>
                      <p className="pa-protect-subtitle">{card.summary}</p>
                    </div>
                  </div>

                  <ul className="pa-protect-list">
                    {card.bullets.map((point) => (
                      <li key={point} className="pa-protect-list-row">
                        <span className="pa-protect-row-check" aria-hidden="true">
                          ✓
                        </span>
                        <span className="pa-protect-row-title">{point}</span>
                      </li>
                    ))}
                  </ul>

                  <div className="pa-protect-footer">
                    <span className="pa-protect-footer-dot" aria-hidden="true" />
                    <span>{card.footerChip}</span>
                  </div>
                </article>
              )
            })}
          </div>
        </div>
      </section>

      {/* 4. Challenges We Address */}
      <section aria-labelledby="problem-heading" className="pa-challenge-sym-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '620px', margin: '0 auto 2.5rem' }}>
            <span className="pa-challenge-eyebrow">Rural Healthcare Realities</span>
            <h2
              id="problem-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.55rem',
              }}
            >
              Challenges We Address
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Four everyday rural barriers causing delayed care and avoidable herd stress.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {ABOUT_CHALLENGES.map((item) => {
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

      {/* 5. Technology & Clinical Integrity (4 Matched Photo Cards, Minimal Theory) */}
      <section aria-labelledby="approach-heading" className="pa-ai-benefits-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="pa-ai-benefits-frame">
            <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
              <span className="pa-ai-benefits-eyebrow">Technology &amp; Clinical Integrity</span>
              <h2 id="approach-heading" className="pa-ai-benefits-heading">
                Our Complete Preventive Approach
              </h2>
              <p className="pa-ai-benefits-subtitle">
                Connecting early mobile observations cleanly with licensed vets and local stores.
              </p>
            </div>

            <div className="pa-ai-benefits-grid">
              {APPROACH_CARDS.map((card) => {
                const active = activeApproachId === card.id
                return (
                  <button
                    key={card.id}
                    type="button"
                    aria-pressed={active}
                    className={`pa-farmer-vet-card ${active ? 'is-active' : ''}`}
                    onMouseEnter={() => setActiveApproachId(card.id)}
                    onClick={() => setActiveApproachId(card.id)}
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

            <div className="pa-ai-emergency-strip" style={{ marginTop: '1.75rem' }}>
              <div className="pa-ai-emergency-head">
                <span className="pa-ai-emergency-bang" aria-hidden="true">
                  i
                </span>
                <div>
                  <div className="pa-ai-emergency-title">Clinically Responsible AI Boundary</div>
                  <div className="pa-ai-emergency-sub">
                    AI offers preliminary guidance only — licensed veterinarians handle diagnoses and prescriptions.
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 6. Who We Serve */}
      <section aria-labelledby="audience-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '620px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Our Stakeholders</span>
            <h2
              id="audience-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.55rem',
              }}
            >
              Who We Serve
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Mobile and web experiences designed for every participant in rural care.
            </p>
          </div>

          <div className="pa-connected-users-grid">
            {SERVE_ROLES.map((item, idx) => {
              const active = idx === activeRoleIdx
              const RoleSymbol = item.Symbol
              return (
                <button
                  key={item.id}
                  type="button"
                  aria-pressed={active}
                  className={`pa-user-card ${active ? 'is-active' : ''}`}
                  onMouseEnter={() => setActiveRoleIdx(idx)}
                  onClick={() => setActiveRoleIdx(idx)}
                >
                  <div className="pa-user-card-top">
                    <span className="pa-user-step-pill">{item.step}</span>
                    <span className="pa-user-platform-pill">{item.platform}</span>
                  </div>

                  <div
                    className="pa-user-symbol-stage"
                    style={symbolVars(item)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <RoleSymbol />
                    <span className="pa-user-corner-badge">{item.badgeEmoji}</span>
                  </div>

                  <h3 className="pa-user-card-title">{item.role}</h3>
                  <p className="pa-user-card-desc">{item.desc}</p>
                  <span className="pa-user-card-chip">
                    <span aria-hidden="true">✓</span>
                    <span>{item.chip}</span>
                  </span>
                </button>
              )
            })}
          </div>
        </div>
      </section>
    </article>
  )
}
