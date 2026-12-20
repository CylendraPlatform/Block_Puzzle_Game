# PT-12A — Repetition and Variety Matrix

**Audit Scope:** `a01`–`a60` (60 campaign levels)  
**Source Data:** [PT12A_LEVEL_INVENTORY.csv](file:///D:/Block_Puzzle_Game_AG/docs/pt12a/PT12A_LEVEL_INVENTORY.csv)

---

## 1. Documented Similarity Methodology

Structural similarity between every pair of levels `(a_i, a_j)` across the 60-level campaign was computed via Jaccard similarity over each level's structural feature fingerprint (grid dimensions, gate-side topology, void/wall presence, gate mechanics, and piece-shape/size composition), rather than color palette alone.

- **Pairs with Jaccard >= 0.80:** `134` total pairs across the 60-level campaign.
- **Pairs with Jaccard = 1.000 (Exact Structural Fingerprint Match):** `15` pairs, all located in Worlds 4–6.

---

## 2. Exact Structural Fingerprint Matches (`Jaccard = 1.000`)

| World | Pair | Jaccard | Primary Cause |
|---|---|---:|---|
| W4 | `a36 <-> a39` | 1.000 | Identical `7x7` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W5 | `a41 <-> a48` | 1.000 | Identical `7x7` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W5 | `a42 <-> a44` | 1.000 | Identical `7x7` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W5 | `a42 <-> a47` | 1.000 | Identical `7x7` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W5 | `a44 <-> a47` | 1.000 | Identical `7x7` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W5 | `a45 <-> a49` | 1.000 | Identical `7x7` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W5 | `a46 <-> a50` | 1.000 | Identical `7x7` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W6 | `a51 <-> a53` | 1.000 | Identical `8x8` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W6 | `a52 <-> a55` | 1.000 | Identical `8x8` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W6 | `a52 <-> a59` | 1.000 | Identical `8x8` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W6 | `a54 <-> a58` | 1.000 | Identical `8x8` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W6 | `a55 <-> a59` | 1.000 | Identical `8x8` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W6 | `a56 <-> a57` | 1.000 | Identical `8x8` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W6 | `a56 <-> a60` | 1.000 | Identical `8x8` `B+L+R+T` gate topology + matching piece/void fingerprint |
| W6 | `a57 <-> a60` | 1.000 | Identical `8x8` `B+L+R+T` gate topology + matching piece/void fingerprint |

### Notable High-Similarity Pairs (`0.90 <= Jaccard < 1.00`)
- `a20 <-> a22`: `0.947` (bridges World 2 finale into World 3)
- `a35 <-> a39`: `0.944`
- `a35 <-> a36`: `0.944`
- `a11 <-> a19`: `0.933`
- `a05 <-> a06`: `0.933`

---

## 3. Consecutive Identical Grid + Gate-Side Clusters

`16` consecutive level pairs share both identical board dimensions (`dims`) and identical gate-side arrangements (`gate_sides`):

| Range | Count of Consecutive Pairs | Shared Grid & Gate Sides |
|---|---:|---|
| `a05`–`a06`, `a06`–`a07` | 2 | `6x6 B+L+R+R+T` |
| `a22`–`a23`, `a23`–`a24` | 2 | `7x7 B+B+L+R+T` |
| `a26`–`a27` | 1 | `7x7 B+B+L+R+T` |
| `a29`–`a30` | 1 | `7x7 B+B+L+R+T` |
| `a33`–`a34` | 1 | `8x8 B+L+R+T` |
| `a35`–`a36` | 1 | `7x7 B+L+R+T` |
| `a38`–`a39`, `a39`–`a40` | 2 | `7x7 B+L+R+T` |
| `a42`–`a43`, `a43`–`a44`, `a44`–`a45` | 3 | `7x7 B+L+R+T` |
| `a55`–`a56`, `a56`–`a57` | 2 | `8x8 B+L+R+T` |
| `a59`–`a60` | 1 | `8x8 B+L+R+T` |

**Impact:** Consecutive levels with identical `7x7`/`8x8` silhouettes and `B+L+R+T` gate layouts create strong visual and strategic monotony, particularly in Worlds 4–6 where `a38`–`a40`, `a42`–`a45`, `a55`–`a57`, and `a59`–`a60` form multi-level streaks.

---

## 4. Gate & Geometry Diversity Audit

| World | Multicolor Gates (Levels) | Cycling Gates (Levels) | Levels with Internal Voids | Dominant Gate Pattern |
|---|---:|---:|---:|---|
| W1 (`a01`–`a10`) | 0/10 | 0/10 | 0/10 | Rectangular `6x6` (`B+L+R+R+T` cluster in `a05`–`a07`) |
| W2 (`a11`–`a20`) | 0/10 | 0/10 | 0/10 | Rectangular boards |
| W3 (`a21`–`a30`) | 2/10 | 2/10 | 0/10 | `7x7 B+B+L+R+T` |
| W4 (`a31`–`a40`) | 10/10 | 0/10 | 10/10 | `7x7`/`8x8` `B+L+R+T` + 100% multicolor gate usage |
| W5 (`a41`–`a50`) | 10/10 | 0/10 | 10/10 | `7x7 B+L+R+T` + 100% multicolor gate usage |
| W6 (`a51`–`a60`) | 10/10 | 0/10 | 10/10 | `8x8 B+L+R+T` + 100% multicolor gate usage |

### Key Repetition Findings
1. **Universal Multicolor Gate Overuse in W4–W6 (`30/30` levels):** Every single level from `a31` through `a60` includes a multicolor gate. This matches the Founder's PT-09 feedback that multicolor gates became an overused default rather than a purposeful strategic mechanic.
2. **Four-Sided Gate Homogeneity (`B+L+R+T`):** Nearly all W4–W6 levels place gates on all four sides (`Bottom`, `Left`, `Right`, `Top`), reducing directional routing constraints.
3. **Zero Voids in W1–W3 (`0/30` levels):** Worlds 1–3 remain purely rectangular (`0/30` void levels), while Worlds 4–6 apply voids in `30/30` levels—creating an abrupt binary split rather than a gradual introduction of internal geometry.
