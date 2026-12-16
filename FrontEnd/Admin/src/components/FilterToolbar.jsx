export function FilterToolbar({
  searchId = 'admin-filter-search',
  searchLabel = 'Cari data',
  searchValue,
  onSearchChange,
  placeholder = 'Ketik kata kunci...',
  onReset,
}) {
  return (
    <div
      className="card"
      style={{
        display: 'flex',
        flexWrap: 'wrap',
        alignItems: 'flex-end',
        gap: '12px',
      }}
    >
      <div className="field-group" style={{ flex: '1 1 240px' }}>
        <label className="field-label" htmlFor={searchId}>
          {searchLabel}
        </label>
        <input
          id={searchId}
          type="search"
          className="field-input"
          value={searchValue}
          onChange={(event) => onSearchChange(event.target.value)}
          placeholder={placeholder}
        />
      </div>
      {onReset ? (
        <button type="button" className="btn btn-ghost" onClick={onReset}>
          Reset filter
        </button>
      ) : null}
    </div>
  );
}
