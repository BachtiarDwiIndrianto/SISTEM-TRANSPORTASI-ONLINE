import { useEffect, useRef, useState } from 'react';
import { Link, matchPath, NavLink, useLocation } from 'react-router-dom';
import { ADMIN_ROUTES } from '../routes/adminRoutes';
import { OfflineStrip } from './StateViews';
import { StatusBadge } from './StatusBadge';

function getVisibleDrawerControls(drawer) {
  return Array.from(drawer?.querySelectorAll('a[href], button:not([disabled])') || []).filter(
    (element) => element.getClientRects().length > 0
  );
}

export function WebShell({ brandTitle, brandShort, navGroups, extraBadges, children }) {
  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const [isOfflineDemo, setIsOfflineDemo] = useState(false);
  const drawerRef = useRef(null);
  const closeDrawerRef = useRef(null);
  const menuBtnRef = useRef(null);
  const location = useLocation();
  const currentScreen = ADMIN_ROUTES.find(
    (screen) => matchPath({ path: screen.path, end: true }, location.pathname) !== null
  );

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
      />

      <aside
        ref={drawerRef}
        className={`web-sidebar ${collapsed ? 'is-collapsed' : ''} ${
          mobileOpen ? 'is-mobile-open' : ''
        }`}
        aria-label={mobileOpen ? 'Menu navigasi Admin' : 'Navigasi Admin'}
        role={mobileOpen ? 'dialog' : undefined}
        aria-modal={mobileOpen ? 'true' : undefined}
      >
        <div className="web-sidebar-header">
          <Link to="/dashboard" className="web-brand" aria-label="Dashboard Admin OJEK ONLINE">
            <span className="web-brand-mark" aria-hidden="true">
              {brandShort}
            </span>
            {!collapsed ? <span className="web-brand-title">{brandTitle}</span> : null}
          </Link>

          <button
            type="button"
            className="btn btn-ghost desktop-collapse-btn"
            aria-expanded={!collapsed}
            aria-controls="admin-primary-navigation"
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
                        to={item.samplePath || item.path}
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
              <span>Admin</span>
            </div>
            <StatusBadge label="Mode lokal" tone="warning" prefix="[DEMO]" />
            {extraBadges}
          </div>

          <div className="web-topbar-right">
            <button
              type="button"
              className={`btn-chip ${isOfflineDemo ? 'is-selected' : ''}`}
              aria-pressed={isOfflineDemo}
              onClick={() => setIsOfflineDemo((previous) => !previous)}
            >
              {isOfflineDemo ? 'DEMO · Simulasi offline aktif' : 'DEMO · Simulasikan offline'}
            </button>
            <NavLink to="/notifications" className="btn btn-ghost">
              Notifikasi
            </NavLink>
            <NavLink to="/profile" className="btn btn-ghost">
              Profil
            </NavLink>
          </div>
        </header>

        <nav className="breadcrumb-nav" aria-label="Breadcrumb">
          <ol>
            <li><Link to="/dashboard">Admin</Link></li>
            <li aria-current="page">{currentScreen?.navLabel || 'Halaman Admin'}</li>
          </ol>
        </nav>

        {isOfflineDemo ? (
          <OfflineStrip message="DEMO · State offline antarmuka aktif. Tidak ada koneksi server atau data stale operasional." />
        ) : null}

        <main className="web-main">{children}</main>
      </div>
    </div>
  );
}
