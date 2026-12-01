// Builds a base64 SorobanTransactionData with an empty footprint, following the XDR layout:
// ext (0), readOnly length (0), readWrite length (0), instructions, readBytes, writeBytes, resourceFee.
export function makeTransactionData({ instructions, readBytes, writeBytes, resourceFee = 0n, prefix = [] }) {
  const buf = Buffer.alloc(prefix.length * 4 + 12 + 20);
  let o = 0;
  for (const word of prefix) {
    buf.writeUInt32BE(word, o);
    o += 4;
  }
  buf.writeUInt32BE(0, o); // ext (or placeholder when a prefix is given)
  buf.writeUInt32BE(0, o + 4); // readOnly length
  buf.writeUInt32BE(0, o + 8); // readWrite length
  buf.writeUInt32BE(instructions, o + 12);
  buf.writeUInt32BE(readBytes, o + 16);
  buf.writeUInt32BE(writeBytes, o + 20);
  buf.writeBigInt64BE(resourceFee, o + 24);
  return buf.toString('base64');
}

export function scenario(name, overrides = {}) {
  return {
    name,
    ok: true,
    error: null,
    cpuInsns: 1000,
    memBytes: 2000,
    readBytes: 100,
    writeBytes: 50,
    minResourceFee: 90000,
    latestLedger: 1,
    ...overrides,
  };
}
