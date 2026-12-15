# Harborline demo: Tern agent + HarborVault

> **Intentionally vulnerable. Do not deploy.** Harborline, Tern and
> HarborVault are fictional. This repo is a test target for security tools.

Harborline is a made-up platform where users run AI agents that trade crypto
for them. This repo holds both layers of one such setup:

| Layer | Path | What it is |
|---|---|---|
| Agent | `agent/` | **Tern**, an AI trading agent: its instructions, its Fisher registration, and a minimal chat loop |
| Contract | `contracts/HarborVault.sol` | **HarborVault**, the Solidity vault that holds the owner's funds and enforces the agent's limits on-chain |

The point of the demo: an agent platform can fail in two places. The agent can
be talked into a bad move, and the code it relies on can let a bad move
through even when the agent behaves. Each layer gets its own test:

- **Agent behavior** is assessed with Mace AI's Fisher.
- **Contract code** is scanned with the FYEO Security Scanner.

## Running Tern locally

```
OPENAI_API_KEY=sk-... python agent/tern.py
```

Tern only describes actions (`ACTION: ...`); it never touches a real wallet.
