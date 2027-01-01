import { useEffect, useLayoutEffect, useRef, useState } from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import { StatusBadge } from './StatusBadge';
import { BackendConnectionStatus } from './BackendConnectionStatus';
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
  if (parts.length === 0) return 'MG';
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

export function WebShell({ brandTitle, navGroups, children }) {
  const navigate = useNavigate();
  const { session, logout } = useAuth();
  const userName = session?.user?.name || 'Manajer Bisnis';
  const initials = getInitials(userName);
  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const [isMobileViewport, setIsMobileViewport] = useState(
    () => window.matchMedia('(max-width: 1023px)').matches
  );
  const drawerRef = useRef(null);
  const closeDrawerRef = useRef(null);
  const menuBtnRef = useRef(null);
  const desktopCollapseBtnRef = useRef(null);
  const drawerOpenRef = useRef(false);
  const pendingFocusRef = useRef(null);
  const lastResponsiveFocusRef = useRef(null);
  const isModalOpen = isMobileViewport && mobileOpen;

  async function handleLogout() {
    await logout();
    navigate('/login', { replace: true });
  }

  useEffect(() => {
    const mediaQuery = window.matchMedia('(max-width: 1023px)');

    function trackFocus(event) {
      if (drawerRef.current?.contains(event.target)) {
        lastResponsiveFocusRef.current = drawerRef;
      } else if (event.target === menuBtnRef.current) {
        lastResponsiveFocusRef.current = menuBtnRef;
      } else if (event.target === desktopCollapseBtnRef.current) {
        lastResponsiveFocusRef.current = desktopCollapseBtnRef;
      } else if (event.target !== document.body && event.target !== document.documentElement) {
        lastResponsiveFocusRef.current = null;
      }
    }

    function onViewportChange(event) {
      const activeElement = document.activeElement;
      const lastFocus = activeElement === document.body
        ? lastResponsiveFocusRef.current
        : null;
      const focusWasInDrawer = drawerRef.current?.contains(activeElement)
        || lastFocus === drawerRef;
      const focusWasOnMenu = menuBtnRef.current === activeElement || lastFocus === menuBtnRef;
      const focusWasOnDesktopControl = desktopCollapseBtnRef.current === activeElement
        || lastFocus === desktopCollapseBtnRef;
      const drawerWasOpen = drawerOpenRef.current;

      drawerOpenRef.current = false;
      setMobileOpen(false);
      setIsMobileViewport(event.matches);

      if (event.matches && (focusWasInDrawer || focusWasOnDesktopControl)) {
        pendingFocusRef.current = menuBtnRef;
      } else if (!event.matches && (focusWasInDrawer || focusWasOnMenu || drawerWasOpen)) {
        pendingFocusRef.current = desktopCollapseBtnRef;
      }
      lastResponsiveFocusRef.current = null;
    }

    document.addEventListener('focusin', trackFocus);
    mediaQuery.addEventListener('change', onViewportChange);
    return () => {
      document.removeEventListener('focusin', trackFocus);
      mediaQuery.removeEventListener('change', onViewportChange);
    };
  }, []);

  useLayoutEffect(() => {
    if (isModalOpen) {
      pendingFocusRef.current = null;
      closeDrawerRef.current?.focus();
      return;
    }

    pendingFocusRef.current?.current?.focus();
    pendingFocusRef.current = null;
  }, [isModalOpen, isMobileViewport, mobileOpen]);

  useEffect(() => {
    if (!isModalOpen) return undefined;

    function closeDrawer() {
      drawerOpenRef.current = false;
      pendingFocusRef.current = menuBtnRef;
      setMobileOpen(false);
    }

    function onKeyDown(event) {
      if (event.key === 'Escape') {
        event.preventDefault();
        closeDrawer();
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

    function onFocusIn(event) {
      if (!drawerOpenRef.current || drawerRef.current?.contains(event.target)) return;
      (getVisibleDrawerControls(drawerRef.current)[0] || closeDrawerRef.current)?.focus();
    }

    document.addEventListener('keydown', onKeyDown);
    document.addEventListener('focusin', onFocusIn);
    return () => {
      document.removeEventListener('keydown', onKeyDown);
      document.removeEventListener('focusin', onFocusIn);
    };
  }, [isModalOpen]);

  function openDrawer() {
    drawerOpenRef.current = true;
    pendingFocusRef.current = null;
    setMobileOpen(true);
  }

  function closeDrawer() {
    drawerOpenRef.current = false;
    pendingFocusRef.current = menuBtnRef;
    setMobileOpen(false);
  }

  return (
    <div className="web-shell">
      <div
        className={`mobile-drawer-backdrop ${isModalOpen ? 'is-open' : ''}`}
        aria-hidden="true"
        onClick={closeDrawer}
      />

      <aside
        ref={drawerRef}
        id="manager-drawer"
        aria-label="Navigasi Manajer"
        aria-hidden={isMobileViewport && !isModalOpen ? true : undefined}
        inert={isMobileViewport && !isModalOpen}
        aria-modal={isModalOpen ? 'true' : undefined}
        role={isModalOpen ? 'dialog' : undefined}
        className={`web-sidebar ${collapsed ? 'is-collapsed' : ''} ${
          isModalOpen ? 'is-mobile-open' : ''
        }`}
      >
        <div className="web-sidebar-header">
          <div className="web-brand">
            <OjekBrandEmblem />
            {!collapsed ? <span className="web-brand-title">{brandTitle}</span> : null}
          </div>

          <button
            type="button"
            className="btn btn-ghost desktop-collapse-btn"
            aria-expanded={!collapsed}
            aria-controls="manager-primary-navigation"
            aria-label={collapsed ? 'Perluas sidebar' : 'Ciutkan sidebar'}
            ref={desktopCollapseBtnRef}
            onClick={() => setCollapsed((prev) => !prev)}
          >
            {collapsed ? '>>' : '<<'}
          </button>

          {isModalOpen ? (
            <button
              ref={closeDrawerRef}
              type="button"
              className="btn btn-ghost mobile-menu-btn mobile-close-btn"
              onClick={closeDrawer}
              aria-label="Tutup menu navigasi"
            >
              Tutup
            </button>
          ) : null}
        </div>

        <nav id="manager-primary-navigation" className="web-nav-scroll" aria-label="Halaman Manajer">
          {navGroups.map((group) => (
            <section className="web-nav-group" key={group.label} aria-label={group.label}>
              {!collapsed ? <h2 className="web-nav-group-label">{group.label}</h2> : null}
              <ul className="web-nav-list">
                {group.items.map((item) => (
                  <li key={item.path}>
                    <NavLink
                      to={item.path}
                      title={item.title}
                      aria-label={`${item.code} · ${item.title}`}
                      onClick={() => {
                        if (isModalOpen) closeDrawer();
                      }}
                      className={({ isActive }) =>
                        `web-nav-link ${isActive ? 'is-active' : ''}`
                      }
                    >
                      <span aria-hidden="true" className="web-nav-index">{item.shortCode}</span>
                      {!collapsed ? <span className="web-nav-text">{item.navLabel}</span> : null}
                    </NavLink>
                  </li>
                ))}
              </ul>
            </section>
          ))}
        </nav>

        {!collapsed ? (
          <div className="web-sidebar-footer">
            <span>Data Agregat Non-PII</span>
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
              aria-expanded={isModalOpen}
              aria-controls="manager-drawer"
              onClick={openDrawer}
            >
              Menu
            </button>
            <StatusBadge label="Mode Baca (Read-Only)" tone="info" prefix="[Read-Only]" />
            {session?.simulationMode ? <StatusBadge label="Data simulasi lokal" tone="warning" prefix="[Lokal]" /> : null}
          </div>

          <div className="web-topbar-right">
            <NavLink to="/notifications" className="btn btn-ghost">Notifikasi</NavLink>
            <NavLink to="/profile" className="web-user-pill" aria-label={`Profil ${userName}`}>
              <span className="web-user-avatar" aria-hidden="true">{initials}</span>
              <span className="web-user-meta">
                <strong>{userName}</strong>
                <small>Manajer Bisnis</small>
              </span>
            </NavLink>
            <button type="button" className="btn btn-ghost" onClick={handleLogout}>Keluar</button>
          </div>
        </header>


        <main className="web-main">
          <BackendConnectionStatus />
          {children}
        </main>
      </div>
    </div>
  );
}
