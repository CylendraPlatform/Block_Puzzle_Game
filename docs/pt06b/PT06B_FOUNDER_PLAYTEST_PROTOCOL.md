# PT-06-B — Founder Playtest Protocol (WP-B4)

**Status:** READY FOR FOUNDER PLAYTESTING — **Human Acceptance: PENDING**  
**Diagnostic Build:** `BlockPuzzle-PT06B-Diag.apk` (package ID `com.blockpuzzle.game.pt06b.diag`)  
**Note:** Automated solver/performance evidence is kept strictly separate from human feedback. Human acceptance remains `PENDING` until the Founder has played and reported results.

## 1. Priority Levels

Focus playtesting on these 7 levels (covering Chapter 1–3 transitions, Pilot C depth, and all advanced mechanics):

| Level | Name | Chapter | Focus / Why Prioritized |
|---|---|---|---|
| `a06` | *(Ch 1)* | Ch 1 | Early multi-piece sliding before advanced mechanics |
| `a11` | *(Ch 2)* | Ch 2 | Introduction of `unlock_when` gate |
| `a13` | *(Ch 2)* | Ch 2 | Introduction of `counter` gate |
| `a19` | *(Ch 2)* | Ch 2 | Soft `move_budget=14` challenge fairness |
| `a25` | *(Ch 3)* | Ch 3 | Introduction of `color_schedule` (color-switching gate) + `hidden` |
| `a28` | *(Ch 3)* | Ch 3 | Combined `blocker` + `color_schedule` + `hidden` + `unlock_when` |
| `a30` | *(Ch 3)* | Ch 3 | Campaign finale (`time=150s`, `move_budget=42`, all mechanics, M31 perf) |

## 2. Per-Level Capture Sheet

For each level, please record:

- **Perceived difficulty:** `1–10`
- **Enjoyment:** `1–10`
- **Control quality:** `1–10`
- **Desire to continue:** `1–10`
- **Completion time:** seconds / minutes
- **Retries & hint usage:** count of restarts, undos, and hints used
- **Confusing mechanics:** any unclear gate cue, counter, color-switch, or reveal
- **Observed friction:** any drag/exit snag, visual clutter, or pacing issue

### Blank Recording Table

| Level | Diff (1–10) | Enjoy (1–10) | Control (1–10) | Continue (1–10) | Time (s) | Retries / Hints | Confusing Mechanics | Observed Friction |
|---|---:|---:|---:|---:|---:|---|---|---|
| `a06` | | | | | | | | |
| `a11` | | | | | | | | |
| `a13` | | | | | | | | |
| `a19` | | | | | | | | |
| `a25` | | | | | | | | |
| `a28` | | | | | | | | |
| `a30` | | | | | | | | |

## 3. How to Launch on Samsung Galaxy M31

1. Install `BlockPuzzle-PT06B-Diag.apk` (`com.blockpuzzle.game.pt06b.diag`).
2. Open **Blockscapes PT-06-B Diag** -> tap **Alpha-30** (or **Play** in commercial mode) and select `a06`, `a11`, `a13`, `a19`, `a25`, `a28`, `a30`.
3. Note: This diagnostic package uses an isolated `user://` sandbox (`com.blockpuzzle.game.pt06b.diag`) and does not touch `com.blockpuzzle.game` or Classic saves.
