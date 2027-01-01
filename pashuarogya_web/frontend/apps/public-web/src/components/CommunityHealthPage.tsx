import type { CSSProperties } from 'react'
import { useState } from 'react'
import { AmbientPageHero } from './AmbientPageHero'
import {
  CommDairyRiskSymbol,
  CommDelayedAlertSymbol,
  CommSharedPastureSymbol,
  CommZoonoticSymbol,
  PrevDigitalRecordsSymbol,
  PrevHerdNutritionSymbol,
  PrevHerdVaccineSymbol,
  PrevParasiteControlSymbol,
  PrevSafeMilkSymbol,
  PrevShedBiosecuritySymbol,
  RoadmapCampSymbol,
  RoadmapLearnSymbol,
  RoadmapPassportSymbol,
  RoadmapReportSymbol,
  type CommunitySymbolComponent,
} from './icons/CommunityHealthSymbols'

interface CommunityHealthPageProps {
  onNavigateHome: (sectionId?: string) => void
  onNavigateHowItWorks: () => void
  onNavigateAiHealth: () => void
  onNavigateForFarmers: () => void
  onNavigateForVeterinarians: () => void
  onNavigateForGoshalas: () => void
  onNavigateForPharmacies: () => void
  onNavigateAbout: () => void
}

interface MatterCard {
  id: string
  num: string
  tag: string
  title: string
  desc: string
  accentBg: string
  accentBorder: string
  Symbol: CommunitySymbolComponent
}

interface PreventiveHighlight {
  id: string
  tag: string
  title: string
  highlight: string
  accentBg: string
  accentBorder: string
  Symbol: CommunitySymbolComponent
}

interface CollabCard {
  id: string
  num: string
  tag: string
  emoji: string
  title: string
  desc: string
  imageUrl: string
  alt: string
}

interface RoadmapStep {
  id: string
  stepNum: string
  badge: string
  title: string
  shortText: string
  actionHint: string
  resultText: string
  accentBg: string
  accentBorder: string
  Symbol: CommunitySymbolComponent
}

interface FaqItem {
  id: string
  category: 'rules' | 'privacy' | 'biosecurity'
  categoryLabel: string
  emoji: string
  accentBg: string
  accentBorder: string
  accentText: string
  question: string
  answer: string
  keyPoint: string
}

function symbolVars(item: { accentBg: string; accentBorder: string }): CSSProperties {
  return {
    '--sym-bg': item.accentBg,
    '--sym-border': item.accentBorder,
  } as CSSProperties
}

/* --- Section 2: Why Community Animal Health Matters (Concise) --- */
const COMMUNITY_MATTERS_CARDS: readonly MatterCard[] = [
  {
    id: 'pastures',
    num: '01',
    tag: '🌿 Grazing',
    title: 'Shared Pastures & Water',
    desc: 'Cattle graze and drink together, so germs pass herd to herd quickly.',
    accentBg: '#FFF1F2',
    accentBorder: '#FECDD3',
    Symbol: CommSharedPastureSymbol,
  },
  {
    id: 'income',
    num: '02',
    tag: '🥛 Livelihood',
    title: 'Daily Milk Income Risk',
    desc: 'Sick cows lose milk output quickly, straining rural household earnings.',
    accentBg: '#FFFBEB',
    accentBorder: '#FDE68A',
    Symbol: CommDairyRiskSymbol,
  },
  {
    id: 'zoonotic',
    num: '03',
    tag: '👨‍👩‍👧 Family',
    title: 'Animal & Family Safety',
    desc: 'Healthy cows keep families, handlers, and village milk safe.',
    accentBg: '#F5F3FF',
    accentBorder: '#DDD6FE',
    Symbol: CommZoonoticSymbol,
  },
  {
    id: 'delayed',
    num: '04',
    tag: '🔔 Early News',
    title: 'No Timely Village News',
    desc: 'Farmers need early alerts before sickness spreads to nearby sheds.',
    accentBg: '#FFF7ED',
    accentBorder: '#FED7AA',
    Symbol: CommDelayedAlertSymbol,
  },
]

/* --- Section 3: Preventive Care Awareness (Highlights Only — Zero Paragraphs) --- */
const PREVENTIVE_HIGHLIGHTS: readonly PreventiveHighlight[] = [
  {
    id: 'vaccine-drives',
    tag: '💉 Immunization',
    title: 'Herd Vaccine Camps',
    highlight: 'FMD & HS shots on time',
    accentBg: '#ECFDF5',
    accentBorder: '#A7F3D0',
    Symbol: PrevHerdVaccineSymbol,
  },
  {
    id: 'monsoon-deworm',
    tag: '🌧️ Monsoon Care',
    title: 'Parasite & Deworming',
    highlight: 'Deworm before wet season',
    accentBg: '#F0F9FF',
    accentBorder: '#BAE6FD',
    Symbol: PrevParasiteControlSymbol,
  },
  {
    id: 'shed-biosecurity',
    tag: '🧼 Shed Safety',
    title: 'Clean Shed & Isolation',
    highlight: 'Separate sick cattle fast',
    accentBg: '#F0FDF4',
    accentBorder: '#BBF7D0',
    Symbol: PrevShedBiosecuritySymbol,
  },
  {
    id: 'nutrition-water',
    tag: '🌾 Nutrition',
    title: 'Minerals & Clean Water',
    highlight: 'Clean troughs & balanced feed',
    accentBg: '#FFFBEB',
    accentBorder: '#FDE68A',
    Symbol: PrevHerdNutritionSymbol,
  },
  {
    id: 'safe-milk',
    tag: '🥛 Dairy Hygiene',
    title: 'Safe Milking Habits',
    highlight: 'Wash hands & clean pails',
    accentBg: '#EEF2FF',
    accentBorder: '#C7D2FE',
    Symbol: PrevSafeMilkSymbol,
  },
  {
    id: 'village-passports',
    tag: '🪪 Digital Card',
    title: 'Updated Herd Passports',
    highlight: 'Save all vaccine dates on mobile',
    accentBg: '#F0FDFA',
    accentBorder: '#99F6E4',
    Symbol: PrevDigitalRecordsSymbol,
  },
]

/* --- Section 4: Veterinary & Goshala Collaboration (Simple & Photo-Led) --- */
const COLLAB_CARDS: readonly CollabCard[] = [
  {
    id: 'vet-verify',
    num: '01',
    tag: '🩺 Vet Checks First',
    emoji: '🩺',
    title: 'Doctors Check Before Alerts',
    desc: 'A qualified local vet reviews reported signs before any village alert is shared.',
    imageUrl: '/images/showcase/community-village-camp.jpg',
    alt: 'Village veterinarian consulting calmly with dairy farmers beside cattle',
  },
  {
    id: 'goshala-safe',
    num: '02',
    tag: '🏠 Shelter Care',
    emoji: '🏠',
    title: 'Goshalas Keep New Cows Separate',
    desc: 'Shelters keep newly arrived cows in a separate yard first so illness cannot spread.',
    imageUrl: '/images/showcase/community-digital-herd.jpg',
    alt: 'Healthy cows with ear tags resting cleanly inside sheltered yard',
  },
  {
    id: 'village-camps',
    num: '03',
    tag: '💉 Village Drives',
    emoji: '💉',
    title: 'Quick Village Vaccine Camps',
    desc: 'Doctors and caretakers visit villages together to vaccinate cows early.',
    imageUrl: '/images/showcase/community-local-advisory.jpg',
    alt: 'Rural farmers viewing mobile community notice together under shade tree',
  },
]

/* --- Section 5: Confirmed Roadmap — How to Participate (Simple 4 Steps) --- */
const ROADMAP_STEPS: readonly RoadmapStep[] = [
  {
    id: 'learn',
    stepNum: 'Step 01',
    badge: '🧼 Hygiene',
    title: 'Follow Clean Habits',
    shortText: 'Keep sheds clean and fresh water ready daily.',
    actionHint: 'Follow simple daily shed & feed tips',
    resultText: 'Stronger herd immunity',
    accentBg: '#ECFDF5',
    accentBorder: '#A7F3D0',
    Symbol: RoadmapLearnSymbol,
  },
  {
    id: 'passports',
    stepNum: 'Step 02',
    badge: '🪪 Records',
    title: 'Save Vaccine Dates',
    shortText: 'Keep your cattle vaccine dates ready in the app.',
    actionHint: 'Add cattle tag & vaccine dates',
    resultText: 'Never miss due booster shots',
    accentBg: '#F0FDFA',
    accentBorder: '#99F6E4',
    Symbol: RoadmapPassportSymbol,
  },
  {
    id: 'report',
    stepNum: 'Step 03',
    badge: '📸 Early Check',
    title: 'Report Early Signs',
    shortText: 'Share a quick photo if a cow stops eating.',
    actionHint: 'Snap symptom photo in mobile app',
    resultText: 'Fast help from nearby doctors',
    accentBg: '#FFFBEB',
    accentBorder: '#FDE68A',
    Symbol: RoadmapReportSymbol,
  },
  {
    id: 'camps',
    stepNum: 'Step 04',
    badge: '💉 Protect',
    title: 'Join Vaccine Camps',
    shortText: 'Bring cattle to local vet immunization drives.',
    actionHint: 'Attend village vaccination camp',
    resultText: 'Whole village herd stays safe',
    accentBg: '#EEF2FF',
    accentBorder: '#C7D2FE',
    Symbol: RoadmapCampSymbol,
  },
]

/* --- Section 6: Clarity & Public Safety FAQ --- */
const COMMUNITY_FAQS: readonly FaqItem[] = [
  {
    id: 'faq-live-alerts',
    category: 'rules',
    categoryLabel: 'Alert System Rules',
    emoji: '📡',
    accentBg: '#ECFDF5',
    accentBorder: '#A7F3D0',
    accentText: '#15803D',
    question: 'Are live community outbreak alerts broadcasting on this website right now?',
    answer:
      'No. PashuArogya never shows simulated or fake live outbreak alerts. Verified village alerts run inside companion mobile apps once human review workflows activate.',
    keyPoint: 'Zero fake outbreak numbers — verified alerts run safely via mobile workflows.',
  },
  {
    id: 'faq-possible-cluster',
    category: 'rules',
    categoryLabel: 'Verification Gate',
    emoji: '🩺',
    accentBg: '#EFF6FF',
    accentBorder: '#BFDBFE',
    accentText: '#1D4ED8',
    question: 'Does AI declare confirmed disease outbreaks automatically?',
    answer:
      'Never. Automated pattern checks can only flag a "Possible Cluster" internally. Licensed veterinarians and administrators must review and confirm it first.',
    keyPoint: 'AI flags Possible Clusters only — doctors confirm real threats.',
  },
  {
    id: 'faq-privacy',
    category: 'privacy',
    categoryLabel: 'Privacy Shield',
    emoji: '🔒',
    accentBg: '#EEF2FF',
    accentBorder: '#C7D2FE',
    accentText: '#4338CA',
    question: 'Is farmer privacy protected when community health patterns are checked?',
    answer:
      'Yes. Community trends are grouped strictly at broad block or tehsil levels. Individual farmer names, phone numbers, and exact farm locations are never shared publicly.',
    keyPoint: 'Block-level grouping hides farmer names and home locations.',
  },
  {
    id: 'faq-public-posts',
    category: 'privacy',
    categoryLabel: 'Anti-Rumor Rule',
    emoji: '🛡️',
    accentBg: '#FFFBEB',
    accentBorder: '#FDE68A',
    accentText: '#B45309',
    question: 'Can individual users publish public outbreak warnings?',
    answer:
      'No. Farmers submit animal observations privately in the app to prevent village rumors or panic. Only verified vet and admin reviews issue village notices.',
    keyPoint: 'Verified vet-and-admin workflows prevent village rumors.',
  },
  {
    id: 'faq-biosecurity',
    category: 'biosecurity',
    categoryLabel: 'Village Protection',
    emoji: '🌾',
    accentBg: '#F0FDFA',
    accentBorder: '#99F6E4',
    accentText: '#0F766E',
    question: 'How do verified advisories help neighboring sheds quickly?',
    answer:
      'Farmers get simple reminders to inspect cattle early, clean sheds, keep young calves apart, and join local booster vaccine drives.',
    keyPoint: 'Simple hygiene, separation, and booster shots stop spread.',
  },
  {
    id: 'faq-govt',
    category: 'biosecurity',
    categoryLabel: 'Public Support',
    emoji: '🏛️',
    accentBg: '#FFF1F2',
    accentBorder: '#FECDD3',
    accentText: '#BE123C',
    question: 'Does PashuArogya replace government animal husbandry departments?',
    answer:
      'No. PashuArogya supports farmers, shelters, and veterinarians as a digital helper alongside official state animal husbandry departments.',
    keyPoint: 'Supports official veterinary and state animal health departments.',
  },
]

export function CommunityHealthPage(_props: CommunityHealthPageProps) {
  const [heroFocus, setHeroFocus] = useState<'privacy' | 'verified' | 'biosecurity'>('privacy')
  const [activeCollabId, setActiveCollabId] = useState<string>(COLLAB_CARDS[0].id)
  const [activeRoadmapIdx, setActiveRoadmapIdx] = useState<number>(0)
  const [faqCategory, setFaqCategory] = useState<'all' | 'rules' | 'privacy' | 'biosecurity'>('all')
  const [activeFaqId, setActiveFaqId] = useState<string>(COMMUNITY_FAQS[0].id)

  const activeRoadmapStep = ROADMAP_STEPS[activeRoadmapIdx] ?? ROADMAP_STEPS[0]

  const visibleFaqs = COMMUNITY_FAQS.filter((faq) =>
    faqCategory === 'all' ? true : faq.category === faqCategory,
  )
  const selectedFaq = visibleFaqs.find((faq) => faq.id === activeFaqId) ?? visibleFaqs[0]
  const selectedFaqIndex = Math.max(
    0,
    visibleFaqs.findIndex((faq) => faq.id === selectedFaq.id),
  )

  const heroInteractiveBar = (
    <div className="pa-farmer-hero-interactive">
      <div style={{ display: 'flex', flexWrap: 'wrap', gap: '0.5rem' }}>
        {[
          { id: 'privacy' as const, label: '🔒 Privacy Safe' },
          { id: 'verified' as const, label: '🩺 Vet Checked' },
          { id: 'biosecurity' as const, label: '💉 Village Camps' },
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
          {heroFocus === 'privacy' &&
            'Village alerts never show your name, phone number, or home farm location.'}
          {heroFocus === 'verified' &&
            'Only licensed veterinarians confirm local health notices before alerts go out.'}
          {heroFocus === 'biosecurity' &&
            'Timely reminders help neighbors vaccinate and protect village herds together.'}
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
      {/* 1. Simple Community Health Hero */}
      <AmbientPageHero
        pageKey="community-health"
        customBadge="Village Herd Safety"
        customTitle={
          <>
            Healthier Animals,
            <br />
            Stronger Communities
          </>
        }
        customSubtitle="Early illness checks, village vaccine camps, and doctor-verified alerts that protect every shed together."
        extraContent={heroInteractiveBar}
      />

      {/* 2. Why Community Animal Health Matters (Concise 4 Symbol Cards) */}
      <section aria-labelledby="why-community-matters-heading" className="pa-challenge-sym-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '620px', margin: '0 auto 2.5rem' }}>
            <span className="pa-challenge-eyebrow">Shared Village Reality</span>
            <h2
              id="why-community-matters-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.55rem',
              }}
            >
              Why Community Animal Health Matters
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              When cattle share pastures and water, protecting one herd protects the whole village.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {COMMUNITY_MATTERS_CARDS.map((item) => {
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

      {/* 3. Preventive Care Awareness (Highlighted Points Only — Zero Paragraph Clutter) */}
      <section aria-labelledby="preventive-awareness-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '620px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Simple Daily Habits</span>
            <h2
              id="preventive-awareness-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.55rem',
              }}
            >
              Preventive Care Awareness
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Six simple habits that stop sickness early.
            </p>
          </div>

          <div className="pa-ai-cap-grid">
            {PREVENTIVE_HIGHLIGHTS.map((card) => {
              const FeatureSymbol = card.Symbol
              return (
                <article key={card.id} className="pa-comm-highlight-card">
                  <div
                    className="pa-ai-cap-sym"
                    style={symbolVars(card)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <FeatureSymbol />
                  </div>

                  <div className="pa-farmer-help-body">
                    <span className="pa-eco-eyebrow">{card.tag}</span>
                    <h3 className="pa-ai-cap-title">{card.title}</h3>
                    <span className="pa-comm-highlight-pill">
                      <span aria-hidden="true">✓</span>
                      <span>{card.highlight}</span>
                    </span>
                  </div>
                </article>
              )
            })}
          </div>
        </div>
      </section>

      {/* 4. Veterinary & Goshala Collaboration (Simple & Relatable 3 Photo Cards) */}
      <section aria-labelledby="collaboration-heading" className="pa-ai-benefits-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div className="pa-ai-benefits-frame">
            <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.5rem' }}>
              <span className="pa-ai-benefits-eyebrow">Working Together</span>
              <h2 id="collaboration-heading" className="pa-ai-benefits-heading">
                Veterinary &amp; Goshala Collaboration
              </h2>
              <p className="pa-ai-benefits-subtitle">
                How local doctors and cow shelters team up to keep village herds safe.
              </p>
            </div>

            <div className="pa-vet-channels-grid">
              {COLLAB_CARDS.map((card) => {
                const active = activeCollabId === card.id
                return (
                  <button
                    key={card.id}
                    type="button"
                    aria-pressed={active}
                    className={`pa-farmer-vet-card ${active ? 'is-active' : ''}`}
                    onMouseEnter={() => setActiveCollabId(card.id)}
                    onClick={() => setActiveCollabId(card.id)}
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

      {/* 5. Confirmed Roadmap — How to Participate (Simple 4 Steps) */}
      <section aria-labelledby="participate-heading" className="pa-users-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '620px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">Confirmed Roadmap</span>
            <h2
              id="participate-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.55rem',
              }}
            >
              How to Participate in Community Health
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Four simple steps any livestock owner can follow.
            </p>
          </div>

          <div className="pa-farmer-4col-grid">
            {ROADMAP_STEPS.map((step, idx) => {
              const active = idx === activeRoadmapIdx
              const StepSymbol = step.Symbol
              return (
                <button
                  key={step.id}
                  type="button"
                  aria-pressed={active}
                  className={`pa-user-card ${active ? 'is-active' : ''}`}
                  onMouseEnter={() => setActiveRoadmapIdx(idx)}
                  onClick={() => setActiveRoadmapIdx(idx)}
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
                style={symbolVars(activeRoadmapStep)}
                aria-hidden="true"
              >
                {activeRoadmapStep.stepNum.replace('Step ', '')}
              </div>
              <div>
                <span className="pa-flow-spotlight-pill">{activeRoadmapStep.stepNum}</span>
                <div className="pa-flow-spotlight-title">{activeRoadmapStep.title}</div>
              </div>
            </div>

            <div className="pa-flow-spotlight-chips">
              <span className="pa-flow-io-chip">
                <span className="pa-flow-io-label">Do:</span>
                <span>{activeRoadmapStep.actionHint}</span>
              </span>
              <span className="pa-flow-io-chip is-result">
                <span aria-hidden="true">✓</span>
                <span>{activeRoadmapStep.resultText}</span>
              </span>
            </div>
          </div>
        </div>
      </section>

      {/* 6. Clarity & Public Safety — Frequently Asked Questions */}
      <section aria-labelledby="community-faq-heading" className="pa-ai-faq-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Clarity &amp; Public Safety</span>
            <h2
              id="community-faq-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.55rem',
              }}
            >
              Frequently Asked Questions
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Pick a topic or tap any question to read clear answers about safety and privacy.
            </p>
          </div>

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Community FAQ topics">
            {(
              [
                { id: 'all', label: 'All Questions (6)' },
                { id: 'rules', label: '📡 Cluster Safety & Rules' },
                { id: 'privacy', label: '🔒 Privacy & Reporting' },
                { id: 'biosecurity', label: '🌾 Village Biosecurity' },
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
