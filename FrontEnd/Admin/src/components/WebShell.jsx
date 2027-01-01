import { useEffect, useRef, useState } from 'react';
import { Link, matchPath, NavLink, useLocation, useNavigate } from 'react-router-dom';
import { ADMIN_ROUTES } from '../routes/adminRoutes';
import { BackendConnectionStatus } from './BackendConnectionStatus';
import { StatusBadge } from './StatusBadge';
import { useAuth } from '../state/AuthContext';

function getVisibleDrawerControls(drawer) {
  return Array.from(drawer?.querySelectorAll('a[href], button:not([disabled])') || []).filter(
    (element) => element.getClientRects().length > 0
  );
}

function getInitials(name) {
  const parts = String(name || '')
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (parts.length === 0) return 'AD';
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
}

export function OjekBrandEmblem({ inverse = false }) {
  return (
    <span className={`stitch-brand-emblem ${inverse ? 'is-inverse' : ''}`} aria-hidden="true">
      <svg width="20" height="20" viewBox="0 0 24 24" fill="none">
        <path
          d="M5 17L12 4L19 17H15.2L12 10.8L8.8 17H5Z"
          fill={inverse ? '#162B4D' : '#FFFFFF'}
        />
        <circle cx="12" cy="17.5" r="2.5" fill="#D97706" />
      </svg>
    </span>
  );
}

export function WebShell({ brandTitle, navGroups, extraBadges, children }) {
  const [collapsed, setCollapsed] = useState(false);
  const [isMobileViewport, setIsMobileViewport] = useState(
    () => window.matchMedia('(max-width: 1023px)').matches,
  );
  const [mobileOpen, setMobileOpen] = useState(false);
  const drawerRef = useRef(null);
  const closeDrawerRef = useRef(null);
  const menuBtnRef = useRef(null);
  const desktopCollapseBtnRef = useRef(null);
  const location = useLocation();
  const navigate = useNavigate();
  const { session, logout } = useAuth();
  const currentScreen = ADMIN_ROUTES.find(
    (screen) => matchPath({ path: screen.path, end: true }, location.pathname) !== null
  );
  const userName = session?.user?.name || 'Admin Operasional';
  const initials = getInitials(userName);

  async function handleLogout() {
    await logout();
    navigate('/login', { replace: true });
  }

  useEffect(() => {
    const viewport = window.matchMedia('(max-width: 1023px)');

    function onViewportChange(event) {
      const activeElement = document.activeElement;
      const focusWasInDrawer = drawerRef.current?.contains(activeElement);
      const focusWasOnMenu = menuBtnRef.current === activeElement;

      setIsMobileViewport(event.matches);
      setMobileOpen(false);
      if (event.matches && (focusWasInDrawer || focusWasOnMenu)) {
        menuBtnRef.current?.focus();
      } else if (!event.matches && (focusWasInDrawer || focusWasOnMenu)) {
        desktopCollapseBtnRef.current?.focus();
      }
    }

    viewport.addEventListener('change', onViewportChange);
    return () => viewport.removeEventListener('change', onViewportChange);
  }, []);

  useEffect(() => {
    if (!mobileOpen) return undefined;

    closeDrawerRef.current?.focus();

    function onKeyDown(event) {
      if (event.key === 'Escape') {
        event.preventDefault();
        setMobileOpen(false);
        menuBtnRef.current?.focus();
        return;
      }

      if (event.key !== 'Tab') return;
      const controls = getVisibleDrawerControls(drawerRef.current);
      const first = controls[0];
      const last = controls.at(-1);
      if (!first || !last) {
        event.preventDefault();
      } else if (event.shiftKey && document.activeElement === first) {
        event.preventDefault();
        last.focus();
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault();
        first.focus();
      }
    }

    document.addEventListener('keydown', onKeyDown);
    return () => document.removeEventListener('keydown', onKeyDown);
  }, [mobileOpen]);

  return (
    <div className="web-shell">
      <div
        className={`mobile-drawer-backdrop ${mobileOpen ? 'is-open' : ''}`}
        aria-hidden="true"
        onClick={() => {
          setMobileOpen(false);
          menuBtnRef.current?.focus();
        }}
      />

      <aside
        ref={drawerRef}
        className={`web-sidebar ${collapsed ? 'is-collapsed' : ''} ${
          mobileOpen ? 'is-mobile-open' : ''
        }`}
        aria-label={mobileOpen ? 'Menu navigasi Admin' : 'Navigasi Admin'}
        role={mobileOpen ? 'dialog' : undefined}
        aria-modal={mobileOpen ? 'true' : undefined}
        aria-hidden={isMobileViewport && !mobileOpen ? true : undefined}
        inert={isMobileViewport && !mobileOpen}
      >
        <div className="web-sidebar-header">
          <Link to="/dashboard" className="web-brand" aria-label="Dashboard Admin OJEK ONLINE">
            <OjekBrandEmblem />
            {!collapsed ? <span className="web-brand-title">{brandTitle}</span> : null}
          </Link>

          <button
            type="button"
            className="btn btn-ghost desktop-collapse-btn"
            aria-expanded={!collapsed}
            aria-controls="admin-primary-navigation"
            ref={desktopCollapseBtnRef}
            aria-label={collapsed ? 'Perluas sidebar' : 'Ciutkan sidebar'}
            onClick={() => setCollapsed((previous) => !previous)}
          >
            {collapsed ? '>>' : '<<'}
          </button>

          {mobileOpen ? (
            <button
              ref={closeDrawerRef}
              type="button"
              className="btn btn-ghost mobile-menu-btn mobile-close-btn"
              onClick={() => {
                setMobileOpen(false);
                menuBtnRef.current?.focus();
              }}
              aria-label="Tutup menu navigasi"
            >
              Tutup
            </button>
          ) : null}
        </div>

        <nav id="admin-primary-navigation" className="web-nav-scroll" aria-label="Halaman Admin">
          {navGroups.map((group) => (
            <section className="web-nav-group" key={group.label} aria-label={group.label}>
              {!collapsed ? <h2 className="web-nav-group-label">{group.label}</h2> : null}
              <ul className="web-nav-list">
                {group.items.map((item) => {
                  const isActive =
                    matchPath({ path: item.path, end: true }, location.pathname) !== null;

                  return (
                    <li key={item.path}>
                      <Link
                        to={item.path}
                        title={item.title}
                        aria-label={`${item.matrixAlias} · ${item.title}`}
                        aria-current={isActive ? 'page' : undefined}
                        onClick={() => {
                          if (mobileOpen) menuBtnRef.current?.focus();
                          setMobileOpen(false);
                        }}
                        className={`web-nav-link ${isActive ? 'is-active' : ''}`}
                      >
                        <span className="web-nav-index" aria-hidden="true">
                          {item.matrixAlias.slice(4)}
                        </span>
                        {!collapsed ? <span className="web-nav-text">{item.navLabel}</span> : null}
                      </Link>
                    </li>
                  );
                })}
              </ul>
            </section>
          ))}
        </nav>

        {!collapsed ? (
          <div className="web-sidebar-footer">
            <span>Akses diaudit · TD-29</span>
          </div>
        ) : null}
      </aside>

      <div className="web-main-wrap">
        <header className="web-topbar">
          <div className="web-topbar-left">
            <button
              ref={menuBtnRef}
              type="button"
              className="btn btn-ghost mobile-menu-btn"
              aria-expanded={mobileOpen}
              aria-controls="admin-primary-navigation"
              onClick={() => setMobileOpen(true)}
            >
              Menu
            </button>
            <div className="web-topbar-identity">
              <strong>OJEK ONLINE</strong>
              <span>Portal Admin</span>
            </div>
            <StatusBadge label="Sesi Admin" tone="info" prefix="[Backend]" />
            {session?.simulationMode ? <StatusBadge label="Data simulasi lokal" tone="warning" prefix="[Lokal]" /> : null}
            {extraBadges}
          </div>

          <div className="web-topbar-right">
            <NavLink to="/notifications" className="btn btn-ghost">
              Notifikasi
            </NavLink>
            <NavLink to="/profile" className="web-user-pill" aria-label={`Profil ${userName}`}>
              <span className="web-user-avatar" aria-hidden="true">{initials}</span>
              <span className="web-user-meta">
                <strong>{userName}</strong>
                <small>Admin Operasional</small>
              </span>
            </NavLink>
            <button type="button" className="btn btn-ghost" onClick={handleLogout}>Keluar</button>
          </div>
        </header>

        <nav className="breadcrumb-nav" aria-label="Breadcrumb">
          <ol>
            <li><Link to="/dashboard">Admin</Link></li>
            <li aria-current="page">{currentScreen?.navLabel || 'Halaman Admin'}</li>
          </ol>
        </nav>

        <main className="web-main">
          <BackendConnectionStatus />
          {children}
        </main>
      </div>
    </div>
  );
}
