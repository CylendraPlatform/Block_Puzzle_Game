# UI_DATA_BINDINGS — Blockscapes PT-05D-A

**Every number, name and state in Figma is illustrative.** That includes wallet 100/125/20, +25, Level 4/20, 02:00, quantities, prices 50/30, stars and progress 6/30. Godot is authoritative. Bind each element below; never copy the sample values.

| UI element (Figma layer / component prop) | Screens | Dynamic source (Godot) | Notes |
|---|---|---|---|
| `HUD/Wallet.Coins` | all with wallet | wallet balance from the economy/save service | update only after a confirmed transaction or settlement |
| `btn / Play` Sublabel | 01 | current campaign level id | "Continue · Level N" |
| Current level (`Panel/Level Title`) | 05A, 05B, 07, 09 | active level id + world name, or mode label for timed | Subtitle "Timed Challenge" only for timed levels |
| `Panel/World Title.Subtitle` | 02–04 | stars earned in world / 30, levels completed / 10 | from progression save |
| `Level Node.Number` | 02–04 | level id (1–30, ordered along the path) | never re-number |
| `Level Node.State` | 02–04 | progression: Locked / Available / Current / Completed | unlock rules belong to progression; no star-gating is introduced |
| Level Node stars | 02–04 | best stars for that level (0–3) | stars inside the Completed variant: set Earned/Unearned per slot |
| Locked-world banner | 03–04 | world lock status + requirement text | hide when unlocked |
| World switcher | 02–04 | world index/count; prev disabled at first world, next disabled at last | Disabled = grey Button/Icon state |
| `HUD/Moves.Moves` | 05A, 05B | PuzzleEngine move counter | |
| `HUD/Timer.Time` / `State` | 05B only | remaining time (mm:ss); Warning at a **runtime-configured threshold** | the node is absent on untimed levels; never imply all levels are timed |
| Board, cells, pieces, blockers, gates, counters, hidden cells | 05A, 05B | PuzzleEngine level definition + live state | Figma contents are EXAMPLE ARRANGEMENT |
| Instructions / gate conditions text | 05A, 05B | level definition / localisation | |
| `Booster Button` Undo | 05A, 05B | undo history availability | **free**: no quantity badge; Disabled when nothing to undo |
| `Booster Button` Hint `.Quantity` | 05A, 05B | hint inventory | in-game hint price comes from the economy config, not the Figma "30" |
| `Booster Button` Extra Time / Freeze | **05B only** | inventory | never shown on standard gameplay; Disabled when 0 or not applicable |
| `Shop Item Card.Price` | 06 | economy catalogue price | |
| `Shop Item Card.Owned` | 06 | inventory count | |
| `Shop Item Card` State | 06 | Default, or **Insufficient Funds** when balance < price, or **Disabled** when purchase is unavailable | Hint card is **Info Only**: not purchasable in the shop unless the implementation explicitly supports it |
| Victory star slots | 07 | stars for this attempt (0–3), slot i Earned if i < stars | never assume 3 |
| Reward amount (`reward /` chip) | 07 | settled reward amount | editable text |
| Reward settlement state | 07 | `new` (credited, wallet already updated) / `collected` (replay, no coins) / `pending` (awaiting save; wallet **not** updated) / `unavailable` (no reward) | never show pending or unavailable as received |
| `btn / next` Sublabel | 07 | next level id | hide/disable if none |
| Settings toggles | 08 | persisted Sound Effects and Haptics settings | Music row intentionally absent until supported |
| Dialogs | 09 family | engine/service events: restart, leave, time-out, insufficient coins (shortfall amount), save failure, pending settlement | text amounts bound, not hardcoded |

## Standard vs timed gameplay

| | Standard (05A) | Timed (05B) |
|---|---|---|
| Timer pill | absent | present |
| Boosters | Undo, Hint | Undo, Hint, Extra Time (+15 s), Freeze (10 s) |
| Effect values (15 s, 10 s) | — | from economy/booster config |

## Not supported (do not add)

Real-money purchases, gems, lives, daily missions, ads, notifications, analytics toggles, music toggle (until confirmed), Classic/legacy modes, developer controls.
