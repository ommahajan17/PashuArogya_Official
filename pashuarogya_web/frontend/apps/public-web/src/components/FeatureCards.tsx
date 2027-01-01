import {
  AiHealthCheckIcon,
  FindVetIcon,
  PreventiveCareIcon,
  GoshalaNetworkIcon,
  MedicineNutritionIcon,
  CommunityAlertsIcon,
} from './icons/FeatureIcons'

interface Feature {
  id: string
  title: string
  category: string
  description: string
  href: string
  icon: React.ComponentType<{ size?: number; className?: string }>
}

const features: Feature[] = [
  {
    id: 'ai-health',
    title: 'AI Health Check',
    category: 'Preliminary Triage',
    description:
      'Preliminary symptom observation and triage support for early livestock health guidance before clinical visits.',
    href: '#/ai-health',
    icon: AiHealthCheckIcon,
  },
  {
    id: 'find-vet',
    title: 'Find Veterinarian',
    category: 'Clinical Care',
    description:
      'Locate verified veterinary practitioners and connect directly for certified clinical diagnosis and treatment.',
    href: '#/for-veterinarians',
    icon: FindVetIcon,
  },
  {
    id: 'preventive-care',
    title: 'Preventive Care',
    category: 'Wellness Schedules',
    description:
      'Tailored vaccination schedules, deworming calendars, and seasonal livestock wellness practices.',
    href: '#/how-it-works',
    icon: PreventiveCareIcon,
  },
  {
    id: 'goshala-network',
    title: 'Goshala Network',
    category: 'Shelter Support',
    description:
      'Connected care sanctuaries and herd-health support infrastructure for indigenous cattle rehabilitation.',
    href: '#/for-goshalas',
    icon: GoshalaNetworkIcon,
  },
  {
    id: 'medicine-nutrition',
    title: 'Medicine & Nutrition',
    category: 'Verified Pharmacies',
    description:
      'Discover registered local veterinary pharmacies, essential medicine availability, and balanced nutrition guidance.',
    href: '#/for-pharmacies',
    icon: MedicineNutritionIcon,
  },
  {
    id: 'community-alerts',
    title: 'Community Alerts',
    category: 'Public Awareness',
    description:
      'Verified regional animal health advisories and seasonal awareness notices to help protect community herds.',
    href: '#/community-health',
    icon: CommunityAlertsIcon,
  },
]

export function FeatureCards() {
  return (
    <section
      id="services"
      aria-labelledby="features-heading"
      className="capabilities-section"
      style={{
        paddingTop: '4.75rem',
        paddingBottom: '5.25rem',
        background: 'linear-gradient(180deg, #FFFFFF 0%, #F4FAF6 100%)',
        borderTop: '1px solid var(--color-border-subtle)',
      }}
    >
      <div className="container">
        {/* Section Header */}
        <div
          style={{
            textAlign: 'center',
            maxWidth: '700px',
            marginLeft: 'auto',
            marginRight: 'auto',
            marginBottom: '3.25rem',
          }}
        >
          <span className="cap-eyebrow">Core Healthcare Capabilities</span>
          <h2 id="features-heading" className="cap-heading">
            Comprehensive Support Across the Animal Healthcare Lifecycle
          </h2>
          <p className="cap-subtitle">
            Empowering farmers, veterinarians, pharmacies, and goshalas with connected preliminary
            intelligence and trusted community care.
          </p>
        </div>

        {/* 6 Feature Cards Grid */}
        <div className="features-grid">
          {features.map((feature, idx) => {
            const Icon = feature.icon
            return (
              <article key={feature.id} id={feature.id} className="cap-card">
                {/* Icon & Category Header */}
                <div className="cap-card-header">
                  <div className="cap-icon-tile" aria-hidden="true">
                    <Icon size={26} />
                  </div>
                  <div className="cap-header-right">
                    <span className="cap-category-pill">{feature.category}</span>
                    <span className="cap-index">0{idx + 1}</span>
                  </div>
                </div>

                {/* Card Title */}
                <h3 className="cap-card-title">{feature.title}</h3>

                {/* Card Description */}
                <p className="cap-card-desc">{feature.description}</p>

                {/* Subtle Learn More link */}
                <a href={feature.href} className="cap-card-link">
                  <span>Learn more</span>
                  <span aria-hidden="true">→</span>
                </a>
              </article>
            )
          })}
        </div>
      </div>

      <style>{`
        .cap-eyebrow {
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
        .cap-heading {
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: clamp(1.75rem, 2.5vw + 0.35rem, 2.35rem);
          font-weight: 800;
          color: var(--color-primary-dark);
          letter-spacing: -0.025em;
          line-height: 1.2;
          margin-bottom: 0.9rem;
        }
        .cap-subtitle {
          font-size: 1.02rem;
          color: var(--color-text-muted);
          line-height: 1.62;
          margin: 0;
        }
        .features-grid {
          display: grid;
          grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
          gap: 1.65rem;
        }
        .cap-card {
          background-color: #FFFFFF;
          border-radius: 20px;
          padding: 1.9rem 1.75rem 1.65rem;
          border: 1px solid #DCEBE0;
          box-shadow: 0 5px 18px rgba(18, 51, 36, 0.04);
          scroll-margin-top: 100px;
          transition:
            transform 0.2s ease,
            box-shadow 0.2s ease,
            border-color 0.2s ease;
          display: flex;
          flex-direction: column;
          position: relative;
        }
        .cap-card:hover {
          transform: translateY(-4px);
          box-shadow: 0 14px 30px rgba(18, 51, 36, 0.1);
          border-color: #9FD4B3;
        }
        .cap-card-header {
          display: flex;
          align-items: center;
          justify-content: space-between;
          gap: 0.75rem;
          margin-bottom: 1.25rem;
        }
        .cap-icon-tile {
          width: 52px;
          height: 52px;
          border-radius: 14px;
          background: linear-gradient(135deg, #EDF8F0 0%, #D8F2E1 100%);
          color: var(--color-primary);
          display: flex;
          align-items: center;
          justify-content: center;
          border: 1px solid #C8E6D2;
          flex-shrink: 0;
        }
        .cap-header-right {
          display: flex;
          align-items: center;
          gap: 0.55rem;
        }
        .cap-category-pill {
          font-size: 0.72rem;
          font-weight: 700;
          color: #2D6A4F;
          background-color: #F0F8F2;
          border: 1px solid #D6EAD9;
          padding: 0.2rem 0.6rem;
          border-radius: 9999px;
          white-space: nowrap;
        }
        .cap-index {
          font-size: 0.8rem;
          font-weight: 700;
          color: #7B9486;
          font-family: var(--font-mono);
        }
        .cap-card-title {
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: 1.2rem;
          font-weight: 700;
          color: var(--color-primary-dark);
          margin-bottom: 0.6rem;
          letter-spacing: -0.015em;
        }
        .cap-card-desc {
          font-size: 0.93rem;
          color: var(--color-text-muted);
          line-height: 1.6;
          margin: 0 0 1.25rem;
          flex: 1;
        }
        .cap-card-link {
          display: inline-flex;
          align-items: center;
          gap: 0.35rem;
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: 0.875rem;
          font-weight: 700;
          color: #1B4332;
          text-decoration: none;
          width: fit-content;
          transition: color 0.15s ease, gap 0.15s ease;
        }
        .cap-card-link:hover,
        .cap-card-link:focus-visible {
          color: #2D6A4F;
          gap: 0.55rem;
        }
        @media (min-width: 960px) {
          .features-grid {
            grid-template-columns: repeat(3, 1fr) !important;
          }
        }
      `}</style>
    </section>
  )
}
