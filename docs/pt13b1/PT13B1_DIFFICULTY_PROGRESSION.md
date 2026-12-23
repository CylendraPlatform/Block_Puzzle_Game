# PT-13B1 Difficulty Progression & Calibration

**Source:** `docs/pt13b1/PT13B1_METRICS.json` and `docs/pt13a/PT13A_60_LEVEL_INVENTORY.csv`

---

## 1. Before vs. After (`a21`–`a25`)

| Level | Before Occ | After Occ | Before Free | After Free | Before Init Moves | After Init Moves | Before Init Exits | After Init Exits | Before Steps | After Steps |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **a21** | `0.370` | `0.500` | `29` | `16` | `39` | `10` | `0` | `0` | `22` | `23` |
| **a22** | `0.404` | `0.514` | `28` | `18` | `36` | `11` | `2` | `0` | `20` | `24` |
| **a23** | `0.391` | `0.595` | `28` | `15` | `44` | `9` | `0` | `0` | `31` | `34` |
| **a24** | `0.400` | `0.524` | `27` | `20` | `39` | `15` | `0` | `0` | `27` | `39` |
| **a25** | `0.340` | `0.558` | `31` | `19` | `35` | `15` | `0` | `0` | `16` | `38` |

---

## 2. Campaign Continuity Comparison (`a16`–`a35`)

| Section | Levels | Occupancy Range | Free Cells Range | Init Moves Range | Witness Steps Range | Voids |
|---|---|---:|---:|---:|---:|---:|
| **W2 End (Unchanged)** | `a16`–`a20` | `0.265`–`0.426` | `25`–`33` | `29`–`50` | `11`–`26` | `0/5` |
| **W3 Bridge (PT-13B1)** | `a21`–`a25` | `0.500`–`0.595` | `15`–`20` | `9`–`15` | `23`–`39` | `5/5` |
| **W3 End (Unchanged)** | `a26`–`a30` | `0.413`–`0.455` | `24`–`27` | `27`–`38` | `24`–`34` | `0/5` |
| **W4 Opening (Approved)** | `a31`–`a35` | `0.793`–`0.860` | `6`–`8` | `5`–`12` | `31`–`63` | `5/5` |

### Remaining Gap for PT-13B2 (`a26`–`a30`)
As expected for a bounded 5-level batch, `a26`–`a30` remain unchanged at `0.413`–`0.455` occupancy (`24`–`27` free cells, `0` voids), so the remaining bridge from `~0.56` occupancy (`a25`) up to `0.793` occupancy (`a31`) will be completed in the separately authorized **PT-13B2** batch (`a26`–`a30`).

---

## 3. Liberation Milestones (`PT13B1_METRICS.json`)

| Level | Initial Free / Moves | After 1st Exit | After 25% Exited | After 50% Exited | After 75% Exited |
|---|---|---|---|---|---|
| **a21** | `16` / `10` | `19` / `12` (`7` pcs) | `21` / `14` (`6` pcs) | `25` / `10` (`4` pcs) | `28` / `7` (`2` pcs) |
| **a22** | `18` / `11` | `20` / `13` (`8` pcs) | `22` / `15` (`7` pcs) | `27` / `12` (`5` pcs) | `33` / `13` (`2` pcs) |
| **a23** | `15` / `9` | `17` / `11` (`9` pcs) | `20` / `11` (`8` pcs) | `28` / `11` (`5` pcs) | `34` / `8` (`2` pcs) |
| **a24** | `20` / `15` | `22` / `21` (`10` pcs) | `25` / `15` (`8` pcs) | `31` / `11` (`5` pcs) | `35` / `5` (`3` pcs) |
| **a25** | `19` / `15` | `22` / `18` (`10` pcs) | `25` / `15` (`8` pcs) | `30` / `9` (`5` pcs) | `36` / `12` (`3` pcs) |

*(Note: Human difficulty and enjoyment remain hypotheses pending Founder playtesting on `Blockscapes-PT13B1.apk`.)*
