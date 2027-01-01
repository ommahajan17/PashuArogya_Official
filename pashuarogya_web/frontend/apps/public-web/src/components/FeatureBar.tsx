import type { AppNavRoute } from './Header'
import {
  PreventivePlanIcon,
  PreventiveCareIcon,
  AiHealthCheckIcon,
  RegisterAnimalIcon,
  FindVetIcon,
  GoshalaNetworkIcon,
  MedicineNutritionIcon,
} from './icons/FeatureIcons'

interface FeatureBarProps {
  onNavigate?: (route: AppNavRoute, sectionId?: string) => void
}

interface QuickLinkItem {
  id: string
  title: string
  hint: string
  href: string
  route: AppNavRoute
  sectionId?: string
  icon: React.ComponentType<{ size?: number }>
}

const quickLinks: readonly QuickLinkItem[] = [
  {
    id: 'how-it-works',
    title: 'How It Works',
    hint: 'Visual Flow',
    href: '#/how-it-works',
    route: 'how-it-works',
    icon: PreventivePlanIcon,
  },
  {
    id: 'capabilities',
    title: 'Capabilities',
    hint: 'Core Services',
    href: '#services',
    route: 'home',
    sectionId: 'services',
    icon: PreventiveCareIcon,
  },
  {
    id: 'ai-health',
    title: 'AI Health',
    hint: 'Triage Aid',
    href: '#/ai-health',
    route: 'ai-health',
    icon: AiHealthCheckIcon,
  },
  {
    id: 'for-farmers',
    title: 'For Farmers',
    hint: 'Herd Care',
    href: '#/for-farmers',
    route: 'for-farmers',
    icon: RegisterAnimalIcon,
  },
  {
    id: 'for-veterinarians',
    title: 'For Veterinarians',
    hint: 'Vet Network',
    href: '#/for-veterinarians',
    route: 'for-veterinarians',
    icon: FindVetIcon,
  },
  {
    id: 'for-goshalas',
    title: 'For Goshalas',
    hint: 'Shelter Care',
    href: '#/for-goshalas',
    route: 'for-goshalas',
    icon: GoshalaNetworkIcon,
  },
  {
    id: 'for-pharmacies',
    title: 'For Pharmacies',
    hint: 'Med Access',
    href: '#/for-pharmacies',
    route: 'for-pharmacies',
    icon: MedicineNutritionIcon,
  },
]

export function FeatureBar({ onNavigate }: FeatureBarProps) {
  function handleClick(e: React.MouseEvent<HTMLAnchorElement>, item: QuickLinkItem) {
    if (onNavigate) {
      e.preventDefault()
      onNavigate(item.route, item.sectionId)
    }
  }

  return (
    <div
      className="feature-bar-wrapper"
      style={{
        width: '100%',
        maxWidth: '1260px',
        margin: '-50px auto 0',
        padding: '0 1.5rem',
        boxSizing: 'border-box',
        position: 'relative',
        zIndex: 15,
      }}
    >
      <nav
        aria-label="Platform Information Quick Navigation"
        className="feature-bar-card"
        style={{
          background: 'rgba(255, 255, 255, 0.96)',
          backdropFilter: 'blur(14px)',
          WebkitBackdropFilter: 'blur(14px)',
          borderRadius: '24px',
          border: '1px solid rgba(196, 224, 206, 0.95)',
          padding: '1rem 1.25rem',
          boxShadow:
            '0 20px 48px rgba(18, 51, 36, 0.14), 0 4px 12px rgba(18, 51, 36, 0.06), inset 0 1px 0 rgba(255, 255, 255, 0.9)',
          width: '100%',
          boxSizing: 'border-box',
        }}
      >
        <div
          className="feature-bar-grid"
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(7, minmax(0, 1fr))',
            gap: '0.55rem',
            alignItems: 'stretch',
          }}
        >
          {quickLinks.map((item) => {
            const Icon = item.icon
            return (
              <a
                key={item.id}
                href={item.href}
                onClick={(e) => handleClick(e, item)}
                className="feature-bar-item"
                aria-label={`Open ${item.title} — ${item.hint}`}
              >
                <span className="feature-bar-accent" aria-hidden="true" />
                <span className="feature-bar-icon-wrap" aria-hidden="true">
                  <Icon size={23} />
                </span>
                <span className="feature-bar-label">{item.title}</span>
                <span className="feature-bar-hint">
                  <span>{item.hint}</span>
                  <span className="feature-bar-arrow" aria-hidden="true">→</span>
                </span>
              </a>
            )
          })}
        </div>
      </nav>

      <style>{`
        .feature-bar-item {
          position: relative;
          overflow: hidden;
          display: flex;
          flex-direction: column;
          align-items: center;
          justify-content: center;
          gap: 0.42rem;
          text-align: center;
          cursor: pointer;
          text-decoration: none;
          padding: 0.85rem 0.45rem 0.75rem;
          border-radius: 16px;
          border: 1px solid transparent;
          background-color: transparent;
          transition:
            transform 0.24s cubic-bezier(0.22, 1, 0.36, 1),
            background-color 0.22s ease,
            border-color 0.22s ease,
            box-shadow 0.24s ease;
        }
        .feature-bar-accent {
          position: absolute;
          top: 0;
          left: 20%;
          right: 20%;
          height: 3px;
          border-radius: 0 0 9999px 9999px;
          background: linear-gradient(90deg, #1B4332 0%, #52B788 100%);
          transform: scaleX(0);
          opacity: 0;
          transition: transform 0.25s ease, opacity 0.22s ease;
        }
        .feature-bar-item:hover,
        .feature-bar-item:focus-visible {
          transform: translateY(-5px);
          background: linear-gradient(180deg, #F3FBF5 0%, #EAF7EE 100%);
          border-color: #B9DFC7;
          box-shadow: 0 12px 24px rgba(27, 67, 50, 0.12);
        }
        .feature-bar-item:hover .feature-bar-accent,
        .feature-bar-item:focus-visible .feature-bar-accent {
          transform: scaleX(1);
          opacity: 1;
        }
        .feature-bar-icon-wrap {
          width: 48px;
          height: 48px;
          border-radius: 15px;
          background: linear-gradient(135deg, #EDF8F0 0%, #D6F0DF 100%);
          border: 1px solid #C3E4CE;
          box-shadow: 0 3px 8px rgba(27, 67, 50, 0.08);
          color: #1B4332;
          display: inline-flex;
          align-items: center;
          justify-content: center;
          margin-bottom: 0.15rem;
          transition:
            transform 0.26s cubic-bezier(0.34, 1.45, 0.64, 1),
            background 0.22s ease,
            border-color 0.22s ease,
            box-shadow 0.22s ease;
        }
        .feature-bar-item:hover .feature-bar-icon-wrap,
        .feature-bar-item:focus-visible .feature-bar-icon-wrap {
          transform: translateY(-2px) scale(1.08);
          background: linear-gradient(135deg, #DFF5E7 0%, #BCE8CC 100%);
          border-color: #8CD0A7;
          box-shadow: 0 6px 16px rgba(45, 106, 79, 0.2);
        }
        .feature-bar-label {
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: 0.83rem;
          font-weight: 700;
          color: #123324;
          letter-spacing: -0.01em;
          line-height: 1.25;
        }
        .feature-bar-hint {
          display: inline-flex;
          align-items: center;
          gap: 0.2rem;
          font-family: 'Plus Jakarta Sans', 'Segoe UI Variable', 'Segoe UI', system-ui, sans-serif;
          font-size: 0.72rem;
          font-weight: 600;
          color: #5C7A6B;
          line-height: 1.2;
          transition: color 0.18s ease;
        }
        .feature-bar-arrow {
          display: inline-block;
          opacity: 0;
          transform: translateX(-4px);
          transition: opacity 0.2s ease, transform 0.2s ease;
          color: #1B4332;
        }
        .feature-bar-item:hover .feature-bar-hint,
        .feature-bar-item:focus-visible .feature-bar-hint {
          color: #1B4332;
        }
        .feature-bar-item:hover .feature-bar-arrow,
        .feature-bar-item:focus-visible .feature-bar-arrow {
          opacity: 1;
          transform: translateX(1px);
        }
        @media (max-width: 1024px) {
          .feature-bar-wrapper {
            margin-top: -34px !important;
          }
          .feature-bar-grid {
            grid-template-columns: repeat(4, minmax(0, 1fr)) !important;
            gap: 0.65rem !important;
          }
        }
        @media (max-width: 640px) {
          .feature-bar-wrapper {
            margin-top: -24px !important;
            padding: 0 1rem !important;
          }
          .feature-bar-card {
            padding: 0.9rem 0.75rem !important;
            border-radius: 18px !important;
          }
          .feature-bar-grid {
            grid-template-columns: repeat(2, minmax(0, 1fr)) !important;
            gap: 0.5rem !important;
          }
          .feature-bar-item {
            padding: 0.65rem 0.35rem;
          }
        }
        @media (prefers-reduced-motion: reduce) {
          .feature-bar-item,
          .feature-bar-accent,
          .feature-bar-icon-wrap,
          .feature-bar-arrow {
            transition: none !important;
          }
        }
      `}</style>
    </div>
  )
}
