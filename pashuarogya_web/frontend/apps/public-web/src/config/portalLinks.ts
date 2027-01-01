/**
 * Resolves the Veterinary Pharmacy Web App portal URL from environment configuration,
 * falling back cleanly to the local Vite development server port during development.
 */
export function getPharmacyPortalUrl(mode?: 'login' | 'register'): string {
  const configured = import.meta.env.VITE_PHARMACY_PORTAL_URL?.trim()
  const baseUrl = configured ? configured.replace(/\/+$/, '') : 'http://localhost:5175'

  if (!mode) {
    return baseUrl
  }
  const separator = baseUrl.includes('?') ? '&' : '?'
  return `${baseUrl}${separator}mode=${mode}`
}

export function isPharmacyPortalConfigured(): boolean {
  return Boolean(import.meta.env.VITE_PHARMACY_PORTAL_URL?.trim())
}
