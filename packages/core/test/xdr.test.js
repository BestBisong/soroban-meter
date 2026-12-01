import { test } from 'node:test';
import assert from 'node:assert/strict';
import { base64ToBytes, decodeResourceTail } from '../src/index.js';
import { makeTransactionData } from './helpers.js';

test('decodeResourceTail reads the fixed-width tail', () => {
  const b64 = makeTransactionData({
    instructions: 1635562,
    readBytes: 1200,
    writeBytes: 300,
    resourceFee: 90353n,
  });
  assert.deepEqual(decodeResourceTail(b64), {
    instructions: 1635562,
    readBytes: 1200,
    writeBytes: 300,
    resourceFee: 90353n,
  });
});

test('decodeResourceTail ignores bytes before the tail (larger footprint or ext)', () => {
  const b64 = makeTransactionData({
    instructions: 7,
    readBytes: 8,
    writeBytes: 9,
    resourceFee: 10n,
    prefix: [1, 2, 3, 4, 5],
  });
  const tail = decodeResourceTail(b64);
  assert.equal(tail.instructions, 7);
  assert.equal(tail.readBytes, 8);
  assert.equal(tail.writeBytes, 9);
  assert.equal(tail.resourceFee, 10n);
});

test('decodeResourceTail rejects data that is too short', () => {
  assert.throws(() => decodeResourceTail(Buffer.alloc(10).toString('base64')), RangeError);
});

test('base64ToBytes rejects empty or non-string input', () => {
  assert.throws(() => base64ToBytes(''), TypeError);
  assert.throws(() => base64ToBytes(undefined), TypeError);
});
