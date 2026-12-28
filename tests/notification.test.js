import test from 'node:test';
import assert from 'node:assert/strict';
import { listNotificationsSchema } from '../src/validators/notification.validator.js';

test('notification list query parses filters and safe pagination', () => {
  const result = listNotificationsSchema.parse({
    unreadOnly: 'true', type: 'KYC_APPROVED', take: '25', skip: '5',
  });
  assert.deepEqual(result, { unreadOnly: true, type: 'KYC_APPROVED', take: 25, skip: 5 });
});

test('notification list query rejects unsupported types and oversized pages', () => {
  assert.equal(listNotificationsSchema.safeParse({ type: 'UNKNOWN' }).success, false);
  assert.equal(listNotificationsSchema.safeParse({ take: '101' }).success, false);
});
