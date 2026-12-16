import { Link } from 'react-router-dom';
import { MANAGER_ROUTES } from '../routes/managerRoutes';

export function PageHeader({ title, description, eyebrow, actions }) {
  return (
    <header className="page-header">
      <div className="page-header-copy">
        {eyebrow ? <p className="page-eyebrow">{eyebrow}</p> : null}
        <h1 className="page-title" tabIndex={-1}>{title}</h1>
        {description ? <p className="page-subtitle">{description}</p> : null}
      </div>
      {actions ? <div className="page-header-actions">{actions}</div> : null}
    </header>
  );
}

export function Breadcrumbs({ items = [] }) {
  return (
    <nav className="breadcrumbs" aria-label="Jejak navigasi">
      <ol>
        {items.length ? <li><Link to="/dashboard">Dashboard</Link></li> : <li><span aria-current="page">Dashboard</span></li>}
        {items.map((item, index) => {
          const isCurrent = index === items.length - 1;
          const route = MANAGER_ROUTES.find((screen) => screen.title === item.label);
          return (
            <li key={`${item.label}-${index}`}>
              {isCurrent || !route?.path ? (
                <span aria-current={isCurrent ? 'page' : undefined}>{item.label}</span>
              ) : <Link to={route.path}>{item.label}</Link>}
            </li>
          );
        })}
      </ol>
    </nav>
  );
}

export function SectionHeader({ title, description, actions, level = 2, titleId }) {
  const Heading = `h${Math.min(6, Math.max(2, level))}`;
  return (
    <header className="section-header">
      <div>
        <Heading id={titleId}>{title}</Heading>
        {description ? <p className="page-subtitle">{description}</p> : null}
      </div>
      {actions ? <div className="section-header-actions">{actions}</div> : null}
    </header>
  );
}

export function SummaryCard({ label, value, detail, tone = 'neutral' }) {
  return (
    <article className={`summary-card summary-card-${tone}`}>
      <h3>{label}</h3>
      <p className="summary-card-value">{value}</p>
      {detail ? <p className="summary-card-detail">{detail}</p> : null}
    </article>
  );
}

export function SearchField({ id, label, value, onChange, placeholder = 'Cari...' }) {
  return (
    <div className="field-group search-field">
      <label className="field-label" htmlFor={id}>{label}</label>
      <input
        id={id}
        type="search"
        className="field-input"
        value={value}
        onChange={(event) => onChange(event.target.value)}
        placeholder={placeholder}
      />
    </div>
  );
}

export function FilterBar({ children, onReset, resetLabel = 'Reset filter', label = 'Filter lokal' }) {
  return (
    <div className="filter-bar" role="group" aria-label={label}>
      {children}
      {onReset ? <button type="button" className="btn btn-ghost" onClick={onReset}>{resetLabel}</button> : null}
    </div>
  );
}
