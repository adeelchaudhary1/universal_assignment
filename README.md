# Universal Assignment

## Project Layout

```
root/
├─ contracts/          # Core protocol contracts
├─ test/               # Forge exploit test
├─ TASK1_scenario.md   # Mint replay scenario narrative
├─ TASK2_scenario.md   # Technical walkthrough of the vulnerable protocol
└─ foundry.toml        # Foundry configuration & remappings
```

## Requirements

- [Foundry](https://book.getfoundry.sh/) (forge >= 0.2.0 recommended)
- No external libraries need to be installed; a minimal subset of OpenZeppelin and forge-std is vendored in `lib/`.
- Solidity compiler version `^0.8.24`.

## Setup

```bash
git clone https://github.com/adeelchaudhary1/universal_assignment.git
cd universal_assignment
forge build
```

`forge build` compiles the contracts using the included remappings and vendored dependencies.

## Running Tests

```bash
forge test -vv
```

The suite focuses on a single exploit scenario:
- `Attack.t.sol` – replays a mint signature to double-mint wrapped USDX and reuses an old oracle price signature to restore an inflated valuation.

## Documentation

- **`TASK1_scenario.md`** – describes the cross-chain mint replay scenario and mitigations.
- **`TASK2_scenario.md`** – explains the deployed contracts, flow, and how to reproduce the exploit with Foundry.