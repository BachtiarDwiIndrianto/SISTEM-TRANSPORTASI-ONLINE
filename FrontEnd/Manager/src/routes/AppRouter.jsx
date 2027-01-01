import { useEffect } from 'react';
import { BrowserRouter, Link, Navigate, Route, Routes, useLocation } from 'react-router-dom';
import { WebShell } from '../components/WebShell';
import { ManagerDashboardPage } from '../pages/ManagerDashboardPage';
import { ManagerFoundationPage } from '../pages/ManagerFoundationPage';
import { ManagerLoginPage } from '../pages/ManagerLoginPage';
import { ManagerOperationsAnalyticsPage } from '../pages/ManagerOperationsAnalyticsPage';
import { ManagerWarehousePage } from '../pages/ManagerWarehousePage';
import {
  ManagerCompanyReportPage,
  ManagerAreaPreSawPage,
  ManagerAreaPriorityPage,
  ManagerDriverRatingAnalyticsPage as ManagerDriverAnalyticsPage,
  ManagerMerchantAnalyticsPage,
  ManagerPromoAnalyticsPage,
  ManagerRevenueReportPage,
} from '../pages/ManagerLiveAnalyticsPages';
import { ManagerNotificationsReadPage as ManagerNotificationsPage } from '../pages/ManagerNotificationsReadPage';
import { ManagerCustomerRetentionAnalyticsPage as ManagerCustomerAnalyticsPage } from '../pages/ManagerLiveAnalyticsPages';
import { ManagerProfilePage } from '../pages/ManagerProfilePage';
import { ManagerSupportEventsPage } from '../pages/ManagerSupportEventsPage';
import { NotFoundState } from '../components/StateViews';
import { AuthProvider, useAuth } from '../state/AuthContext';
import { MANAGER_NAV_GROUPS, MANAGER_ROUTES } from './managerRoutes';

function RequireSession({ children }) {
  const { session, isAuthenticated } = useAuth();
  const location = useLocation();

  if (!isAuthenticated || session?.user?.role !== 'manager') {
    return <Navigate to="/login" replace state={{ from: location.pathname }} />;
  }

  return children;
}

export function AppRouter() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <RouteFocusManager />
        <Routes>
          <Route path="/" element={<Navigate to="/dashboard" replace />} />
          <Route path="/login" element={<ManagerLoginPage />} />
          {MANAGER_ROUTES.filter((screen) => screen.inShell && screen.path).map((screen) => (
            <Route key={screen.code} path={screen.path} element={
              <RequireSession>
                <WebShell brandTitle="Manajer OJEK ONLINE" brandShort="MG" navGroups={MANAGER_NAV_GROUPS}>
                  {screen.path === '/dashboard' ? <ManagerDashboardPage /> : screen.path === '/profile' ? <ManagerProfilePage /> : screen.code === 'MGR-003' ? <ManagerOperationsAnalyticsPage /> : screen.code === 'MGR-013' ? <ManagerWarehousePage /> : screen.code === 'MGR-004' ? <ManagerDriverAnalyticsPage /> : screen.code === 'MGR-005' ? <ManagerCustomerAnalyticsPage /> : screen.code === 'MGR-006' ? <ManagerRevenueReportPage /> : screen.code === 'MGR-007' ? <ManagerCompanyReportPage /> : screen.code === 'MGR-008' ? <ManagerNotificationsPage /> : screen.code === 'MGR-010' ? <ManagerMerchantAnalyticsPage /> : screen.code === 'MGR-011' ? <ManagerSupportEventsPage /> : screen.code === 'MGR-012' ? <ManagerPromoAnalyticsPage /> : screen.code === 'MGR-014' ? <ManagerAreaPriorityPage /> : screen.code === 'MGR-015' ? <ManagerAreaPreSawPage /> : <ManagerFoundationPage screen={screen} />}
                </WebShell>
              </RequireSession>
            } />
          ))}
          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}

function RouteFocusManager() {
  const location = useLocation();
  useEffect(() => {
    document.querySelector('main h1[tabindex="-1"]')?.focus();
  }, [location.pathname]);
  return null;
}

function NotFoundPage() {
  return (
    <WebShell brandTitle="Manajer OJEK ONLINE" brandShort="MG" navGroups={MANAGER_NAV_GROUPS}>
      <NotFoundState>
        <Link className="btn btn-primary" to="/dashboard">Kembali ke Dashboard</Link>
      </NotFoundState>
    </WebShell>
  );
}
