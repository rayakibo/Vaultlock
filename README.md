VaultLock Smart Contract

A **Clarity-based decentralized vault** that allows users to **lock their STX tokens for a specified duration** and **automatically unlock them** after the lock period expires.  
VaultLock provides a **secure, trustless, and transparent** mechanism for time-based fund management on the **Stacks blockchain**.

---

Overview

The **VaultLock Smart Contract** enables users to safely store their STX tokens in a time-locked vault.  
Once locked, funds cannot be withdrawn until the lock period has passed.  
This ensures **financial discipline**, **escrow functionality**, and **long-term staking use cases** in decentralized finance (DeFi) systems.

---

Features

- **Time-Locked Deposits** — Lock STX for a specific duration to prevent early withdrawals.  
- **Automatic Unlocking** — Tokens become available only after the timer expires.  
- **User-Specific Vaults** — Each user maintains an independent vault.  
- **On-Chain Transparency** — All actions (deposits, locks, unlocks) are recorded on-chain.  
- **Custom Lock Duration** — Users set their preferred lock period and amount.  
- **Secure by Design** — Built with Clarity’s predictable, non-Turing complete logic.

---

Contract Functions

| Function | Description |
|-----------|--------------|
| `deposit (amount, lock-period)` | Locks the specified `amount` of STX for the chosen duration. |
| `withdraw` | Allows users to withdraw STX only after the lock time has expired. |
| `get-vault-data (user)` | Returns the vault details (amount locked, time left, and status). |
| `extend-lock (additional-time)` | Extends the lock period for existing vaults. |
| `get-contract-owner` | Returns the admin or deployer address. |

---

Use Cases

- **Savings Vaults** — Lock STX for a future goal or investment.  
- **DeFi Staking Mechanism** — Create time-based staking strategies.  
- **Escrow Agreements** — Hold funds until a specific time or event.  
- **DAO Treasury Locks** — Enforce governance-based fund release schedules.

---

Technical Details

- **Language:** [Clarity](https://docs.stacks.co/write-smart-contracts/clarity-overview)  
- **Blockchain:** [Stacks](https://stacks.co) (secured by Bitcoin)  
- **Test Framework:** [Clarinet](https://github.com/hirosystems/clarinet)  
- **Contract File:** `contracts/vaultlock.clar`

---

Deployment & Testing

Using Clarinet

```bash
# Clone the repository
git clone https://github.com/<your-username>/vaultlock.git

# Navigate into project directory
cd vaultlock

# Run tests
clarinet test

# Check contract console
clarinet console
