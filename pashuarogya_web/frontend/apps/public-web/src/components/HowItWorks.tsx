import { RegisterAnimalIcon, AiAnalysisIcon, PreventivePlanIcon } from './icons/FeatureIcons'

interface HowItWorksProps {
  onNavigateHowItWorks?: () => void
}

const steps = [
  {
    number: '01',
    step: 'Register Animal',
    tag: 'Digital Identity',
    description:
      'Create animal health profiles with digital records, breed details, vaccination history, and owner information.',
    icon: RegisterAnimalIcon,
  },
  {
    number: '02',
    step: 'AI Preliminary Analysis',
    tag: 'Decision Support',
    description:
      'Share photos, videos, or symptoms to receive timely AI-assisted preliminary health observations and triage guidance.',
    icon: AiAnalysisIcon,
  },
  {
    number: '03',
    step: 'Preventive Care Plan',
    tag: 'Connected Care',
    description:
      'Follow personalized vaccination schedules, seasonal care routines, verified veterinary consultations, and pharmacy discovery.',
    icon: PreventivePlanIcon,
  },
]

export function HowItWorks({ onNavigateHowItWorks }: HowItWorksProps) {
  return (
    <section
      id="how-it-works"
      aria-labelledby="how-it-works-heading"
      style={{
        background: 'linear-gradient(180deg, #F3F9F5 0%, #FFFFFF 100%)',
        paddingTop: '4.5rem',
        paddingBottom: '5rem',
        width: '100%',
        boxSizing: 'border-box',
      }}
    >
      <div
        style={{
          width: '100%',
          maxWidth: '1240px',
          margin: '0 auto',
          padding: '0 2rem',
          boxSizing: 'border-box',
        }}
      >
        {/* Section Header */}
        <div
          style={{
            textAlign: 'center',
            maxWidth: '640px',
            margin: '0 auto 3.25rem',
          }}
        >
          <span className="hiw-eyebrow">Simple 3-Step Care Journey</span>
          <h2 id="how-it-works-heading" className="hiw-heading">
            How PashuArogya Works
          </h2>
          <p className="hiw-subtitle">
            From digital livestock registration to preliminary AI triage and preventive veterinary
            follow-up — designed for everyday rural usability.
          </p>
        </div>

        {/* 3 Step Cards Grid */}
        <div className="steps-grid">
          {steps.map((item) => {
            const Icon = item.icon
            return (
              <article key={item.number} className="hiw-card">
                <div className="hiw-card-top">
                  <div className="hiw-icon-box" aria-hidden="true">
                    <Icon size={28} />
                  </div>
                  <div className="hiw-step-meta">
                    <span className="hiw-step-tag">{item.tag}</span>
                    <span className="hiw-step-num">Step {item.number}</span>
                  </div>
                </div>

                <h3 className="hiw-card-title">{item.step}</h3>
                <p className="hiw-card-desc">{item.description}</p>
              </article>
            )
          })}
        </div>

        {/* Clean subtle link to detailed workflow page */}
        <div style={{ textAlign: 'center', marginTop: '2.5rem' }}>
          <a
            href="#/how-it-works"
            className="hiw-more-link"
            onClick={(e) => {
              if (onNavigateHowItWorks) {
                e.preventDefault()
                onNavigateHowItWorks()
              }
            }}
          >
            <span>See Detailed Care Workflow</span>
            <span aria-hidden="true">→</span>
          </a>
        </div>
      </div>

      <style>{`
        .hiw-eyebrow {
          display: inline-flex;
          align-items: center;
          padding: 0.35rem 0.9rem;
          border-radius: 9999px;
          background-color: #E4F4E9;
          border: 1px solid #C3E3CE;
          color: #1B4332;
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: 0.78rem;
          font-weight: 700;
          letter-spacing: 0.06em;
          text-transform: uppercase;
          margin-bottom: 0.85rem;
        }
        .hiw-heading {
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: clamp(1.85rem, 2.6vw, 2.4rem);
          font-weight: 800;
          color: #123324;
          letter-spacing: -0.025em;
          line-height: 1.2;
          margin-bottom: 0.85rem;
        }
        .hiw-subtitle {
          font-size: 1rem;
          line-height: 1.6;
          color: #4B6255;
          margin: 0;
        }
        .steps-grid {
          display: grid;
          grid-template-columns: repeat(3, 1fr);
          gap: 1.75rem;
        }
        .hiw-card {
          background-color: #FFFFFF;
          border-radius: 20px;
          padding: 2rem 1.85rem;
          border: 1px solid #DCEBE0;
          box-shadow: 0 6px 22px rgba(18, 51, 36, 0.05);
          display: flex;
          flex-direction: column;
          position: relative;
          overflow: hidden;
          transition:
            transform 0.2s ease,
            box-shadow 0.2s ease,
            border-color 0.2s ease;
        }
        .hiw-card::before {
          content: '';
          position: absolute;
          top: 0;
          left: 0;
          right: 0;
          height: 4px;
          background: linear-gradient(90deg, #1B4332 0%, #40916C 60%, #74C69D 100%);
          opacity: 0.85;
        }
        .hiw-card:hover {
          transform: translateY(-4px);
          box-shadow: 0 14px 32px rgba(18, 51, 36, 0.1);
          border-color: #B5DAC2;
        }
        .hiw-card-top {
          display: flex;
          align-items: center;
          justify-content: space-between;
          gap: 1rem;
          margin-bottom: 1.35rem;
        }
        .hiw-icon-box {
          width: 56px;
          height: 56px;
          border-radius: 15px;
          background: linear-gradient(135deg, #EDF8F0 0%, #D7F0DF 100%);
          border: 1px solid #C6E5D0;
          color: #1B4332;
          display: inline-flex;
          align-items: center;
          justify-content: center;
          flex-shrink: 0;
        }
        .hiw-step-meta {
          display: flex;
          flex-direction: column;
          align-items: flex-end;
          gap: 0.2rem;
        }
        .hiw-step-tag {
          font-size: 0.72rem;
          font-weight: 700;
          text-transform: uppercase;
          letter-spacing: 0.05em;
          color: #2D6A4F;
          background-color: #EDF7F0;
          padding: 0.2rem 0.6rem;
          border-radius: 9999px;
        }
        .hiw-step-num {
          font-family: var(--font-mono);
          font-size: 0.78rem;
          font-weight: 700;
          color: #6B8477;
        }
        .hiw-card-title {
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: 1.22rem;
          font-weight: 700;
          color: #123324;
          margin-bottom: 0.65rem;
          letter-spacing: -0.015em;
        }
        .hiw-card-desc {
          font-size: 0.94rem;
          line-height: 1.62;
          color: #4B6255;
          margin: 0;
        }
        .hiw-more-link {
          display: inline-flex;
          align-items: center;
          gap: 0.45rem;
          padding: 0.7rem 1.5rem;
          border-radius: 9999px;
          background-color: #EDF7F0;
          border: 1px solid #C6E3D0;
          color: #1B4332;
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: 0.9rem;
          font-weight: 700;
          text-decoration: none;
          transition: background-color 0.18s ease, border-color 0.18s ease, transform 0.18s ease;
        }
        .hiw-more-link:hover,
        .hiw-more-link:focus-visible {
          background-color: #1B4332;
          border-color: #1B4332;
          color: #FFFFFF;
          transform: translateY(-1px);
        }
        @media (max-width: 900px) {
          .steps-grid {
            grid-template-columns: 1fr !important;
            gap: 1.25rem !important;
          }
        }
      `}</style>
    </section>
  )
}
