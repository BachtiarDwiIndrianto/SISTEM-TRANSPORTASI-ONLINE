const FORMULA_PREFIX = /^(?:[\s\p{Cc}]*[=+\-@]|[\p{Cc} \f\v]*[\t\r\n])/u;
const INVALID_FILENAME_CHARACTERS = /[<>:"/\\|?*\p{Cc}]/gu;
const WINDOWS_RESERVED_NAME = /^(?:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\..*)?$/iu;

function assertColumns(columns) {
  if (!Array.isArray(columns) || columns.length === 0) {
    throw new TypeError('Kolom CSV harus berupa array yang tidak kosong.');
  }

  const keys = new Set();

  for (const column of columns) {
    if (!column || typeof column !== 'object' || Array.isArray(column)) {
      throw new TypeError('Setiap kolom CSV harus berupa objek konfigurasi.');
    }
    if (typeof column.key !== 'string' || column.key.trim() === '') {
      throw new TypeError('Setiap kolom CSV harus memiliki key string yang valid.');
    }
    if (typeof column.label !== 'string' || column.label.trim() === '') {
      throw new TypeError(`Kolom "${column.key}" harus memiliki label string yang valid.`);
    }
    if (column.type !== 'text' && column.type !== 'number') {
      throw new TypeError(`Tipe kolom "${column.key}" harus "text" atau "number".`);
    }
    if (keys.has(column.key)) {
      throw new TypeError(`Key kolom CSV duplikat: "${column.key}".`);
    }
    keys.add(column.key);
  }

  return keys;
}

function escapeCell(value, type, label) {
  if (value === null || value === undefined) return '';

  let text;
  if (type === 'number') {
    if (typeof value !== 'number' || !Number.isFinite(value)) {
      throw new TypeError(`Nilai kolom numerik "${label}" harus berupa angka finite atau kosong.`);
    }
    text = String(value);
  } else {
    if (typeof value !== 'string') {
      throw new TypeError(`Nilai kolom teks "${label}" harus berupa string atau kosong.`);
    }
    text = FORMULA_PREFIX.test(value) ? `'${value}` : value;
  }

  return /[",\r\n]/u.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

function assertRow(row, keys, rowIndex) {
  if (!row || typeof row !== 'object' || Array.isArray(row)) {
    throw new TypeError(`Baris CSV ke-${rowIndex + 1} harus berupa objek.`);
  }

  const rowKeys = Object.keys(row);
  const missing = [...keys].filter((key) => !Object.hasOwn(row, key));
  const extra = rowKeys.filter((key) => !keys.has(key));

  if (missing.length || extra.length) {
    const details = [
      missing.length ? `field hilang: ${missing.join(', ')}` : '',
      extra.length ? `field tidak terdaftar: ${extra.join(', ')}` : '',
    ].filter(Boolean).join('; ');
    throw new TypeError(`Struktur baris CSV ke-${rowIndex + 1} tidak sesuai konfigurasi (${details}).`);
  }
}

export function serializeCsv({ columns, rows }) {
  const keys = assertColumns(columns);
  if (!Array.isArray(rows)) {
    throw new TypeError('Baris CSV harus berupa array.');
  }

  const lines = [columns.map(({ label }) => escapeCell(label, 'text', label)).join(',')];

  rows.forEach((row, rowIndex) => {
    assertRow(row, keys, rowIndex);
    lines.push(columns.map(({ key, type, label }) => escapeCell(row[key], type, label)).join(','));
  });

  return `${lines.join('\r\n')}\r\n`;
}

export function createCsvBlob(dataset) {
  return new Blob([serializeCsv(dataset)], { type: 'text/csv;charset=utf-8' });
}

export function createSafeCsvFilename(filename) {
  if (typeof filename !== 'string' || filename.trim() === '') {
    throw new TypeError('Nama file CSV harus berupa string yang tidak kosong.');
  }

  let safeName = filename
    .normalize('NFC')
    .replace(INVALID_FILENAME_CHARACTERS, '_')
    .trim()
    .replace(/[. ]+$/u, '')
    .replace(/\s+/gu, '_');

  if (safeName.toLowerCase().endsWith('.csv')) {
    safeName = safeName.slice(0, -4);
  }
  safeName = safeName.replace(/[. ]+$/u, '');
  if (!safeName) throw new TypeError('Nama file CSV tidak memiliki karakter yang dapat digunakan.');
  if (WINDOWS_RESERVED_NAME.test(safeName)) safeName = `_${safeName}`;

  return `${safeName}.csv`;
}
