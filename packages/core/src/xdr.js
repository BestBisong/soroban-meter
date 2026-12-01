// Minimal reader for the base64 SorobanTransactionData that simulateTransaction returns.
//
// SorobanTransactionData is: ext, resources { footprint, instructions, diskReadBytes,
// writeBytes }, resourceFee. Everything after the footprint is fixed width, so the last
// 20 bytes are always: instructions (u32), read bytes (u32), write bytes (u32),
// resourceFee (i64) — regardless of the ext variant or how large the footprint is.
// Counting footprint entries needs a full XDR walk and is not implemented here.

const TAIL_BYTES = 20;
// ext (4) + readOnly length (4) + readWrite length (4) + the fixed-width tail.
const MIN_BYTES = 12 + TAIL_BYTES;

/**
 * @param {string} b64
 * @returns {Uint8Array}
 */
export function base64ToBytes(b64) {
  if (typeof b64 !== 'string' || b64.length === 0) {
    throw new TypeError('expected a non-empty base64 string');
  }
  return Uint8Array.from(Buffer.from(b64, 'base64'));
}

/**
 * @param {string} transactionDataB64 base64 SorobanTransactionData
 * @returns {{ instructions: number, readBytes: number, writeBytes: number, resourceFee: bigint }}
 */
export function decodeResourceTail(transactionDataB64) {
  const bytes = base64ToBytes(transactionDataB64);
  if (bytes.length < MIN_BYTES) {
    throw new RangeError(
      `SorobanTransactionData is too short: ${bytes.length} bytes, need at least ${MIN_BYTES}`,
    );
  }
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const start = bytes.length - TAIL_BYTES;
  return {
    instructions: view.getUint32(start),
    readBytes: view.getUint32(start + 4),
    writeBytes: view.getUint32(start + 8),
    resourceFee: view.getBigInt64(start + 12),
  };
}
