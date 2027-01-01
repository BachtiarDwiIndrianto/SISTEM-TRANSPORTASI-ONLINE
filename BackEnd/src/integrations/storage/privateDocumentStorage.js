import { randomUUID } from 'node:crypto';
import { createReadStream } from 'node:fs';
import { mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { AppError } from '../../middlewares/errorHandler.js';

const MIME_EXTENSIONS = new Map([
  ['image/jpeg', '.jpg'],
  ['image/png', '.png'],
  ['application/pdf', '.pdf'],
]);

function detectMimeType(bytes) {
  if (bytes.length >= 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) {
    return 'image/jpeg';
  }
  if (bytes.length >= 8 && bytes.subarray(0, 8).equals(Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]))) {
    return 'image/png';
  }
  if (bytes.length >= 5 && bytes.subarray(0, 5).toString('ascii') === '%PDF-') {
    return 'application/pdf';
  }
  return null;
}

export function createPrivateDocumentStorage({
  providerName = 'local_private',
  localStorageDir = './storage/private',
} = {}) {
  const root = path.resolve(localStorageDir);
  const descriptor = Object.freeze({
    name: 'storage',
    provider: providerName,
    localStorageDir: 'private',
    active: true,
    isStub: false,
    statusLabel: 'Private local storage active',
  });

  function resolveRef(storageRef) {
    if (typeof storageRef !== 'string' || !/^(?:driver-documents|delivery-handover)\/[0-9a-f-]{36}$/i.test(storageRef)) {
      throw new AppError(404, 'DOCUMENT_FILE_NOT_FOUND', 'Berkas dokumen tidak ditemukan.');
    }
    const target = path.resolve(root, `${storageRef}${path.extname(storageRef)}`);
    if (!target.startsWith(`${root}${path.sep}`)) {
      throw new AppError(404, 'DOCUMENT_FILE_NOT_FOUND', 'Berkas dokumen tidak ditemukan.');
    }
    return target;
  }

  return Object.freeze({
    getDescriptor: () => descriptor,
    savePrivateObject: async ({ bytes, mimeType, namespace = 'driver-documents' }) => {
      if (!Buffer.isBuffer(bytes) || bytes.length === 0 || bytes.length > 5 * 1024 * 1024) {
        throw new AppError(422, 'DOCUMENT_FILE_INVALID', 'Berkas harus berukuran 1 byte sampai 5 MB.');
      }
      const detected = detectMimeType(bytes);
      if (!detected || detected !== mimeType) {
        throw new AppError(415, 'DOCUMENT_FILE_TYPE_INVALID', 'Gunakan berkas JPG, PNG, atau PDF yang valid.');
      }
      await mkdir(root, { recursive: true, mode: 0o700 });
      if (!['driver-documents', 'delivery-handover'].includes(namespace)) {
        throw new AppError(422, 'STORAGE_NAMESPACE_INVALID', 'Lokasi penyimpanan berkas tidak valid.');
      }
      const ref = `${namespace}/${randomUUID()}`;
      const target = path.resolve(root, `${ref}${MIME_EXTENSIONS.get(detected)}`);
      await mkdir(path.dirname(target), { recursive: true, mode: 0o700 });
      await writeFile(target, bytes, { flag: 'wx', mode: 0o600 });
      return { storageRef: ref, mimeType: detected, size: bytes.length };
    },
    deletePrivateObject: async (storageRef) => {
      const prefix = resolveRef(storageRef);
      const directory = path.dirname(prefix);
      const baseName = path.basename(prefix);
      const entries = await readdir(directory);
      await Promise.all(entries.filter((name) => name.startsWith(baseName)).map((name) => rm(path.join(directory, name), { force: true })));
    },
    hasPrivateObject: async (storageRef) => {
      try {
        const prefix = resolveRef(storageRef);
        const name = (await readdir(path.dirname(prefix))).find((entry) => entry.startsWith(path.basename(prefix)));
        return Boolean(name);
      } catch {
        return false;
      }
    },
    openPrivateStream: async (storageRef) => {
      const prefix = resolveRef(storageRef);
      const directory = path.dirname(prefix);
      const baseName = path.basename(prefix);
      const name = (await readdir(directory)).find((entry) => entry.startsWith(baseName));
      if (!name) throw new AppError(404, 'DOCUMENT_FILE_NOT_FOUND', 'Berkas dokumen tidak ditemukan.');
      const target = path.join(directory, name);
      const bytes = await readFile(target);
      const mimeType = detectMimeType(bytes);
      if (!mimeType) throw new AppError(500, 'DOCUMENT_FILE_INVALID', 'Berkas tersimpan tidak dapat dibaca.');
      return { stream: createReadStream(target), mimeType, size: bytes.length };
    },
  });
}
