import { readFileSync } from 'node:fs';
import { UsageError } from './errors.js';

/** Read and parse a JSON file, turning failures into a UsageError that names the file. */
export function readJson(path) {
  let text;
  try {
    text = readFileSync(path, 'utf8');
  } catch (error) {
    throw new UsageError(`cannot read ${path}: ${error.message}`);
  }
  try {
    return JSON.parse(text);
  } catch (error) {
    throw new UsageError(`${path} is not valid JSON: ${error.message}`);
  }
}
