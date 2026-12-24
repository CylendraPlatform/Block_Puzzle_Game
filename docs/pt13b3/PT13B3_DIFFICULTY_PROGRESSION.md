# PT-13B3 Difficulty Progression (`a11`–`a15`)

**Source:** `docs/pt13b3/PT13B3_METRICS.json` and `docs/pt13a/PT13A_60_LEVEL_INVENTORY.csv`

---

## 1. Before vs. After (`a11`–`a15`)

| Level | Before Occ | After Occ | Before Free | After Free | Before Init Moves | After Init Moves | Before Init Exits | After Init Exits | Before Steps | After Steps |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **a11** | `0.314` | `0.471` | `24` | `18` | `29` | `11` | `0` | `0` | `16` | `17` |
| **a12** | `0.353` | `0.485` | `22` | `17` | `30` | `14` | `0` | `0` | `17` | `24` |
| **a13** | `0.441` | `0.526` | `19` | `18` | `18` | `15` | `0` | `0` | `17` | `25` |
| **a14** | `0.340` | `0.500` | `31` | `19` | `43` | `15` | `1` | `0` | `16` | `25` |
| **a15** | `0.343` | `0.488` | `23` | `22` | `33` | `17` | `3` | `0` | `10` | `35` |

---

## 2. Liberation Milestones (`PT13B3_METRICS.json`)

| Level | Initial Free / Moves | After 1st Exit | ~25% Exited (`round(0.25*N)`) | ~50% Exited (`round(0.50*N)`) | ~75% Exited (`round(0.75*N)`) |
|---|---|---|---|---|---|
| **a11** | `18` / `11` | `20` / `13` (`6` pcs) | `23` / `16` (`5` pcs) | `28` / `18` (`3` pcs) | `30` / `13` (`2` pcs) |
| **a12** | `17` / `14` | `20` / `18` (`6` pcs) | `22` / `15` (`5` pcs) | `27` / `18` (`3` pcs) | `29` / `10` (`2` pcs) |
| **a13** | `18` / `15` | `20` / `15` (`7` pcs) | `23` / `22` (`6` pcs) | `27` / `19` (`4` pcs) | `32` / `13` (`2` pcs) |
| **a14** | `19` / `15` | `20` / `18` (`7` pcs) | `23` / `11` (`6` pcs) | `28` / `10` (`4` pcs) | `34` / `15` (`2` pcs) |
| **a15** | `22` / `17` | `24` / `17` (`9` pcs) | `25` / `14` (`8` pcs) | `33` / `23` (`5` pcs) | `39` / `10` (`2` pcs) |

*(Human difficulty and enjoyment remain hypotheses pending Founder playtesting on `Blockscapes-PT13B3.apk`.)*
