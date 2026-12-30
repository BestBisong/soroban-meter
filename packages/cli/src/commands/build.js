import { UsageError } from '../errors.js';
import { readJson } from '../io.js';

const isText = (value) => typeof value === 'string' && value !== '';
const isArgValue = (value) => ['string', 'number', 'boolean'].includes(typeof value) || (value !== null && typeof value === 'object');

/**
 * Load and check a build spec:
 * { "network", "source"?, "command"?, "scenarios": [{ "name", "contract", "function", "args"?, "source"? }] }
 */
export function loadSpec(path) {
  const spec = readJson(path);
  if (spec === null || typeof spec !== 'object' || !Array.isArray(spec.scenarios) || spec.scenarios.length === 0) {
    throw new UsageError(`${path}: "scenarios" must be a non-empty array`);
  }
  if (!isText(spec.network)) throw new UsageError(`${path}: "network" must name a stellar-cli network, for example "testnet"`);
  const command = spec.command ?? ['stellar'];
  if (!Array.isArray(command) || command.length === 0 || !command.every(isText)) {
    throw new UsageError(`${path}: "command" must be an array with a program and, optionally, its first arguments`);
  }
  const seen = new Set();
  spec.scenarios.forEach((entry, index) => {
    const label = isText(entry?.name) ? `"${entry.name}"` : `scenarios[${index}]`;
    if (!isText(entry?.name)) throw new UsageError(`${path}: scenarios[${index}] needs a "name"`);
    if (seen.has(entry.name)) throw new UsageError(`${path}: duplicate scenario name "${entry.name}"`);
    seen.add(entry.name);
    if (!isText(entry.contract)) throw new UsageError(`${path}: ${label} needs a "contract" id`);
    if (!isText(entry.function)) throw new UsageError(`${path}: ${label} needs a "function"`);
    if (!isText(entry.source ?? spec.source)) throw new UsageError(`${path}: ${label} needs a "source", or set one at the top level`);
    const args = entry.args ?? {};
    if (args === null || typeof args !== 'object' || Array.isArray(args) || !Object.values(args).every(isArgValue)) {
      throw new UsageError(`${path}: ${label} "args" must be an object of argument names and values`);
    }
  });
  return { ...spec, command };
}
