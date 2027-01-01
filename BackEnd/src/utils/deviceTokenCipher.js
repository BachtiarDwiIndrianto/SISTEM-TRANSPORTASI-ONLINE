import { createCipheriv, createDecipheriv, randomBytes } from 'node:crypto';

export function encryptDeviceToken(token, secret) {
  const key = Buffer.from(String(secret ?? ''), 'base64url');
  if (key.length !== 32) throw new Error('PUSH_TOKEN_ENCRYPTION_KEY must decode to 32 bytes.');
  const iv = randomBytes(12);
  const cipher = createCipheriv('aes-256-gcm', key, iv);
  const ciphertext = Buffer.concat([cipher.update(token, 'utf8'), cipher.final()]);
  return { ciphertext: ciphertext.toString('base64url'), iv: iv.toString('base64url'), tag: cipher.getAuthTag().toString('base64url') };
}

export function decryptDeviceToken(record, secret) {
  const key = Buffer.from(String(secret ?? ''), 'base64url');
  if (key.length !== 32) throw new Error('PUSH_TOKEN_ENCRYPTION_KEY must decode to 32 bytes.');
  const decipher = createDecipheriv('aes-256-gcm', key, Buffer.from(record.iv, 'base64url'));
  decipher.setAuthTag(Buffer.from(record.tag, 'base64url'));
  return Buffer.concat([decipher.update(Buffer.from(record.ciphertext, 'base64url')), decipher.final()]).toString('utf8');
}
