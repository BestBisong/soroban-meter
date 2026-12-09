# Changelog

All notable changes are recorded here. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- `core`: `parseSimulation`, `decodeResourceTail`, report creation and validation, `diffReports`.
- `rpc`: `simulateTransaction` client with timeouts and retries, `testnet` preset.
- `report`: plain-text and Markdown renderers.
- `cli`: `meter run`, `meter show`, `meter diff`.
- `action`: composite GitHub Action.
- Documentation, CI, contributor tooling and 40 scoped issues.

### Fixed
- `rpc`: reject inherited object property names as unknown network presets.
- `core`: `parseSimulation` documents its return value with a `Measurement` JSDoc typedef, so editors autocomplete its fields (#5).
