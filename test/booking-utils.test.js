import test from 'node:test';
import assert from 'node:assert/strict';
import { isImmediateRequest, normaliseAvailabilitySlots, uniqueAllowedDetails } from '../src/booking-utils.js';

test('recognises conversational immediate time requests', () => {
  assert.equal(isImmediateRequest('Today now'), true);
  assert.equal(isImmediateRequest('Can we do it right now?'), true);
  assert.equal(isImmediateRequest('tomorrow at 3 PM'), false);
});

test('keeps only permitted missing demo details', () => {
  assert.deepEqual(uniqueAllowedDetails(['email', 'time', 'email', 'secret']), ['email', 'time']);
});

test('accepts only valid availability alternatives', () => {
  assert.deepEqual(normaliseAvailabilitySlots([
    { start_time: 'bad', end_time: '2026-12-02T10:30:00+05:30' },
    { start_time: '2026-12-02T10:00:00+05:30', end_time: '2026-12-02T10:30:00+05:30' },
    { start_time: '2026-12-02T11:00:00+05:30', end_time: '2026-12-02T11:30:00+05:30' },
    { start_time: '2026-12-02T12:00:00+05:30', end_time: '2026-12-02T12:30:00+05:30' }
  ]).length, 2);
});
