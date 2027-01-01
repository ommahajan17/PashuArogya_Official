import React from 'react'

interface IconProps extends React.SVGProps<SVGSVGElement> {
  size?: number
}

/** Official Logo Placeholder icon: green animal/cow silhouette */
export function LogoPlaceholderIcon({ size = 36, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 36 36"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      aria-hidden="true"
      {...props}
    >
      <circle cx="18" cy="18" r="16" fill="#144D31" />
      {/* Indigenous cattle profile silhouette in white */}
      <path
        d="M12 12C10 13 9 16 9 19C9 23 12 26 16 27C21 27 24 24 25 20C25 15 21 11 17 11C15 11 13 11.5 12 12Z"
        fill="#267349"
      />
      <path
        d="M13 15C13 13 15 11 18 11C21 11 24 14 24 18C24 21 21 24 17 24C14 24 13 21 13 18V15Z"
        fill="#FFFFFF"
      />
      <circle cx="24" cy="14" r="2.5" fill="#52B788" />
    </svg>
  )
}

/** 1. AI Health Check: scan / pulse icon */
export function AiHealthCheckIcon({ size = 26, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="#1E653F"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <path d="M4 4h4M4 4v4M20 4h-4M20 4v4M4 20h4M4 20v-4M20 20h-4M20 20v-4" />
      <circle cx="12" cy="12" r="3" fill="#1E653F" fillOpacity="0.2" />
      <path d="M12 9v6M9 12h6" />
    </svg>
  )
}

/** 2. Find Veterinarian: female doctor / stethoscope */
export function FindVetIcon({ size = 26, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="#1E653F"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <circle cx="12" cy="7" r="4" />
      <path d="M5.5 21v-2a6.5 6.5 0 0 1 13 0v2" />
      <path d="M12 14v4M10 16h4" />
    </svg>
  )
}

/** 3. Preventive Care: shield with checkmark */
export function PreventiveCareIcon({ size = 26, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="#1E653F"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" fill="#1E653F" fillOpacity="0.15" />
      <path d="M9 12l2 2 4-4" />
    </svg>
  )
}

/** 4. Goshala Network: cow silhouette / sanctuary */
export function GoshalaNetworkIcon({ size = 26, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="#1E653F"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <path d="M3 21h18M5 21V10l7-6 7 6v11" fill="#1E653F" fillOpacity="0.15" />
      <path d="M9 21v-6a3 3 0 0 1 6 0v6" />
    </svg>
  )
}

/** 5. Medicine & Nutrition: bottle and grain/leaf */
export function MedicineNutritionIcon({ size = 26, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="#1E653F"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <rect x="5" y="6" width="14" height="15" rx="3" fill="#1E653F" fillOpacity="0.15" />
      <path d="M9 2h6v4H9z" />
      <path d="M12 10v6M9 13h6" />
    </svg>
  )
}

/** 6. Community Alerts: bell alert */
export function CommunityAlertsIcon({ size = 26, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="#1E653F"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" fill="#1E653F" fillOpacity="0.15" />
      <path d="M13.73 21a2 2 0 0 1-3.46 0" />
    </svg>
  )
}

/** Icons for How PashuArogya Works Section */
export function RegisterAnimalIcon({ size = 32, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="#1E653F"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
      <circle cx="8.5" cy="7" r="4" fill="#1E653F" fillOpacity="0.15" />
      <line x1="20" y1="8" x2="20" y2="14" />
      <line x1="23" y1="11" x2="17" y2="11" />
    </svg>
  )
}

export function AiAnalysisIcon({ size = 32, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="#1E653F"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <rect x="3" y="3" width="18" height="18" rx="4" />
      <path d="M9 9h.01M15 9h.01M9 15h6" />
      <circle cx="12" cy="12" r="2" fill="#1E653F" />
    </svg>
  )
}

export function PreventivePlanIcon({ size = 32, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="#1E653F"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2" />
      <rect x="8" y="2" width="8" height="4" rx="1" ry="1" fill="#1E653F" fillOpacity="0.15" />
      <path d="M9 12l2 2 4-4" />
    </svg>
  )
}

/** Mobile menu toggle icons */
export function MenuIcon({ size = 22, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <line x1="3" y1="12" x2="21" y2="12" />
      <line x1="3" y1="6" x2="21" y2="6" />
      <line x1="3" y1="18" x2="21" y2="18" />
    </svg>
  )
}

export function CloseIcon({ size = 22, ...props }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...props}
    >
      <line x1="18" y1="6" x2="6" y2="18" />
      <line x1="6" y1="6" x2="18" y2="18" />
    </svg>
  )
}
