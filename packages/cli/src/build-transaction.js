import { execFile } from 'node:child_process';
import { UsageError } from './errors.js';

const TIMEOUT_MS = 60000;
const ATTEMPTS = 3;

const sleep = (ms) => new Promise((done) => setTimeout(done, ms));

/**
 * Run a build command with `{size}` replaced, and return the base64 transaction it prints.
 * The command is started directly, not through a shell, so nothing in it is expanded.
 * It is tried up to 3 times, because it usually talks to the network.
 *
 * @param {string[]} command program followed by its arguments
 * @param {number} size
 * @param {{ cwd: string, retryDelayMs?: number }} options
 * @returns {Promise<string>}
 */
export async function buildTransaction([program, ...args], size, { cwd, retryDelayMs = 1000 }) {
  const filled = args.map((arg) => arg.replaceAll('{size}', String(size)));
  return runBuild([program, ...filled], { cwd, retryDelayMs, label: `at size ${size}` });
}

/**
 * Run a build command as it is and return the base64 transaction it prints, with the same
 * rules as `buildTransaction`: no shell, a timeout and up to 3 attempts.
 *
 * @param {string[]} command program followed by its arguments
 * @param {{ cwd: string, retryDelayMs?: number, label: string }} options `label` ends error messages, for example "at size 5"
 * @returns {Promise<string>}
 */
export async function runBuild(command, { cwd, retryDelayMs = 1000, label }) {
  for (let attempt = 1; ; attempt += 1) {
    try {
      return await buildOnce(command, cwd, label);
    } catch (error) {
      if (attempt === ATTEMPTS || error.missingProgram) throw error;
      await sleep(retryDelayMs * attempt);
    }
  }
}

function buildOnce([program, ...args], cwd, label) {
  return new Promise((resolve, reject) => {
    execFile(program, args, { cwd, timeout: TIMEOUT_MS, windowsHide: true }, (error, stdout, stderr) => {
      if (error?.code === 'ENOENT') {
        // Retrying cannot help when the program does not exist.
        const missing = new UsageError(`build command "${program}" was not found: install it (for stellar-cli see https://developers.stellar.org/docs/tools/cli) or check the path`);
        missing.missingProgram = true;
        reject(missing);
        return;
      }
      if (error) {
        const detail = stderr.trim().split(/\r?\n/).pop() || (error.killed ? 'timed out' : error.code);
        reject(new UsageError(`build command "${program}" failed ${label}: ${detail}`));
        return;
      }
      const transaction = stdout.trim();
      if (!/^[A-Za-z0-9+/]+={0,2}$/.test(transaction)) {
        reject(new UsageError(`build command "${program}" did not print only a base64 transaction ${label}`));
        return;
      }
      resolve(transaction);
    });
  });
}
