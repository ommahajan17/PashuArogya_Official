import type { ReactNode } from 'react'
import {
  PAGE_HERO_CONFIGS,
  type HeroTelemetryKind,
} from '../data/publicMediaData'
import {
  AmbientMotesCanvas,
  SplitMotionReelWindow,
} from './AmbientMotionLayer'

export type PublicPageHeroKey = keyof typeof PAGE_HERO_CONFIGS

function BadgeTelemetryGlyph({ kind }: { kind: HeroTelemetryKind }) {
  if (kind === 'ecg') {
    return (
      <svg
        width="24"
        height="12"
        viewBox="0 0 26 12"
        fill="none"
        className="pa-hero-badge-ecg"
        aria-hidden="true"
      >
        <path
          d="M1 6 H5 L7.5 1.5 L10.5 10.5 L13.5 3.5 L16 7.5 L18 6 H25"
          stroke="currentColor"
          strokeWidth="1.7"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </svg>
    )
  }

  if (kind === 'radar') {
    return (
      <span className="pa-hero-badge-radar" aria-hidden="true">
        <span className="pa-hero-badge-radar-ring" />
      </span>
    )
  }

  return <span className="pa-hero-badge-dot" aria-hidden="true" />
}

export interface AmbientPageHeroProps {
  pageKey: PublicPageHeroKey
  customBadge?: string
  customTitle?: ReactNode
  customSubtitle?: string
  extraContent?: ReactNode
}

export function AmbientPageHero({
  pageKey,
  customBadge,
  customTitle,
  customSubtitle,
  extraContent,
}: AmbientPageHeroProps) {
  const config = PAGE_HERO_CONFIGS[pageKey]

  return (
    <section
      aria-labelledby={config.headingId}
      className="pa-split-hero"
    >
      <div className="pa-split-hero-glow" aria-hidden="true" />
      <AmbientMotesCanvas />

      <div className="pa-split-hero-grid">
        <div className="pa-split-hero-copy">
          <div className="pa-split-hero-badge">
            <BadgeTelemetryGlyph kind={config.telemetryKind} />
            <span>{customBadge ?? config.badge}</span>
          </div>

          <h1 id={config.headingId} className="pa-split-hero-title">
            {customTitle ?? config.title}
          </h1>

          <p className="pa-split-hero-desc">
            {customSubtitle ?? config.subtitle}
          </p>

          {extraContent ? (
            <div className="pa-split-hero-extra">{extraContent}</div>
          ) : null}
        </div>

        <SplitMotionReelWindow
          key={pageKey}
          scenes={config.scenes}
          ariaLabel={`${config.title} animated photo showcase`}
        />
      </div>
    </section>
  )
}
