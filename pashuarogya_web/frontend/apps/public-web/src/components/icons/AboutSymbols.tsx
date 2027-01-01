import React from 'react'

/* --- 3 Clean Circular Highlights for "About PashuArogya" Reference Section --- */

export function AboutVisionCircleIcon() {
  return (
    <svg width="26" height="26" viewBox="0 0 28 28" fill="none" aria-hidden="true">
      <circle cx="14" cy="14" r="10.5" stroke="#16A34A" strokeWidth="2.1" />
      <ellipse cx="14" cy="14" rx="5.5" ry="10.5" stroke="#22C55E" strokeWidth="1.7" />
      <path d="M4.5 14H23.5" stroke="#15803D" strokeWidth="1.8" strokeLinecap="round" />
    </svg>
  )
}

export function AboutImpactCircleIcon() {
  return (
    <svg width="26" height="26" viewBox="0 0 28 28" fill="none" aria-hidden="true">
      <path
        d="M6.5 21.5C6.5 12.5 13 6.5 22 6.5C22 15.5 16 21.5 6.5 21.5Z"
        fill="#BBF7D0"
        stroke="#15803D"
        strokeWidth="2"
        strokeLinejoin="round"
      />
      <path d="M6.5 21.5L16.5 11.5" stroke="#15803D" strokeWidth="2" strokeLinecap="round" />
    </svg>
  )
}

export function AboutEcosystemCircleIcon() {
  return (
    <svg width="26" height="26" viewBox="0 0 28 28" fill="none" aria-hidden="true">
      <path
        d="M14 3.5L23 7.2V14C23 19.6 19 23.8 14 25.5C9 23.8 5 19.6 5 14V7.2L14 3.5Z"
        fill="#ECFDF5"
        stroke="#15803D"
        strokeWidth="2"
        strokeLinejoin="round"
      />
      <path d="M14 10V18M10 14H18" stroke="#16A34A" strokeWidth="2.4" strokeLinecap="round" />
    </svg>
  )
}

/* --- Animated Colorful SVGs for "Our Mission" & "Our Vision" Cards --- */

export function AboutMissionSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#BBF7D0" opacity="0.8" />
      <circle cx="32" cy="30" r="19" fill="#ECFDF5" stroke="#16A34A" strokeWidth="2.4" />
      <circle cx="32" cy="30" r="12" fill="#FFFFFF" stroke="#22C55E" strokeWidth="2" />
      <circle cx="32" cy="30" r="5" fill="#F59E0B" className="pa-sym-pulse" />
      {/* Care heart accent */}
      <g className="pa-sym-heart">
        <circle cx="48" cy="17" r="7.5" fill="#16A34A" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M45 17L47 19L51 15" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function AboutVisionSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#BAE6FD" opacity="0.8" />
      {/* Sunrise / horizon hills */}
      <g className="pa-sym-float-soft">
        <circle cx="32" cy="24" r="9.5" fill="#FDE68A" stroke="#D97706" strokeWidth="2.2" />
        <path d="M32 9V12M19 14L21.5 16.5M45 14L42.5 16.5" stroke="#F59E0B" strokeWidth="2.2" strokeLinecap="round" />
      </g>
      <path
        d="M11 45C16 36 24 33 32 36C40 39 48 35 53 45H11Z"
        fill="#DCFCE7"
        stroke="#15803D"
        strokeWidth="2.4"
        strokeLinejoin="round"
      />
      <path d="M23 41H41" stroke="#22C55E" strokeWidth="2.4" strokeLinecap="round" />
    </svg>
  )
}

export type AboutSymbolComponent = () => React.JSX.Element
