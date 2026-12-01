import crypto from 'crypto';

export function generateOrderCode(prefix = 'SS'): string {
  const num = crypto.randomInt(1000, 9999);
  const suffix = crypto.randomBytes(1).toString('hex').toUpperCase();
  return `${prefix}-${num}${suffix}`;
}
