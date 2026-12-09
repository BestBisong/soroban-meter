// Only networks with a free public RPC endpoint get a preset. Mainnet needs an RPC provider,
// so `rpcUrl` must be given explicitly.
export const NETWORKS = {
  testnet: {
    rpcUrl: 'https://soroban-testnet.stellar.org',
    passphrase: 'Test SDF Network ; September 2015',
  },
  mainnet: {
    rpcUrl: null,
    passphrase: 'Public Global Stellar Network ; September 2015',
  },
};

/**
 * @param {{ network?: string, rpcUrl?: string|null }} options an explicit rpcUrl always wins
 * @returns {string}
 */
export function resolveRpcUrl({ network = 'testnet', rpcUrl = null } = {}) {
  if (rpcUrl) return rpcUrl;
  if (!Object.hasOwn(NETWORKS, network)) {
    throw new RangeError(`unknown network "${network}" (known: ${Object.keys(NETWORKS).join(', ')})`);
  }
  const preset = NETWORKS[network];
  if (!preset.rpcUrl) {
    throw new RangeError(`network "${network}" has no public RPC preset; pass an RPC URL explicitly`);
  }
  return preset.rpcUrl;
}
