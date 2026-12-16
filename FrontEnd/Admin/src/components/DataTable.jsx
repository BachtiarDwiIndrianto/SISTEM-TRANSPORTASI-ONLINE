export function DataTable({ caption, columns, rows, emptyMessage }) {
  return (
    <div
      className="table-wrap"
      role="region"
      aria-label={caption || 'Tabel DEMO'}
      tabIndex={0}
    >
      <table className="data-table">
        {caption ? <caption className="sr-only">{caption}</caption> : null}
        <thead>
          <tr>
            {columns.map((col) => (
              <th
                key={col.key}
                scope="col"
                className={col.numeric ? 'is-numeric' : undefined}
              >
                {col.label}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.length === 0 ? (
            <tr>
              <td colSpan={columns.length}>{emptyMessage || 'Belum ada baris data.'}</td>
            </tr>
          ) : (
            rows.map((row, idx) => (
              <tr key={row.id ?? idx}>
                {columns.map((col) => (
                  <td
                    key={col.key}
                    className={col.numeric ? 'is-numeric tabular-nums' : undefined}
                  >
                    {col.render ? col.render(row) : row[col.key]}
                  </td>
                ))}
              </tr>
            ))
          )}
        </tbody>
      </table>
    </div>
  );
}
