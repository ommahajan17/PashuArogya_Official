import { Navigate, Route, Routes } from 'react-router-dom'
import { AdminLayout } from './layouts/AdminLayout'
import { AnimalPage } from './pages/animals/AnimalPage'
import { DashboardPage } from './pages/DashboardPage'
import { AnalyticsPage } from './pages/analytics/AnalyticsPage'
import { GoshalaPage } from './pages/goshalas/GoshalaPage'
import { HealthCasesPage } from './pages/health-cases/HealthCasesPage'
import { InquiriesPage } from './pages/inquiries/InquiriesPage'
import { NotFoundPage } from './pages/NotFoundPage'
import { NotificationsPage } from './pages/notifications/NotificationsPage'
import { PharmacyPage } from './pages/pharmacies/PharmacyPage'
import { AdminSettingsPage } from './pages/settings/AdminSettingsPage'
import { UsersPage } from './pages/users/UsersPage'
import { VerificationCenterPage } from './pages/verification/VerificationCenterPage'
import { VerificationProvider } from './pages/verification/VerificationContext'
import { VeterinariansPage } from './pages/veterinarians/VeterinariansPage'

export default function App() {
  return (
    <VerificationProvider>
      <AdminLayout>
        <Routes>
          <Route path="/" element={<DashboardPage />} />
          <Route path="/dashboard" element={<Navigate to="/" replace />} />

          <Route path="/farmers" element={<UsersPage />} />
          <Route path="/users" element={<UsersPage />} />
          <Route path="/animals" element={<AnimalPage />} />
          <Route path="/health-cases" element={<HealthCasesPage />} />
          <Route path="/veterinarians" element={<VeterinariansPage />} />
          <Route path="/veterinary" element={<VeterinariansPage />} />
          <Route path="/pharmacies" element={<PharmacyPage />} />
          <Route path="/pharmacy" element={<PharmacyPage />} />
          <Route path="/goshalas" element={<GoshalaPage />} />
          <Route path="/goshala" element={<GoshalaPage />} />
          <Route path="/verification" element={<VerificationCenterPage />} />
          <Route path="/inquiries" element={<InquiriesPage />} />
          <Route path="/alerts" element={<NotificationsPage />} />
          <Route path="/notifications" element={<NotificationsPage />} />
          <Route path="/reports" element={<Navigate to="/analytics" replace />} />
          <Route path="/analytics" element={<AnalyticsPage />} />
          <Route path="/settings" element={<AdminSettingsPage />} />

          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </AdminLayout>
    </VerificationProvider>
  )
}
