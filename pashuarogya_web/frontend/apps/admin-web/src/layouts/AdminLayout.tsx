import { useCallback, useEffect, useMemo, useState, type ReactNode } from 'react'
import { useLocation, useNavigate } from 'react-router-dom'
import { NotificationDrawerPanel } from '../components/NotificationDrawerPanel'
import { Sidebar } from '../components/Sidebar'
import { Topbar } from '../components/Topbar'
import { SAMPLE_NOTIFICATIONS_DATA } from '../pages/notifications/notificationsData'

export interface AdminLayoutProps {
  children: ReactNode
}

interface RouteMetadata {
  pageTitle: string
  breadcrumbLabel: string
}

const ROUTE_METADATA_MAP: Readonly<Record<string, RouteMetadata>> = {
  '/': { pageTitle: 'Dashboard', breadcrumbLabel: 'Overview' },
  '/dashboard': { pageTitle: 'Dashboard', breadcrumbLabel: 'Overview' },
  '/farmers': { pageTitle: 'Farmers', breadcrumbLabel: 'Management' },
  '/users': { pageTitle: 'Farmers', breadcrumbLabel: 'Management' },
  '/animals': { pageTitle: 'Animals', breadcrumbLabel: 'Management' },
  '/health-cases': { pageTitle: 'Health Cases', breadcrumbLabel: 'Management' },
  '/veterinarians': { pageTitle: 'Veterinary', breadcrumbLabel: 'Management' },
  '/veterinary': { pageTitle: 'Veterinary', breadcrumbLabel: 'Management' },
  '/goshalas': { pageTitle: 'Goshala', breadcrumbLabel: 'Management' },
  '/goshala': { pageTitle: 'Goshala', breadcrumbLabel: 'Management' },
  '/pharmacies': { pageTitle: 'Pharmacy', breadcrumbLabel: 'Management' },
  '/pharmacy': { pageTitle: 'Pharmacy', breadcrumbLabel: 'Management' },
  '/verification': {
    pageTitle: 'Verification Center',
    breadcrumbLabel: 'Overview',
  },
  '/inquiries': {
    pageTitle: 'Inquiries',
    breadcrumbLabel: 'Overview',
  },
  '/alerts': { pageTitle: 'Notifications', breadcrumbLabel: 'System' },
  '/notifications': { pageTitle: 'Notifications', breadcrumbLabel: 'System' },
  '/settings': { pageTitle: 'Settings', breadcrumbLabel: 'System' },
}

function getRouteMetadata(pathname: string): RouteMetadata {
  const normalized =
    pathname.length > 1 && pathname.endsWith('/')
      ? pathname.slice(0, -1)
      : pathname
  return (
    ROUTE_METADATA_MAP[normalized] ?? {
      pageTitle: 'Page Not Found',
      breadcrumbLabel: 'System',
    }
  )
}

const INITIAL_UNREAD_IDS = new Set(['NTF-9001', 'NTF-9003', 'NTF-9006'])

export function AdminLayout({ children }: AdminLayoutProps) {
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false)
  const [notificationsOpen, setNotificationsOpen] = useState(false)
  const [readIds, setReadIds] = useState<Set<string>>(() => {
    const read = new Set<string>()
    for (const item of SAMPLE_NOTIFICATIONS_DATA) {
      if (!INITIAL_UNREAD_IDS.has(item.id)) {
        read.add(item.id)
      }
    }
    return read
  })
  const [theme, setTheme] = useState<'light' | 'dark'>(() => {
    try {
      const saved = window.localStorage.getItem('pashuarogya_admin_theme')
      return saved === 'dark' ? 'dark' : 'light'
    } catch {
      return 'light'
    }
  })
  const location = useLocation()
  const navigate = useNavigate()
  const { pageTitle, breadcrumbLabel } = getRouteMetadata(location.pathname)
  const isAlertsActive =
    location.pathname === '/alerts' || location.pathname === '/notifications'

  const drawerNotifications = useMemo(
    () =>
      SAMPLE_NOTIFICATIONS_DATA.map((item) => ({
        ...item,
        read: readIds.has(item.id),
      })),
    [readIds]
  )

  const unreadCount = useMemo(
    () => drawerNotifications.filter((item) => !item.read).length,
    [drawerNotifications]
  )

  const handleMarkAsRead = useCallback((id: string) => {
    setReadIds((prev) => {
      if (prev.has(id)) return prev
      const next = new Set(prev)
      next.add(id)
      return next
    })
  }, [])

  const handleMarkAllRead = useCallback(() => {
    setReadIds(new Set(SAMPLE_NOTIFICATIONS_DATA.map((item) => item.id)))
  }, [])

  useEffect(() => {
    document.documentElement.dataset.theme = theme
    document.documentElement.style.colorScheme = theme
    try {
      window.localStorage.setItem('pashuarogya_admin_theme', theme)
    } catch {
      // Ignore storage failures
    }
  }, [theme])

  useEffect(() => {
    if (!isMobileMenuOpen) {
      return
    }

    const previousOverflow = document.body.style.overflow
    document.body.style.overflow = 'hidden'

    function handleKeyDown(event: KeyboardEvent) {
      if (event.key === 'Escape') {
        setIsMobileMenuOpen(false)
      }
    }

    const mediaQuery = window.matchMedia('(min-width: 768px)')
    function handleMediaChange(event: MediaQueryListEvent) {
      if (event.matches) {
        setIsMobileMenuOpen(false)
      }
    }

    window.addEventListener('keydown', handleKeyDown)
    mediaQuery.addEventListener('change', handleMediaChange)
    return () => {
      document.body.style.overflow = previousOverflow
      window.removeEventListener('keydown', handleKeyDown)
      mediaQuery.removeEventListener('change', handleMediaChange)
    }
  }, [isMobileMenuOpen])

  return (
    <div className="admin-layout-wrapper">
      <a href="#admin-main-content" className="skip-link">
        Skip to main content
      </a>

      {isMobileMenuOpen ? (
        <div
          className="admin-sidebar-backdrop"
          aria-hidden="true"
          onClick={() => setIsMobileMenuOpen(false)}
        />
      ) : null}

      <Sidebar
        isMobileOpen={isMobileMenuOpen}
        onCloseMobile={() => setIsMobileMenuOpen(false)}
      />

      <div className="admin-layout-body">
        <Topbar
          pageTitle={pageTitle}
          breadcrumbLabel={breadcrumbLabel}
          theme={theme}
          onToggleTheme={() =>
            setTheme((prev) => (prev === 'dark' ? 'light' : 'dark'))
          }
          isMobileMenuOpen={isMobileMenuOpen}
          onToggleMobileMenu={() => setIsMobileMenuOpen((prev) => !prev)}
          notificationsOpen={notificationsOpen}
          unreadNotifications={unreadCount}
          isAlertsActive={isAlertsActive}
          onToggleNotifications={() => setNotificationsOpen((prev) => !prev)}
        />
        <NotificationDrawerPanel
          isOpen={notificationsOpen}
          notifications={drawerNotifications}
          unreadCount={unreadCount}
          onClose={() => setNotificationsOpen(false)}
          onMarkAsRead={handleMarkAsRead}
          onMarkAllRead={handleMarkAllRead}
          onNavigate={(path) => navigate(path)}
        />
        <main
          id="admin-main-content"
          className="admin-layout-main"
          tabIndex={-1}
        >
          <div className="admin-layout-container">
            {children}
          </div>
        </main>
      </div>
    </div>
  )
}
