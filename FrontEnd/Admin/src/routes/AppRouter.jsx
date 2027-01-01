import { useEffect, useRef } from 'react';
import { BrowserRouter, Link, Navigate, Route, Routes, useLocation } from 'react-router-dom';
import { WebShell } from '../components/WebShell';
import { AuthProvider, useAuth } from '../state/AuthContext';
import { AdminDashboardPage } from '../pages/AdminMonitoringPages';
import { AdminFoundationPage } from '../pages/AdminFoundationPage';
import { AdminLoginPage } from '../pages/AdminLoginPage';
import {
  AdminOrdersPage,
} from '../pages/AdminMonitoringPages';
import {
  AdminCashPaymentsPage,
  AdminCustomerDetailPage,
  AdminCustomersPage,
  AdminDriverDetailPage,
  AdminDriversPage,
  AdminMenusPage,
  AdminMerchantsPage,
  AdminNotificationsPage,
  AdminOrderDetailPage,
  AdminPromotionsPage,
  AdminReportsPage,
  AdminServicesPricingPage,
} from '../pages/AdminOperationalPages';
import { AdminComplaintsPage } from '../pages/AdminOperationalPages';
import { AdminProfilePage } from '../pages/AdminProfilePage';
import { AdminDecisionSupportPage, AdminPreSawDataPage } from '../pages/AdminDecisionSupportPage';
import { ADMIN_NAV_GROUPS, ADMIN_ROUTES } from './adminRoutes';

function AdminScreen({ screen, children }) {
  return (
    <WebShell
      brandTitle="Admin OJEK ONLINE"
      brandShort="AD"
      navGroups={ADMIN_NAV_GROUPS}
    >
      {children || <AdminFoundationPage screen={screen} />}
    </WebShell>
  );
}

function NotFoundPage() {
  return (
    <main className="not-found-page">
      <div className="card not-found-card">
        <p className="page-subtitle">Admin · halaman tidak ditemukan</p>
        <h1 className="page-title" tabIndex={-1}>Halaman tidak ditemukan</h1>
        <p className="page-subtitle">
          Rute ini tidak termasuk dalam 18 screen produksi Admin.
        </p>
        <Link to="/dashboard" className="btn btn-primary">
          Kembali ke Dashboard
        </Link>
      </div>
    </main>
  );
}

function RequireSession({ children }) {
  const { session, isAuthenticated } = useAuth();
  const location = useLocation();

  if (!isAuthenticated || session?.user?.role !== 'admin') {
    return <Navigate to="/login" replace state={{ from: location.pathname }} />;
  }

  return children;
}

function RouteFocusManager() {
  const { pathname } = useLocation();
  const previousPath = useRef(pathname);

  useEffect(() => {
    if (previousPath.current === pathname) return;
    previousPath.current = pathname;
    document.querySelector('main h1[tabindex="-1"]')?.focus();
  }, [pathname]);

  return null;
}

export function AppRouter() {
  const dashboard = ADMIN_ROUTES.find((screen) => screen.path === '/dashboard');

  function renderScreen(screen) {
    switch (screen.path) {
      case '/customers': return <AdminCustomersPage screen={screen} />;
      case '/customers/:userId': return <AdminCustomerDetailPage screen={screen} />;
      case '/drivers': return <AdminDriversPage screen={screen} />;
      case '/drivers/:driverId': return <AdminDriverDetailPage screen={screen} />;
      case '/orders': return <AdminOrdersPage screen={screen} />;
      case '/orders/:orderId': return <AdminOrderDetailPage screen={screen} />;
      case '/reports': return <AdminReportsPage screen={screen} />;
      case '/payments': return <AdminCashPaymentsPage screen={screen} />;
      case '/notifications': return <AdminNotificationsPage screen={screen} />;
      case '/profile': return <AdminProfilePage />;
      case '/services-pricing': return <AdminServicesPricingPage screen={screen} />;
      case '/complaints': return <AdminComplaintsPage screen={screen} />;
      case '/merchants': return <AdminMerchantsPage screen={screen} />;
      case '/menus': return <AdminMenusPage screen={screen} />;
      case '/promotions': return <AdminPromotionsPage screen={screen} />;
      case '/pre-saw-data': return <AdminPreSawDataPage screen={screen} />;
      case '/decision-support': return <AdminDecisionSupportPage screen={screen} />;
      default: return null;
    }
  }

  return (
    <AuthProvider>
      <BrowserRouter>
        <RouteFocusManager />
        <Routes>
          <Route path="/" element={<Navigate to="/dashboard" replace />} />
          <Route path="/login" element={<AdminLoginPage />} />
          <Route
            path="/dashboard"
            element={
              <RequireSession>
                <AdminScreen screen={dashboard}>
                  <AdminDashboardPage screen={dashboard} />
                </AdminScreen>
              </RequireSession>
            }
          />
          {ADMIN_ROUTES.filter((screen) => !['/login', '/dashboard'].includes(screen.path)).map(
            (screen) => (
              <Route
                key={screen.matrixAlias}
                path={screen.path}
                element={
                  <RequireSession>
                    <AdminScreen screen={screen}>
                      {renderScreen(screen)}
                    </AdminScreen>
                  </RequireSession>
                }
              />
            )
          )}
          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}
