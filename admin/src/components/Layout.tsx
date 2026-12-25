import { NavLink, Outlet } from 'react-router-dom';

import { useAuth } from '../context/AuthContext';

const navSections = [
  {
    title: 'Overview',
    items: [{ to: '/', label: 'Dashboard', end: true }],
  },
  {
    title: 'People',
    items: [
      { to: '/buyers', label: 'Buyers', end: true },
      { to: '/sellers', label: 'Sellers', end: true },
    ],
  },
  {
    title: 'Marketplace',
    items: [
      { to: '/listings/for-sale', label: 'For sale', end: true },
      { to: '/rentals', label: 'Rentals', end: true },
      { to: '/listings', label: 'All listings', end: true },
    ],
  },
  {
    title: 'Communication',
    items: [{ to: '/chats', label: 'Chats', end: true }],
  },
  {
    title: 'System',
    items: [{ to: '/settings', label: 'Settings', end: true }],
  },
];

export function Layout() {
  const { profile, signOut } = useAuth();
  const subtitle = profile?.email ?? profile?.full_name ?? 'Moderator';

  return (
    <div className="app">
      <aside className="sidebar">
        <div className="sidebar-brand">
          <span className="sidebar-logo">AgriWheel</span>
          <span className="sidebar-tag">Admin</span>
        </div>
        <nav className="sidebar-nav">
          {navSections.map((section) => (
            <div key={section.title} className="sidebar-section">
              <p className="sidebar-section-title">{section.title}</p>
              {section.items.map((item) => (
                <NavLink
                  key={item.to}
                  to={item.to}
                  end={item.end}
                  className={({ isActive }) => (isActive ? 'sidebar-link active' : 'sidebar-link')}
                >
                  {item.label}
                </NavLink>
              ))}
            </div>
          ))}
        </nav>
        <div className="sidebar-foot">
          <p className="sidebar-user" title={profile?.id}>
            {subtitle}
          </p>
          <button type="button" className="btn btn-secondary btn-sm btn-block" onClick={() => signOut()}>
            Log out
          </button>
        </div>
      </aside>
      <main className="main-panel">
        <Outlet />
      </main>
    </div>
  );
}
