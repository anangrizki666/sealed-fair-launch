# Sealed Fair Launch 🔒

**Privacy-powered token launches for Flap on BNB Chain.**
BNB Privacy Hackathon (HackQuest) — Flap track, deadline 16 Jan 2027 06:59 WIB.

## The problem
Flap launches are a sniper's game: bots watch the mempool, front-run real buyers,
and whales swallow the supply in the first blocks. Ordinary buyers get worse
prices or nothing, and their intent is public before they even transact.

## The fix: commit–reveal fair launch
1. **Commit** — bidders send only a hash `keccak256(bidder, bid, salt)` plus a
   deposit. Bid amounts and intent stay sealed; being first gives zero edge.
2. **Reveal** — after the window closes, bidders open their bids. Over-deposits
   (deposit > bid) are refunded, so the visible deposit blurs the true bid size.
3. **Allocate** — everyone pays one fixed price; if oversubscribed, allocation
   is pro-rata and unfilled BNB is refunded. A per-wallet cap stops whales.
4. **Claim** — tokens + refund in one call. Non-revealers get their deposit back
   minus a configurable penalty (anti-griefing).

## Why us
Built by the creator of **FLAP SEMARANG ($FLAPSMG)**, deployed live at the
Flap × BNB Chain Builder Session in Semarang (18 Dec 2026), and of a Flap BNB
Safety Scanner. We launch on Flap ourselves — this is the launch we wished existed.

## Repo
- `contracts/SealedFairLaunch.sol` — launch contract + demo ERC20, no dependencies
- `test/SealedFairLaunch.t.sol` — Foundry tests (pro-rata, anti-whale cap,
  bad reveal, non-reveal penalty, creator withdraw) — **5/5 passing**
- `frontend/index.html` — static demo page (seal-a-bid demo + BSC testnet connect)
- `script/Deploy.s.sol` — BSC **testnet** (chain 97) deploy, guarded by chainid check

```bash
forge test -vv
forge script script/Deploy.s.sol --rpc-url https://data-seed-prebsc-1-s1.bnbchain.org:8545 --broadcast
```

## Honest privacy limits & roadmap
Deposit size is visible on-chain (mitigated by over-depositing). Next steps:
fixed-denomination deposit buckets, then ZK bid validity (prove bid ≤ cap
without revealing it), and native Flap integration so any Flap creator can
toggle "sealed launch" at creation. Sybil resistance beyond the per-wallet cap
needs identity/allowlist hooks — deliberately out of scope for the MVP.

## Submission checklist (HackQuest)
- [x] Registered on HackQuest (sanctuszum) + Flap track, 23 Dec 2026
- [x] Deploy to BSC testnet — SealedFairLaunch `0x7dc385fbd87d4d0fc311e7113ae8f51bd1b1539e`, demo token `0x5d34c38eb741eac88184f0d292b9bc633719fa27`, deploy tx `0x0727cd279684575f4121ca1c55cad917bc36b38bfa9af3cac3e2eeb09e56dba7` ([BscScan testnet](https://testnet.bscscan.com/address/0x7dc385fbd87d4d0fc311e7113ae8f51bd1b1539e))
- [x] Host frontend — https://sealed-fair-launch.vercel.app
- [x] Push codebase to GitHub — https://github.com/anangrizki666/sealed-fair-launch
- [ ] X post introducing the product
- [ ] Video pitch (≤ a few minutes: problem → seal → reveal → claim)
