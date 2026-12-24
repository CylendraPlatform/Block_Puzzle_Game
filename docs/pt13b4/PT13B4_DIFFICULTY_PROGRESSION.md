# PT-13B4 Difficulty Progression (`a16`–`a20`)

**Source:** `docs/pt13b4/PT13B4_METRICS.json` and `docs/pt13a/PT13A_60_LEVEL_INVENTORY.csv`

---

## 1. Before vs. After (`a16`–`a20`)

| Level | Before Occ | After Occ | Before Free | After Free | Before Init Moves | After Init Moves | Before Init Exits | After Init Exits | Before Steps | After Steps |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **a16** | `0.340` | `0.486` | `31` | `19` | `50` | `10` | `3` | `0` | `19` | `29` |
| **a17** | `0.286` | `0.568` | `25` | `16` | `37` | `7` | `2` | `0` | `11` | `32` |
| **a18** | `0.298` | `0.537` | `33` | `19` | `46` | `13` | `3` | `0` | `12` | `28` |
| **a19** | `0.265` | `0.556` | `25` | `12` | `29` | `9` | `0` | `0` | `14` | `14` |
| **a20** | `0.426` | `0.562` | `27` | `14` | `37` | `14` | `0` | `0` | `26` | `29` |

---

## 2. Liberation Milestones (`PT13B4_METRICS.json`, `~` denotes `round(p * N)`)

| Level | Initial Free / Moves | After 1st Exit | ~25% Exited (`round(0.25*N)`) | ~50% Exited (`round(0.50*N)`) | ~75% Exited (`round(0.75*N)`) |
|---|---|---|---|---|---|
| **a16** | `19` / `10` | `22` / `11` (`8` pcs) | `23` / `10` (`7` pcs) | `27` / `11` (`5` pcs) | `33` / `12` (`2` pcs) |
| **a17** | `16` / `7` | `18` / `8` (`8` pcs) | `20` / `12` (`7` pcs) | `24` / `14` (`5` pcs) | `31` / `7` (`2` pcs) |
| **a18** | `19` / `13` | `22` / `18` (`9` pcs) | `25` / `20` (`8` pcs) | `29` / `13` (`5` pcs) | `35` / `5` (`2` pcs) |
| **a19** | `12` / `9` | `15` / `11` (`5` pcs) | `17` / `10` (`4` pcs) | `19` / `7` (`3` pcs) | `22` / `5` (`2` pcs) |
| **a20** | `14` / `14` | `16` / `13` (`7` pcs) | `18` / `10` (`6` pcs) | `21` / `12` (`4` pcs) | `27` / `10` (`2` pcs) |

*(Human difficulty and enjoyment remain hypotheses pending Founder playtesting on `Blockscapes-PT13B4.apk`.)*
