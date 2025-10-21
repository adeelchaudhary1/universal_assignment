# Task 1 – Cross-Chain Mint Replay Failure

## Context

Universal USDX is a wrapped dollar that can be minted or burned on multiple L2s. A single bridge contract on each chain (`RelayerBridge`) trusts signatures from the same relayer key. When the relayer sees a burn on Chain A, it signs a payload so Chain B can mint the same amount of USDX for the user. For simplicity there is **no price feed** or complex risk engine—just mint and burn messages.

## Vulnerable Assumption

Developers assumed “the relayer will never repeat the same message.” The Solidity contract only checks that the signature is valid; it **does not store** a nonce, message hash, or burn transaction ID. Any old signature that is still valid for the relayer key will mint again.

## Attack Scenario

1. A real user burns 1,000,000 USDX on Chain A to redeem for USDC.  
2. The relayer signs `(user, 1_000_000, nonce=7)` and broadcasts it so Chain B can mint.  
3. An observer records the event log—anyone can copy the signature.  
4. After the honest mint executes, the attacker simply calls `mintFromRemote` on Chain B again with the **same payload**. Because the contract never marks nonce 7 as “used”, the call succeeds.  
5. The attacker now holds an extra 1,000,000 USDX that is not backed by burned funds anywhere.

## Fallout

- Off-chain accounting shows USDX supply fully backed, but Chain B now has surplus wrapped tokens.  
- Users swap the fake USDX for other assets, creating a hole equal to the replayed amount.  
- If the bridge later sees the extra tokens and burns them, the original redeemer on Chain A loses their funds.

## Why This Matters for Live Protocols

Several production bridges historically relied on “trust the relayer not to replay” and were bitten by signature reuse or duplicated events (e.g., message reorgs, RPC retries). Without on-chain replay protection, the entire system depends on perfect off-chain behaviour.

## Mitigations

1. **Nonce tracking.** Store a mapping `processed[nonce] = true` (or hash of the entire payload) before minting. Replays revert automatically.  
2. **Domain separation.** Include origin chain ID, destination chain ID, and block height inside the signed digest so a message from Chain A can’t be replayed on Chain C.  
3. **Finalize-before-mint.** Require Merkle proofs or optimistic delays so the destination chain mints only after finality on the source chain is confirmed.  
4. **Monitoring & circuit breakers.** Alert on duplicate nonces or sudden supply jumps, and allow the operator to pause minting.