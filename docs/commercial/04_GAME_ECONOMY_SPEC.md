# 04 — Game Economy Specification

Status: DRAFT · Baseline D7 (coins, earned only, no sales at launch), D5, D6, D2 · Code baseline `origin/main` 8b62f3f

## 1. Principles (owner decisions)

1. **One soft currency: coins** (D7). The GDD's "gold" is retired; see `DOC_RECONCILIATION.md`.
2. Coins are **earned** through gameplay and optional rewards. **Coins are not sold at launch.**
3. Real ads, real purchases and remote analytics stay **disabled** (D7). Turning any of them on first requires escalation to governance profile G2 (D2).
4. Every mandatory level is solvable without spending (D5). The economy never creates failure to drive spending.
5. The wallet is a dedicated, auditable store with an append-only transaction ledger, **separate from the IAP entitlement file** (`entitlements.save`), with provenance on every transaction (D7).

## 2. Current state (VERIFIED, `origin/main` 8b62f3f)

- `scripts/services/iap_service.gd` (after SEC-IAP-001, PR #39 merge 8b62f3f): entitlements carry provenance (`verified_purchase`, `test_only`, `legacy_unverified`); the save is format 2; the stub provider grants `test_only` entitlements only in debug builds and is blocked in release; the coin field is split into `test_only` and `legacy_unverified` and is honoured only in debug simulation.
- No code earns, spends or displays coins. No ledger. Restore is a no-op.
- `entitlements.save` is written by truncate-and-rewrite (`iap_service.gd:151`), not atomically.

**Decision consequence:** the new wallet does **not** import any coin value from `entitlements.save`. Those values were never earned through gameplay (`legacy_unverified`) or exist only for tests (`test_only`). The legacy file is left untouched.

## 3. Earn rules (proposal for owner review)

| Source | Amount | Frequency | Idempotency key |
|---|---|---|---|
| Starting balance | 100 | once per install | `grant:start` |
| First clear of a level | 10 | once per level | `earn:first_clear:<level_id>` |
| New best star tier | 2 stars +5, 3 stars +10 (delta over previous best) | once per tier per level | `earn:stars:<level_id>:<tier>` |
| Chapter clear (all mandatory levels won) | 50 | once per chapter | `earn:chapter:<chapter_id>` |
| Optional challenge completed (02 §4.2–4.3) | 15 | once per level per challenge | `earn:challenge:<level_id>:<kind>` |

Replays never earn first-clear coins again. Rewarded ads are not an earn source at launch.

## 4. Spend rules (proposal)

| Sink | Cost | Effect | Star cap |
|---|---|---|---|
| Hint (next move on the stored path, or rewind offer) | 30 | 02 §5 | 2 (OI-3) |
| Booster: clear blocker | 60 | engine `remove_blocker` action | 2 |
| Booster: reveal piece | 40 | engine `reveal_piece` action | 2 |

Undo and Restart are always free. A spend that would take the balance below 0 is refused; there is no debt.

## 5. Model results (simulation, not player data)

The figures below come from a deterministic model (script in Appendix A), 200 seeds per archetype, 100 levels. Archetype behaviour and the rise in hint demand across chapters are **assumptions (UNVERIFIED)** until playtests and, later, approved analytics exist.

```
params: first_clear=10 star_bonus={1: 0, 2: 5, 3: 10} chapter_clear=50 hint=30 start=100 seeds=200
skilled    earned= 2376 spent=   55 hints=  1.8 denied_avg= 0.0 denied_max=0 final= 2422 min_balance_avg= 100
           balance at chapter ends: [336, 568, 803, 1034, 1266, 1498, 1730, 1962, 2191, 2422]
average    earned= 2135 spent=  454 hints= 15.2 denied_avg= 0.0 denied_max=0 final= 1780 min_balance_avg=  99
           balance at chapter ends: [289, 473, 651, 822, 993, 1159, 1321, 1478, 1630, 1780]
struggling earned= 1833 spent= 1365 hints= 45.5 denied_avg= 0.0 denied_max=1 final=  568 min_balance_avg=  87
           balance at chapter ends: [202, 294, 373, 436, 489, 530, 556, 568, 578, 568]
```
(The challenge earn source in §3 is not modelled; it only adds coins.)

**Findings:**
- **E-F1, affordability holds.** A struggling player who wants about 45 hints across the campaign is almost never refused one (worst seed: 1 refusal). Earning only, without sales, keeps hints affordable at these prices.
- **E-F2, accumulation.** Skilled players end with about 2,400 unspent coins, average players about 1,800. With no sinks beyond hints and boosters, coins lose meaning for most players. This is not a fairness risk, but it is an engagement and future-monetization risk. Options for the owner, none in launch scope: cosmetic board themes (the theme registry exists), or a per-chapter cap. Recorded as OI-6.
- **E-F3, struggling balance flattens after chapter 7.** Earnings and hint spending converge. If playtests show higher hint demand in chapters 8–10, raise the chapter-clear reward before raising prices.

## 6. Wallet and ledger design (D7)

**Files** (all under `user://`, new, independent of `entitlements.save` and of progress stores):
- `wallet/ledger.jsonl` — append-only, one JSON object per line.
- `wallet/wallet.save` — snapshot `{format, balance, last_seq, ledger_digest}` for fast load; always derivable from the ledger.

**Ledger entry:**
```json
{"seq": 42, "ts": "2026-12-12T10:15:00Z", "kind": "earn", "amount": 10,
 "source": "first_clear", "key": "earn:first_clear:c01-03",
 "provenance": "gameplay", "build": "debug|release", "prev": "<sha256 of entry 41>"}
```
- `kind`: `grant` · `earn` · `spend` · `refund` · `adjust` (debug only).
- `provenance`: `gameplay` · `test_only` (debug simulation; never counted in a release build, mirroring SEC-IAP-001) · `legacy_unverified` (reserved; never counted). `verified_purchase` is reserved for a future G2 phase and is **rejected** by the release parser until then.
- `prev` chains each entry to the previous one, so truncation or edits are detectable (tamper-evident, not tamper-proof: this is a local, offline store).
- `key` makes earning idempotent: a key already in the ledger is never credited twice.

**Rules:**
- Balance = sum of counted entries. On load, the snapshot is checked against the ledger; on mismatch the ledger wins and the snapshot is rebuilt.
- Writes use the same atomic pattern as `ProgressStore._atomic_write` (`progress_store.gd:379`): temp file, flush, validate, rename, backup.
- A corrupt tail line (crash mid-append) is dropped and logged; earlier entries stay valid. A broken chain before the tail puts the wallet into read-only safe mode with the last valid balance; it never zeroes the balance.
- Spend and grant happen in one call that appends the entry before applying the effect; if the append fails the effect is not applied.
- Debug-only adjustments are refused in release builds (`OS.is_debug_build()`), and never through a user-controlled flag (SEC-IAP-001 rule).

## 7. Boosters as engine actions (D7)

- A booster is a new `PuzzleAction` kind that applies one existing effect. It goes through `PuzzleEngine`, is stored in session history (undoable), and is included in replay.
- It must not advance `move_number` (colour-switch phase, 03 §4) and must not count as a scoring move.
- Undoing a booster restores the board, **not** the coins (the purchase was the use). The UI states this before purchase.
- Offline checks per level: solvable without the booster; solvable after each allowed booster use from the start state; the booster does not reduce par below the lesson's intent (designer review).

## 8. Acceptance criteria

1. Ledger unit tests: idempotent earn keys; chain verification; corrupt-tail recovery; snapshot rebuild; refusal of `verified_purchase` and `test_only` in a release parse.
2. Fault-injection tests for atomic writes (pattern of `test_progress_store`).
3. No read or write of `entitlements.save` by wallet code (grep check in CI).
4. A test proving every vertical-slice level is solvable with a zero balance.
5. Model re-run with playtest-derived parameters before chapter 6 content is locked.

## Appendix A — model script

Run with `python -I economy_sim.py`. Not part of the build.

```python
"""Deterministic economy model for the commercial campaign (docs/commercial/04).

Model only: no player data exists. Parameters are proposals for owner review.
Run: python -I economy_sim.py
"""
import random

LEVELS = 100
CHAPTERS = 10

# Earn rules (proposal)
FIRST_CLEAR = 10          # once per level, first win only
STAR_BONUS = {1: 0, 2: 5, 3: 10}   # paid once per new best star tier (delta only)
CHAPTER_CLEAR = 50        # once per chapter, all 10 levels won
START_BALANCE = 100

# Spend rules (proposal)
HINT_COST = 30

# Player archetypes: P(1,2,3 stars on first win), hints wanted per level, replay-for-3-stars rate
ARCHETYPES = {
    "skilled":    {"stars": (0.05, 0.25, 0.70), "hint_rate": 0.02, "replay": 0.30},
    "average":    {"stars": (0.20, 0.45, 0.35), "hint_rate": 0.15, "replay": 0.15},
    "struggling": {"stars": (0.50, 0.40, 0.10), "hint_rate": 0.45, "replay": 0.05},
}


def difficulty_mult(level):
    # Assumption (unverified until playtests): hint demand rises 0.6x to 1.4x across chapters.
    return 0.6 + 0.8 * (level // 10) / (CHAPTERS - 1)


def run(p, seed):
    rng = random.Random(seed)
    bal = START_BALANCE
    low = bal
    earned = spent = hints = denied = 0
    curve = []
    for lv in range(LEVELS):
        r = rng.random()
        s = 1 if r < p["stars"][0] else (2 if r < p["stars"][0] + p["stars"][1] else 3)
        want = p["hint_rate"] * difficulty_mult(lv)
        n_hints = int(want) + (1 if rng.random() < want - int(want) else 0)
        for _ in range(n_hints):
            if bal >= HINT_COST:
                bal -= HINT_COST
                spent += HINT_COST
                hints += 1
            else:
                denied += 1  # player continues without a hint; every level stays solvable
        gain = FIRST_CLEAR + STAR_BONUS[s]
        if s < 3 and rng.random() < p["replay"]:
            gain += STAR_BONUS[3] - STAR_BONUS[s]
        if (lv + 1) % 10 == 0:
            gain += CHAPTER_CLEAR
        bal += gain
        earned += gain
        low = min(low, bal)
        if (lv + 1) % 10 == 0:
            curve.append(bal)
    return {"earned": earned, "spent": spent, "hints": hints, "denied": denied,
            "final": bal, "low": low, "chapter_end": curve}


def main():
    assert START_BALANCE >= HINT_COST * 3, "a new player must afford 3 hints"
    print("params: first_clear=%d star_bonus=%s chapter_clear=%d hint=%d start=%d seeds=200"
          % (FIRST_CLEAR, STAR_BONUS, CHAPTER_CLEAR, HINT_COST, START_BALANCE))
    for name, p in ARCHETYPES.items():
        rows = [run(p, seed) for seed in range(200)]

        def avg(k):
            return sum(r[k] for r in rows) / len(rows)

        ce = [round(sum(r["chapter_end"][i] for r in rows) / len(rows)) for i in range(CHAPTERS)]
        print("%-10s earned=%5.0f spent=%5.0f hints=%5.1f denied_avg=%4.1f denied_max=%d final=%5.0f min_balance_avg=%4.0f"
              % (name, avg("earned"), avg("spent"), avg("hints"), avg("denied"),
                 max(r["denied"] for r in rows), avg("final"), avg("low")))
        print("           balance at chapter ends:", ce)


if __name__ == "__main__":
    main()
```
