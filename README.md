# tarecoin

Tarecoin is a simple fungible token (FT) smart contract written in Clarity and managed with Clarinet.
It provides a SIP-010-like interface (locally defined trait) with initialize, mint, burn, transfer, and read-only query functions.

## Requirements
- Node.js and npm (for installing Clarinet)
- Clarinet (Stacks smart contract toolchain)

## Install Clarinet
If you don't already have Clarinet, install it globally via npm:

```bash path=null start=null
npm install -g @hirosystems/clarinet
```

Verify installation:

```bash path=null start=null
clarinet --version
```

## Project layout
- `Clarinet.toml` — Project manifest
- `contracts/tarecoin.clar` — Tarecoin Clarity contract

## Contract overview
The contract defines:
- Token name: `Tarecoin`
- Symbol: `TARE`
- Decimals: `6`

State:
- `owner` — set on first call to `initialize` (the caller becomes owner)
- `initialized` — ensures one-time initialization
- `total-supply` — total token supply
- `balances` — mapping of principal -> balance

### Public entry points
- `initialize (initial-supply uint)` — callable once; sets `owner` and optionally mints `initial-supply` to the caller
- `mint (recipient principal, amount uint)` — owner-only mint
- `burn (amount uint)` — burn caller's tokens
- `transfer (recipient principal, amount uint)` — send tokens to another principal

### Read-only functions
- `get-name () -> (ok "Tarecoin")`
- `get-symbol () -> (ok "TARE")`
- `get-decimals () -> (ok u6)`
- `get-total-supply () -> (ok <uint>)`
- `get-balance (who principal) -> (ok <uint>)`

## Quickstart
Type-check the project:

```bash path=null start=null
clarinet check
```

Open a console for interactive testing:

```bash path=null start=null
clarinet console
```

Within the console, you can try flows like:

```clarity path=null start=null
;; 1) Initialize with an initial supply to deployer (deployer is tx-sender in this call)
(contract-call? .tarecoin initialize u1000000)

;; 2) Query state
(contract-call? .tarecoin get-total-supply)
(contract-call? .tarecoin get-balance tx-sender)

;; 3) Transfer some tokens
(contract-call? .tarecoin transfer 'ST3J2GVMMM2R07ZFBJDWTYEYAR8FZH5WKDTFJ9AHA u500)

;; 4) Owner mints to a recipient
(contract-call? .tarecoin mint 'ST3J2GVMMM2R07ZFBJDWTYEYAR8FZH5WKDTFJ9AHA u250)

;; 5) Burn caller's tokens
(contract-call? .tarecoin burn u100)
```

Notes:
- `initialize` may only be called once; subsequent calls will return an error.
- Only the recorded `owner` can call `mint`.

## Development
- Edit the contract in `contracts/tarecoin.clar`
- Re-run type checks with `clarinet check`
- Optionally add tests under `tests/` if you expand the project

## License
MIT
