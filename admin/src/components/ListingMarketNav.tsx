import { NavLink } from 'react-router-dom';

const tabs = [
  { to: '/listings/for-sale', label: 'For sale', end: false },
  { to: '/rentals', label: 'Rentals', end: true },
  { to: '/listings', label: 'All listings', end: true },
];

export function ListingMarketNav() {
  return (
    <nav className="market-nav" aria-label="Listing type">
      {tabs.map((t) => (
        <NavLink
          key={t.to}
          to={t.to}
          end={t.end}
          className={({ isActive }) => (isActive ? 'market-nav-link active' : 'market-nav-link')}
        >
          <span className="market-nav-label">{t.label}</span>
        </NavLink>
      ))}
    </nav>
  );
}