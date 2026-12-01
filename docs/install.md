# Install

soroban-meter needs **Node 22 or newer** and has no runtime dependencies.

## From source

```bash
git clone https://github.com/soroban-meter-labs/soroban-meter
cd soroban-meter
npm install
npx meter --version
```

`npm install` links the workspace packages together; it downloads nothing else. Use `npx meter ...` inside the repo, or call `node packages/cli/bin/meter.js ...` directly.

## What you also need to measure a real contract

- [stellar-cli](https://developers.stellar.org/docs/tools/cli/stellar-cli) to build the transaction for each call (`stellar contract invoke ... --build-only`).
- A deployed contract and a Soroban RPC endpoint. Testnet has a built-in default; mainnet needs an RPC provider URL.

You do **not** need either to try the demo: `npm run demo` uses committed sample data.

## Dev container

Open the repo in a GitHub Codespace or VS Code "Reopen in Container". It installs and tests automatically.
