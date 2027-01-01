const FORMULA_PREFIX = /^[\s\p{Cc}]*[=+\-@]/u;

function escapeCell(value, numeric = false) {
  if (value === null || value === undefined) return '';
  let text;
  if (numeric) {
    const number = Number(value);
    if (!Number.isFinite(number)) return '';
    text = String(number);
  } else {
    text = String(value);
    if (FORMULA_PREFIX.test(text)) text = `'${text}`;
  }
  return /[",\r\n]/u.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

export function serializeCsv(headers, rows, numericColumns = []) {
  const numeric = new Set(numericColumns);
  const lines = [headers.map((header) => escapeCell(header)).join(',')];
  for (const row of rows) {
    lines.push(row.map((value, index) => escapeCell(value, numeric.has(index))).join(','));
  }
  return `${lines.join('\r\n')}\r\n`;
}

export function downloadCsv(filename, headers, rows, numericColumns = []) {
  const blob = new Blob([`\uFEFF${serializeCsv(headers, rows, numericColumns)}`], { type: 'text/csv;charset=utf-8' });
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement('a');
  anchor.href = url;
  anchor.download = filename;
  anchor.click();
  window.setTimeout(() => URL.revokeObjectURL(url), 0);
}
