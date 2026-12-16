import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { createCsvBlob, createSafeCsvFilename, serializeCsv } from './csv.js';

const columns = [
  { key: 'name', label: 'Name', type: 'text' },
  { key: 'value', label: 'Value', type: 'number' },
];

describe('serializeCsv', () => {
  it('keeps configured header and column order', () => {
    assert.equal(serializeCsv({ columns, rows: [{ value: 8, name: 'Item' }] }), 'Name,Value\r\nItem,8\r\n');
  });

  it('serializes ordinary rows with CRLF and a trailing line ending', () => {
    assert.equal(serializeCsv({ columns, rows: [{ name: 'Item', value: 8 }] }), 'Name,Value\r\nItem,8\r\n');
  });

  it('keeps empty strings and null values empty instead of converting them to zero', () => {
    assert.equal(serializeCsv({ columns, rows: [{ name: '', value: null }, { name: null, value: undefined }] }), 'Name,Value\r\n,\r\n,\r\n');
  });

  it('quotes text containing commas', () => {
    assert.equal(serializeCsv({ columns, rows: [{ name: 'one, two', value: 1 }] }), 'Name,Value\r\n"one, two",1\r\n');
  });

  it('doubles quotes inside quoted text', () => {
    assert.equal(serializeCsv({ columns, rows: [{ name: 'say "hello"', value: 1 }] }), 'Name,Value\r\n"say ""hello""",1\r\n');
  });

  it('quotes embedded newlines and retains their characters', () => {
    assert.equal(serializeCsv({ columns, rows: [{ name: 'first\nsecond', value: 1 }] }), 'Name,Value\r\n"first\nsecond",1\r\n');
  });

  it('preserves Unicode text', () => {
    assert.equal(serializeCsv({ columns, rows: [{ name: '東京 🛵', value: 1 }] }), 'Name,Value\r\n東京 🛵,1\r\n');
  });

  it('neutralizes dangerous text prefixes, including after whitespace or controls', () => {
    const values = ['=1+1', '+SUM(A1:A2)', '-value', '@name', '\tvalue', '\rvalue', '  =1+1', '\n@name'];
    const csv = serializeCsv({ columns: [{ key: 'text', label: 'Text', type: 'text' }], rows: values.map((text) => ({ text })) });
    const expectedRows = values.map((value) => {
      const escaped = `'${value}`;
      return /[",\r\n]/u.test(escaped) ? `"${escaped.replaceAll('"', '""')}"` : escaped;
    });
    assert.equal(csv, `Text\r\n${expectedRows.join('\r\n')}\r\n`);
  });

  it('neutralizes a leading LF, including after whitespace or control prefixes', () => {
    const values = ['\ntext', ' \ntext', '\t\ntext', '\u0000\ntext', ' \n=1+1'];
    const csv = serializeCsv({ columns: [{ key: 'text', label: 'Text', type: 'text' }], rows: values.map((text) => ({ text })) });
    const expectedRows = values.map((value) => {
      const escaped = `'${value}`;
      return /[",\r\n]/u.test(escaped) ? `"${escaped.replaceAll('"', '""')}"` : escaped;
    });

    assert.equal(csv, `Text\r\n${expectedRows.join('\r\n')}\r\n`);
  });

  it('retains valid negative and decimal numeric values', () => {
    assert.equal(serializeCsv({ columns, rows: [{ name: 'negative', value: -12 }, { name: 'decimal', value: 3.125 }] }), 'Name,Value\r\nnegative,-12\r\ndecimal,3.125\r\n');
  });

  it('produces a header-only file for an empty dataset', () => {
    assert.equal(serializeCsv({ columns, rows: [] }), 'Name,Value\r\n');
  });

  it('rejects invalid headers, duplicate keys, and invalid row structures', () => {
    assert.throws(() => serializeCsv({ columns: [], rows: [] }), /array yang tidak kosong/);
    assert.throws(() => serializeCsv({ columns: [{ key: 'x', label: '', type: 'text' }], rows: [] }), /label string yang valid/);
    assert.throws(() => serializeCsv({ columns: [{ key: 'x', label: 'X', type: 'text' }, { key: 'x', label: 'X2', type: 'text' }], rows: [] }), /duplikat/);
    assert.throws(() => serializeCsv({ columns, rows: [{ name: 'missing value' }] }), /field hilang/);
    assert.throws(() => serializeCsv({ columns, rows: [{ name: 'valid', value: 1, privateField: 'unexpected' }] }), /field tidak terdaftar/);
    assert.throws(() => serializeCsv({ columns, rows: [{ name: 'invalid type', value: '-12' }] }), /harus berupa angka finite/);
    assert.throws(() => serializeCsv({ columns, rows: 'invalid' }), /harus berupa array/);
  });

  it('creates UTF-8 CSV blobs without adding a byte order mark', async () => {
    const blob = createCsvBlob({ columns, rows: [{ name: 'é', value: 1 }] });
    assert.equal(blob.type, 'text/csv;charset=utf-8');
    assert.equal(await blob.text(), 'Name,Value\r\né,1\r\n');
  });
});

describe('createSafeCsvFilename', () => {
  it('replaces path separators and unsafe characters, preserves Unicode, and adds one extension', () => {
    assert.equal(createSafeCsvFilename('../Rute: Kota?.csv'), '.._Rute__Kota_.csv');
    assert.equal(createSafeCsvFilename('Laporan 東京'), 'Laporan_東京.csv');
  });

  it('handles reserved device names and rejects empty names', () => {
    assert.equal(createSafeCsvFilename('CON'), '_CON.csv');
    assert.throws(() => createSafeCsvFilename('...'), /tidak memiliki karakter/);
    assert.throws(() => createSafeCsvFilename('  '), /tidak kosong/);
  });
});
