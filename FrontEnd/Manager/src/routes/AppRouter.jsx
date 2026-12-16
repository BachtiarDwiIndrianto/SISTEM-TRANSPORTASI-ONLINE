import { useEffect } from 'react';
import { BrowserRouter, Link, Navigate, Route, Routes, useLocation } from 'react-router-dom';
import { WebShell } from '../components/WebShell';
import { ManagerDashboardPage } from '../pages/ManagerDashboardPage';
import { ManagerFoundationPage } from '../pages/ManagerFoundationPage';
import { ManagerLoginPage } from '../pages/ManagerLoginPage';
import { ManagerOperationsAnalyticsPage } from '../pages/ManagerOperationsAnalyticsPage';
import { ManagerDriverAnalyticsPage } from '../pages/ManagerDriverAnalyticsPage';
import { ManagerCustomerAnalyticsPage } from '../pages/ManagerCustomerAnalyticsPage';
import { ManagerRevenueReportPage } from '../pages/ManagerRevenueReportPage';
import { ManagerCompanyReportPage } from '../pages/ManagerCompanyReportPage';
import { NotFoundState } from '../components/StateViews';
import { MANAGER_NAV_GROUPS, MANAGER_ROUTES } from './managerRoutes';

export function AppRouter() {
  return (
    <BrowserRouter>
      <RouteFocusManager />
      <Routes>
        <Route path="/" element={<Navigate to="/dashboard" replace />} />
        <Route path="/login" element={<ManagerLoginPage />} />
        {MANAGER_ROUTES.filter((screen) => screen.inShell && screen.path).map((screen) => (
          <Route key={screen.code} path={screen.path} element={
            <WebShell brandTitle="Manajer OJEK ONLINE" brandShort="MG" navGroups={MANAGER_NAV_GROUPS}>
              {screen.path === '/dashboard' ? <ManagerDashboardPage /> : screen.code === 'MGR-003' ? <ManagerOperationsAnalyticsPage /> : screen.code === 'MGR-004' ? <ManagerDriverAnalyticsPage /> : screen.code === 'MGR-005' ? <ManagerCustomerAnalyticsPage /> : screen.code === 'MGR-006' ? <ManagerRevenueReportPage /> : screen.code === 'MGR-007' ? <ManagerCompanyReportPage /> : <ManagerFoundationPage screen={screen} />}
            </WebShell>
          } />
        ))}
        <Route path="*" element={<NotFoundPage />} />
      </Routes>
    </BrowserRouter>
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
