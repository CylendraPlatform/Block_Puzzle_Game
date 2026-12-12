# 04 — Game Economy Specification

Status: DRAFT rev 2 (owner review of PR #40) · Baseline D7, D5, D6, D2, OI-6, OI-10 · Code baseline `origin/main` 8b62f3f

## 1. Principles (owner decisions)

1. **One soft currency: coins** (D7). The GDD's "gold" is retired; see `DOC_RECONCILIATION.md`.
2. Coins are **earned** through gameplay and optional rewards. **Coins are not sold at launch.**
3. Real ads, real purchases and remote analytics stay **disabled** (D7). Turning any of them on first requires escalation to governance profile G2 (D2).
4. Every mandatory level is solvable without spending (D5). Running out of coins never blocks progress: the dead-end check and rewind are free (02 §5). No challenge is made frustrating to drive spending.
5. The wallet is a dedicated, auditable local store with an append-only transaction ledger, **separate from the IAP entitlement file** (`entitlements.save`), with provenance on every transaction (D7).
6. Proportionality (G1, offline): plain files under `user://`, no database, no broker, no external service.

## 2. Current state (VERIFIED, `origin/main` 8b62f3f)

- `scripts/services/iap_service.gd` (after SEC-IAP-001, PR #39 merge 8b62f3f): entitlements carry provenance (`verified_purchase`, `test_only`, `legacy_unverified`); the save is format 2; the stub provider grants `test_only` entitlements only in debug builds and is blocked in release; the coin field is split into `test_only` and `legacy_unverified` and is honoured only in debug simulation.
- No code earns, spends or displays coins. No ledger. Restore is a no-op.
- `entitlements.save` is overwritten in place (`iap_service.gd:147-153`), not atomically.
- In-level play state (`PuzzleSessionV2`) lives in memory only; no mid-level save was found (INFERRED from `puzzle_session_v2.gd` and `game_screen.gd`; to be confirmed by a test in R6). The lifecycle in §6 relies on this and must be revisited if mid-level saving is ever added.

**Decision consequence:** the new wallet does **not** import any coin value from `entitlements.save`. Those values were never earned through gameplay (`legacy_unverified`) or exist only for tests (`test_only`). The legacy file is left untouched.

## 3. Earn rules (simulation parameters, OI-10)

These numbers are approved **only as simulation parameters**, not as final balance.

| Source | Amount | Frequency | Idempotency key |
|---|---|---|---|
| Starting balance | 100 | once per install | `grant:start` |
| First completion of a level | 10 | once per level | `earn:first_clear:<level_id>` |
| New best star tier | 2 stars +5, 3 stars +10 (delta over the previous best) | once per tier per level | `earn:stars:<level_id>:<tier>` |
| Chapter clear (all mandatory levels completed) | 50 | once per chapter | `earn:chapter:<chapter_id>` |
| Optional challenge completed (02 §4.2–4.3) | 15 | once per level per challenge kind | `earn:challenge:<level_id>:<kind>` |

Replays never earn first-clear coins again. Rewarded ads are not an earn source at launch.

## 4. Spend rules (simulation parameters, OI-10)

| Item | Cost | Charged when | Star cap |
|---|---|---|---|
| Hint: next step (ON_OPTIMAL or SOLVABLE_OFF_PATH, 02 §5.2) | 30 | a next move is actually shown | 2 (OI-3) |
| Dead-end check, UNKNOWN result, rewind, return point | free | — | none |
| Booster: clear blocker | 60 | consumption rule, 02 §6 | 2 |
| Booster: reveal piece | 40 | on application | 2 |

The model uses a single booster price of 50. Undo and Restart are always free. A spend that would take the balance below 0 is refused; there is no debt.

## 5. Model and sensitivity (simulation, not player data)

**Every behavioural input is an ASSUMPTION** (UNVERIFIED): archetype star distributions, hint demand per level, its growth across chapters, replay rates, booster rates. The model is deterministic (fixed seeds 0–199) and is re-run with playtest-derived inputs before chapter 6 content is locked. Script: Appendix A. The "assisted attempt caps at 2 stars" rule (OI-3) is modelled.

### 5.1 Scenarios

| Scenario | Assumption changed |
|---|---|
| baseline | archetypes as in Appendix A; hint demand rises 0.6× → 1.4× across chapters |
| late_hint_demand_x2 | hint demand doubled again in chapters 8–10 |
| low_completion | 25% of levels need about one extra hint before completion |
| no_replays | nobody replays for stars |
| frequent_boosters | booster use six times the baseline rate |
| never_hints | hint demand zero |
| zero_start_coins | starting balance 0 |

### 5.2 Results (averages over 200 seeds, 100 levels)

```
scenario             archetype   earned   spent   used  denied  dmax   final    low
baseline             skilled       2371      64    2.1     0.0     0    2407    100
baseline             average       2114     536   16.5     0.0     0    1677     97
baseline             struggling    1812    1581   49.4     0.5    11     331     68
late_hint_demand_x2  skilled       2370      86    2.9     0.0     0    2384    100
late_hint_demand_x2  average       2104     728   22.9     0.0     0    1476     97
late_hint_demand_x2  struggling    1812    1835   58.3     9.0    25      77     16
low_completion       skilled       2312     820   27.3     0.0     0    1593     94
low_completion       average       2084    1289   41.6     0.0     2     894     82
low_completion       struggling    1809    1825   59.0    15.8    36      84     11
no_replays           skilled       2315      64    2.1     0.0     0    2351    100
no_replays           average       2045     536   16.5     0.0     0    1608     96
no_replays           struggling    1774    1574   49.2     0.7    13     300     65
frequent_boosters    skilled       2371      64    2.1     0.0     0    2407    100
frequent_boosters    average       2096    1046   26.8     0.0     3    1150     84
frequent_boosters    struggling    1809    1826   51.5    23.5    36      84     11
never_hints          skilled       2375       0    0.0     0.0     0    2475    100
never_hints          average       2135     100    2.0     0.0     0    2135     99
never_hints          struggling    1833     260    5.2     0.0     0    1673     96
zero_start_coins     skilled       2371      63    2.1     0.0     1    2307      0
zero_start_coins     average       2114     526   16.2     0.3     2    1588      0
zero_start_coins     struggling    1812    1529   48.0     2.0    13     283      0
```
`used` = hints and boosters bought; `denied` = requests refused for lack of coins (the player continues unassisted; every level stays solvable); `dmax` = worst seed; `low` = average lowest balance.

Sensitivity of the struggling archetype against baseline: late_hint_demand_x2 final −254 / denied +8.5; low_completion −247 / +15.3; frequent_boosters −247 / +23.0; never_hints +1,342 / −0.5; zero_start_coins −48 / +1.5; no_replays −31 / +0.2.

### 5.3 Findings

- **E-F1, affordability under baseline assumptions holds:** a struggling player is refused 0.5 requests on average over 100 levels.
- **E-F2, affordability is most sensitive to demand, not to income details.** The three inputs that drive refusals are hint demand in late chapters, the share of levels where players get stuck, and booster frequency (each raises refusals by 8–24 for struggling players). Starting balance and replays barely matter. These demand inputs are exactly what playtests measure, so they are the first parameters to re-estimate.
- **E-F3, accumulation is driven by hint usage and skill.** Players who rarely use hints end with about 2,100–2,500 coins. The decisive assumption is the hint-demand rate, not the earn amounts.
- **E-F4, a zero balance never blocks progress** by design (free dead-end check and rewind; levels solvable unassisted), and the zero-start scenario changes outcomes by under 50 coins.
- **Tuning levers, in order of preference:** raise the chapter-clear reward; lower the hint price; only then revisit other earn amounts. No lever may introduce artificial difficulty.

## 6. Wallet, ledger and transaction lifecycle (D7)

### 6.1 Files
- `user://wallet/ledger.jsonl` — append-only, one JSON object per line, hash-chained.
- `user://wallet/wallet.save` — snapshot `{format, balance, last_seq, ledger_digest}` for fast load; always derivable from the ledger; written with the `ProgressStore._atomic_write` pattern (`progress_store.gd:379-405`: temp file, flush, read-back check, backup, rename).

### 6.2 Ledger entry (synthetic example)
```json
{"seq": 42, "ts": "2026-12-12T10:15:00Z", "txn": "b7e1…(128-bit random hex)", "kind": "reserve",
 "amount": -60, "item": "booster:clear_blocker", "level": "c05-01", "attempt": "a3f…",
 "provenance": "gameplay", "build": "release", "prev": "<sha256 of entry 41>"}
```
- `kind`: `grant` · `earn` · `reserve` (debit, amount < 0) · `settle` (amount 0, closes a reservation) · `release` (credit back, amount > 0, with `reason`: `rejected`, `undone`, `restart`, `left` or `recovered_unsettled`) · `adjust` (debug builds only).
- `provenance`: `gameplay` · `test_only` (debug simulation; never counted in a release build, as in SEC-IAP-001) · `legacy_unverified` (never counted). `verified_purchase` is reserved for a future G2 phase and is **rejected** by the release parser.
- `prev` chains entries, so truncation or edits are detectable (tamper-evident, not tamper-proof: this is a local offline store).
- Balance = sum of counted `grant` + `earn` + `release` − sum of counted `reserve`.

### 6.3 Lifecycle of a spend

```
 request(txn) ──> RESERVED ──apply(txn, 1) accepted──> APPLIED ──win, live──> SETTLED   (coins spent)
                     │                                  │    ^
                     │ engine rejects                   │    │ apply(txn, n+1) accepted
                     │                                  v    │ (same attempt, same item)
                     │                               DORMANT ┘   (Undo removed the live application)
                     │                                  │
                     v                                  │ win while not live; restart or leave (also from APPLIED)
                  RELEASED <────────────────────────────┘   RELEASED (coins returned)
                     ^
                     └── recovery on next load: any txn without a terminal entry
```

States RESERVED, APPLIED and DORMANT are in-memory states of one reservation; the ledger records only `reserve` and exactly one terminal entry, `settle` or `release`; the two are mutually exclusive. APPLIED means the reservation has a **live application** in the current session state; DORMANT means it had one and Undo removed it.

1. **Request.** On confirm, the UI creates a `txn` id (128-bit random) and disables the button until the call returns. Retries of the same request reuse the same `txn`.
2. **Reserve.** `Wallet.reserve(txn, item, cost, level, attempt)`: if a `reserve` with this `txn` exists, return its current state and write nothing (idempotent). If balance < cost, refuse and write nothing. Otherwise append `reserve` durably, then return RESERVED. The effect is never attempted before the reservation is durable.
3. **Apply.** `PuzzleSessionV2` applies a booster action carrying `(txn, app_seq)`, where `app_seq` counts applications of that `txn` (1 for the first, 2 after one Undo and reapply, and so on). The session accepts it only if all of these hold:
   - the reservation is open (RESERVED or DORMANT) and belongs to this level and attempt, for the same booster kind;
   - the current session state holds **no live application** for this `txn` (at most one simultaneous effect per `txn`);
   - `app_seq` is exactly one more than the highest `app_seq` the session has accepted for this `txn` (a repeated or stale `(txn, app_seq)` is refused, so a retried signal cannot apply twice);
   - no other application of this `txn` is pending.

   An accepted action records a **live application** `{txn, app_seq, kind, target}` in the session state, next to the effect it produced. If the engine rejects the action (illegal target, not on the level allow-list, target gone): for `app_seq = 1` the wallet calls `release(txn, "rejected")` at once; for a later `app_seq` the reservation stays DORMANT and is closed at attempt end like any other.
3a. **Undo and reapply.** The live-application record is part of the snapshot that Undo restores (`puzzle_session_v2.gd:28-35` snapshots the whole session state). Undoing the booster move therefore removes the effect **and** its live-application record together; the reservation becomes DORMANT. The player can reapply the same booster kind in the same attempt: the UI reuses the open `txn` with the next `app_seq`, and **no new `reserve` is written**, so nothing is charged again. While a DORMANT reservation exists, the booster button for that kind reapplies it instead of creating a new `txn`. Undo across a reapplication works the same way.
3b. **Pending guard.** Between the tap and the session's answer, the reservation is marked `pending` in memory and the button is disabled. A second activation while `pending` (double tap, repeated signal, a second button press from another UI path) returns the pending state and starts nothing: no second `reserve`, no second application.
4. **Hints** follow the same lifecycle: reserve, compute; if no next move is delivered (DEAD_END or UNKNOWN) release; if delivered, settle at once.
5. **Settle or release (owner-confirmed policy).**
   - **Information items** (hint, reveal piece) settle immediately after delivery. Undo, Restart and Leave never refund delivered information.
   - **Board-changing boosters** close when the attempt ends:
     - **Win:** settle **only if the final session state holds this `txn`'s own live application**; otherwise release with reason `undone`.
     - **Restart:** release with reason `restart`, whether the application is live, dormant or never applied.
     - **Leave** an unfinished attempt (back, quit to menu, app closed): release with reason `left`.
   - **Terminal writes are guarded.** `Wallet.settle(txn)` and `Wallet.release(txn, reason)` first check the ledger: if the `txn` already has a terminal entry they write nothing and return the existing outcome. A second Restart, a repeated refund request or a refund racing a settle therefore can never produce a second credit or turn SETTLED into RELEASED (or the reverse).

   At a win, the decision reads the tracked application record, never the board: a board that merely looks as if the booster had acted (for example, the same blocker gone or the same piece revealed because a natural trigger fired) does not settle a reservation whose application was undone. Conversely, a live application settles even if a natural trigger would later have produced the same result, because the booster delivered the effect first. A natural trigger acting on a target the booster already changed is a normal engine event and does not touch the reservation.
6. **Recovery.** On wallet load, every `txn` whose last entry is `reserve` is released with reason `recovered_unsettled`, through the same guarded `release`, so recovery is idempotent: a crash during recovery followed by another load writes no second refund. This is justified because in-level play state is not persisted (§2): if the app died mid-attempt, the board, and with it any applied effect, is gone.

### 6.4 Failure cases

| Case | What happens | Coins | Effect |
|---|---|---|---|
| Debit succeeds, booster execution fails | engine rejection triggers `release(rejected)`; if the app dies first, recovery releases | returned | not applied |
| Crash after durable debit, before the effect | recovery finds RESERVED and releases | returned | not applied |
| Crash after the effect, before any session save | the attempt's board is lost (not persisted); recovery releases | returned | lost with the board |
| Retry after an uncertain outcome | same `txn`: reserve is a no-op returning the current state; a repeated `(txn, app_seq)` is refused | charged at most once | applied at most once per `app_seq` |
| Duplicate activation while an application is pending | `pending` guard returns the pending state; no second `reserve`, no second application (§6.3 step 3b) | charged once | one live application |
| Undo after a board booster | Undo removes the effect and its live-application record together; reservation becomes DORMANT; reapplying the same kind in the same attempt reuses the `txn` with the next `app_seq` (no new charge); at a win, release(`undone`) unless an application is live | spent only if live at the win | at most one live at a time |
| Restart or leave with a board booster reserved (live, dormant or not yet applied) | release(`restart`) or release(`left`); the new attempt starts without the effect | returned | removed with the attempt |
| Repeated Restart, or a duplicate refund request | guarded terminal write: the `txn` is already RELEASED, nothing is written | refunded once | — |
| Crash after a win, before `settle` is written | recovery releases (`recovered_unsettled`); the player keeps the coins (same accepted limitation as RK-17) | returned | already delivered |
| Same result reached by a natural trigger | settlement reads the live-application record, not the board (§6.3 step 5) | settled only for a live booster application | — |
| Undo, Restart or Leave after an information item (hint, reveal) | the information was delivered; no refund | spent | delivered |
| Ledger tail corrupt (crash mid-append) | last partial line dropped. If it was a `reserve`, nothing was charged; if it was a `settle`, the reservation is released on recovery (player keeps the coins) | never lost | — |
| Chain broken before the tail (file edited) | read-only safe mode with the last valid balance; spending disabled, earning queued; never zeroes the balance | kept | — |
| Snapshot and ledger disagree | the ledger wins; snapshot rebuilt | — | — |

### 6.5 Correctness argument

Invariants, each enforced by code and test:
- **I1.** A `txn` has at most one `reserve` entry (checked on append and on load).
- **I2.** A session accepts a booster action `(txn, app_seq)` only if the `txn` has an open reservation for this level, attempt and kind, no live application of that `txn` exists in the current state, no application is pending, and `app_seq` is the next unused number. Consequently at most one application of a `txn` is live at any time, and each `app_seq` is applied at most once.
- **I3.** Every `reserve` receives exactly one terminal entry, `settle` or `release` (mutually exclusive): at delivery, at the win, at restart or leave, or by recovery on the next load. Terminal writes are guarded, so a later settle or release on the same `txn` writes nothing.
- **I4.** `settle` is written only when the item was delivered: the hint was shown, the piece revealed, or the level was **won** while the final session state held a live application record for the board booster's `txn`. Restart and Leave always release board boosters.

From I1, every reapplication within an attempt reuses the one `reserve`, so Undo and reapply never charge twice. From I2, retries, stale signals and duplicate activations can never create a second simultaneous effect. I4 ties settlement to the tracked application at a win, so an independent natural trigger can neither cause a charge nor prevent a refund. From I3, no path refunds twice, or both charges and refunds the same `txn`. From I3 and I4, coins leave the wallet permanently only for a delivered item; every other path ends in `release`. Every recovery path errs in the player's favour; the worst case is a free item after a crash, which is acceptable for an offline game with no paid currency.

**Accepted limitation:** killing the app right after an information item is delivered but before its `settle` is written (a window of one file append) refunds that item. The information leak is minor and documented (RK-17); no mitigation beyond the immediate settle is proposed.

### 6.6 Rules
- Debug-only adjustments are refused in release builds (`OS.is_debug_build()`), never enabled by a user-controlled flag (SEC-IAP-001 rule).
- Wallet code never reads or writes `entitlements.save` (CI grep check).

## 7. Coin sinks (OI-6)

Planned, optional and non-pay-to-win; **deferred until the economy has been playtested**:
- cosmetic board themes and piece skins (the theme registry exists: `scripts/presentation/theme_registry.gd`);
- cosmetic chapter-map decorations.

No sink may affect puzzle difficulty, stars or progression. **No wallet caps** (OI-6).

## 8. Acceptance criteria (QG-ECON)

1. Ledger unit tests: idempotent earn keys; chain verification; corrupt-tail recovery; snapshot rebuild; refusal of `verified_purchase` and `test_only` in a release parse.
2. Lifecycle tests for every row of §6.4, using fault injection after reserve, after apply, before settle and mid-append; each test checks I1–I4 and the final balance.
3. Property test: a random sequence of requests, duplicates, retries, undos, reapplications, natural triggers, crashes and reloads never produces two live applications of one `txn`, more than one `reserve` per `txn`, or a `settle` without a live application or delivery.
3a. Scenario tests (board booster, cost 50, starting balance 100; each checks the ledger, the final balance and I1–I4):

| Scenario | Expected ledger for the `txn` | Final balance | Effect |
|---|---|---|---|
| Apply → Undo → Reapply → Win | `reserve` once; `settle` once | 50 | live at the win (`app_seq` 2) |
| Apply → Undo → Reapply → Restart | `reserve` once; `release(restart)` once | 100 | removed with the attempt; the new attempt needs a new `txn` |
| Apply → Restart → Restart (repeated Restart) | `reserve` once; `release(restart)` once; the second Restart writes nothing for this `txn` | 100 | none |
| Apply → Leave (unfinished attempt) | `reserve` once; `release(left)` once | 100 | none |
| Apply → Restart; a duplicate refund request for the same `txn` arrives | `reserve` once; `release(restart)` once; the duplicate returns RELEASED and writes nothing | 100 | none |
| Apply → Win; then a refund request for the same `txn` | `reserve`, `settle`; the refund request returns SETTLED and writes nothing | 50 | live at the win |
| Crash after `reserve` → load → crash during recovery → load | `reserve` once; `release(recovered_unsettled)` once | 100 | none |
| Hint delivered → Undo → Restart → Leave (hint cost taken as 50 for this test) | `reserve`, `settle`; no refund | 50 | information delivered |
| Apply → Undo; the same board result then occurs through a natural trigger; Win | `reserve` once; `release(undone)` | 100 | produced by the natural trigger, not the booster |
| Natural trigger first removes the target, then the booster is requested on it | `reserve`; engine rejects (target gone); `release(rejected)` | 100 | none |
| Duplicate activation while the first application is pending | one `reserve`; second activation returns the pending state; one `settle` or `release` | 50 or 100 per the first application's outcome | one live application |
4. Atomic-write fault injection for `wallet.save` (pattern of `test_progress_store`).
5. No wallet access to `entitlements.save` (CI grep).
6. Every vertical-slice level solvable with a zero balance (solver check).
7. Model re-run with playtest-derived inputs before chapter 6 content is locked; results appended to this section.

## Appendix A — model script

Run with `python -I economy_sim_v2.py`. Not part of the build.

```python
"""Deterministic economy model with sensitivity scenarios (docs/commercial/04 §5).

Model only. Every behavioural input below is an ASSUMPTION, not player data.
Run: python -I economy_sim_v2.py
"""
import random

LEVELS, CHAPTERS, SEEDS = 100, 10, 200

BASE_PARAMS = {  # simulation parameters (OI-10), not final balance
    "first_clear": 10, "star_bonus": {1: 0, 2: 5, 3: 10}, "chapter_clear": 50,
    "start": 100, "hint_cost": 30, "booster_cost": 50,
}

ARCHETYPES = {  # ASSUMPTIONS
    "skilled":    {"stars": (0.05, 0.25, 0.70), "hint_rate": 0.02, "replay": 0.30, "booster_rate": 0.00},
    "average":    {"stars": (0.20, 0.45, 0.35), "hint_rate": 0.15, "replay": 0.15, "booster_rate": 0.02},
    "struggling": {"stars": (0.50, 0.40, 0.10), "hint_rate": 0.45, "replay": 0.05, "booster_rate": 0.05},
}

SCENARIOS = {  # each overrides assumptions of the baseline
    "baseline": {},
    "late_hint_demand_x2": {"late_mult": 2.0},          # chapters 8-10 hint demand doubled again
    "low_completion": {"stuck_rate": 0.25},            # 25% of levels need extra hints to complete
    "no_replays": {"replay_scale": 0.0},
    "frequent_boosters": {"booster_scale": 6.0},
    "never_hints": {"hint_scale": 0.0},
    "zero_start_coins": {"start": 0},
}


def demand_mult(level, late_mult):
    m = 0.6 + 0.8 * (level // 10) / (CHAPTERS - 1)
    if level >= 70:
        m *= late_mult
    return m


def draws(rng, rate):
    return int(rate) + (1 if rng.random() < rate - int(rate) else 0)


def run(arch, sc, seed):
    p = dict(BASE_PARAMS)
    p["start"] = sc.get("start", p["start"])
    rng = random.Random(seed)
    bal = low = p["start"]
    earned = spent = used = denied = 0
    for lv in range(LEVELS):
        r = rng.random()
        s = 1 if r < arch["stars"][0] else (2 if r < sum(arch["stars"][:2]) else 3)
        want = arch["hint_rate"] * sc.get("hint_scale", 1.0) * demand_mult(lv, sc.get("late_mult", 1.0))
        if rng.random() < sc.get("stuck_rate", 0.0):
            want += 1.0
        wants = [("hint", p["hint_cost"])] * draws(rng, want)
        wants += [("booster", p["booster_cost"])] * draws(rng, arch["booster_rate"] * sc.get("booster_scale", 1.0))
        level_used = 0
        for _, cost in wants:
            if bal >= cost:
                bal -= cost; spent += cost; used += 1; level_used += 1
            else:
                denied += 1  # player continues unassisted; every level stays solvable (D5)
        if level_used and s == 3:
            s = 2  # OI-3: an assisted attempt caps at 2 stars
        gain = p["first_clear"] + p["star_bonus"][s]
        if s < 3 and rng.random() < arch["replay"] * sc.get("replay_scale", 1.0):
            gain += p["star_bonus"][3] - p["star_bonus"][s]
        if (lv + 1) % 10 == 0:
            gain += p["chapter_clear"]
        bal += gain; earned += gain
        low = min(low, bal)
    return earned, spent, used, denied, bal, low


def summarize(arch, sc):
    rows = [run(arch, sc, seed) for seed in range(SEEDS)]
    n = len(rows)
    avg = [sum(r[i] for r in rows) / n for i in range(6)]
    return {"earned": avg[0], "spent": avg[1], "used": avg[2], "denied": avg[3],
            "denied_max": max(r[3] for r in rows), "final": avg[4], "low": avg[5]}


def main():
    print("params:", BASE_PARAMS, "seeds:", SEEDS)
    print("%-20s %-10s %7s %7s %6s %7s %5s %7s %6s" % ("scenario", "archetype", "earned", "spent", "used", "denied", "dmax", "final", "low"))
    results = {}
    for sname, sc in SCENARIOS.items():
        for aname, arch in ARCHETYPES.items():
            r = summarize(arch, sc)
            results[(sname, aname)] = r
            print("%-20s %-10s %7.0f %7.0f %6.1f %7.1f %5d %7.0f %6.0f" % (sname, aname, r["earned"], r["spent"], r["used"], r["denied"], r["denied_max"], r["final"], r["low"]))
    print("\nsensitivity (struggling archetype, change vs baseline):")
    b = results[("baseline", "struggling")]
    for sname in SCENARIOS:
        if sname == "baseline":
            continue
        r = results[(sname, "struggling")]
        print("  %-20s final %+6.0f  denied %+5.1f" % (sname, r["final"] - b["final"], r["denied"] - b["denied"]))
    # invariants of the model
    assert all(r["earned"] > 0 for r in results.values())
    assert results[("never_hints", "struggling")]["spent"] <= results[("baseline", "struggling")]["spent"]


if __name__ == "__main__":
    main()
```
