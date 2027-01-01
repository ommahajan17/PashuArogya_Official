import React from 'react'

export type ContactSymbolComponent = () => React.JSX.Element

export function ContactInquirySymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="21" ry="4" fill="#BBF7D0" opacity="0.75" />
      <g className="pa-sym-float-soft">
        <rect x="13" y="17" width="38" height="27" rx="7" fill="#FFFFFF" stroke="#16A34A" strokeWidth="2.4" />
        <path
          d="M15 20L32 33L49 20"
          stroke="#15803D"
          strokeWidth="2.4"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </g>
      <g className="pa-sym-pulse">
        <circle cx="48" cy="17" r="7.5" fill="#16A34A" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M45.5 17L47.3 18.8L51 15" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function ContactPartnerSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="21" ry="4" fill="#BFDBFE" opacity="0.75" />
      <circle cx="24" cy="27" r="9" fill="#ECFDF5" stroke="#16A34A" strokeWidth="2.3" />
      <circle cx="41" cy="27" r="9" fill="#EFF6FF" stroke="#2563EB" strokeWidth="2.3" />
      <path d="M13 46C13 40.5 18 37 24 37C30 37 35 40.5 35 46" stroke="#16A34A" strokeWidth="2.4" strokeLinecap="round" />
      <path d="M30 46C30 40.5 35 37 41 37C47 37 52 40.5 52 46" stroke="#2563EB" strokeWidth="2.4" strokeLinecap="round" />
      <circle cx="32" cy="18" r="5" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.8" className="pa-sym-pulse" />
    </svg>
  )
}

export function ContactEmergencySymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="21" ry="4" fill="#FECDD3" opacity="0.75" />
      <path
        d="M32 12L49 20V33C49 43 41.5 49.5 32 53C22.5 49.5 15 43 15 33V20L32 12Z"
        fill="#FFF1F2"
        stroke="#E11D48"
        strokeWidth="2.4"
        strokeLinejoin="round"
      />
      <g className="pa-sym-heart">
        <path d="M32 23V35M26 29H38" stroke="#E11D48" strokeWidth="3.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}
