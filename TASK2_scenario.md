# Task 2 – Vulnerable Bridge & Oracle Prototype

## Protocol Overview

The project implements a tiny cross-chain minting flow made up of four contracts:

- `MockUSDC` – mock underlying asset controlled by the deployer for testing.
- `WrappedUSDX` – wrapped token representing bridged USDC. Mintable/burnable by a trusted bridge.
- `SpotOracle` – single-signer price feed that stores the most recent USD price for USDX.
- `RelayerBridge` – consumes relayer signatures to mint wrapped USDX on this chain and to forward price updates into the oracle.

The relayer is assumed to be honest and the contracts intentionally **omit replay protection**. Both the mint path and the price update path are vulnerable.

## Intended Flow

1. A user burns USDX on chain A.  
2. Off-chain relayer signs a payload `(user, amount, nonce)` and sends it to chain B.  
3. `RelayerBridge.mintFromRemote` verifies the signature and calls `WrappedUSDX.bridgeMint` to credit the user.  
4. For pricing, the relayer signs `(price, expiry)` messages and calls `RelayerBridge.pushPrice`, which forwards the value to `SpotOracle`.

## Hidden Vulnerabilities

1. **Mint Replay:** `RelayerBridge.mintFromRemote` never stores processed nonces or message hashes, so any captured payload can be replayed to mint extra USDX.  
2. **Oracle Replay:** `pushPrice` similarly accepts any signed price while the expiry is in the future. Attackers can restore old inflated prices at will.

Because `WrappedUSDX` trusts the bridge blindly, replaying mint messages immediately produces unbacked supply. The stale price replay isn’t used by the minimal contracts on its own, but the exploit test demonstrates how easily the oracle can be forced back to an earlier state.

## Testing the Vulnerabilities

The Foundry test suite contains a single scenario that exercises both flaws:

- `test/Attack.t.sol`  
  1. Deploys the mock contracts and bridge with a known relayer private key.  
  2. Signs and submits a legitimate high price update, then a normal price, proving the oracle tracks the latest message.  
  3. Replays the same `mintFromRemote` payload twice; the attacker’s balance doubles because the nonce is never checked.  
  4. Replays the archived high-price signature to show the oracle jumping back to an inflated value.

Run the test directly:

```bash
forge test -vv
```

The logs confirm both the double-mint and the stale price update succeed. Fixing either issue requires adding persistent nonce/sequence tracking and stronger domain separation inside `RelayerBridge`.***
