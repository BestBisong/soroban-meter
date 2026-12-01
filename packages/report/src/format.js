/** @param {number|null|undefined} value */
export function formatNumber(value) {
  if (value === null || value === undefined) return '-';
  return value.toLocaleString('en-US');
}

/** @param {number|null|undefined} pct percent change, null when it cannot be computed */
export function formatPct(pct) {
  if (pct === null || pct === undefined) return 'n/a';
  const sign = pct > 0 ? '+' : '';
  return `${sign}${pct.toFixed(1)}%`;
}
