# PT-12A — Gameplay Integrity Verification

**Audit Scope:** `a01`–`a60` schema, witnesses, hints, progression, and economy  
**Execution Mode:** Read-Only Verification

---

## 1. Level Content & Witness Coverage

All 60 commercial campaign levels (`levels_v2/alpha30/a01`–`a30`, `levels_v2/pt07/a31`–`a33`, `levels_v2/pt08/a34`–`a60`) were inspected by the read-only Python inventory audit (`pt12a_audit.py`):

| Check | Result | Scope |
|---|---|---|
| Missing Level IDs | **0 missing** (`a01`–`a60` contiguous) | 60/60 levels |
| Missing Solution Witnesses | **0 missing** | 60/60 levels |
| Missing Precomputed Hints | **0 missing** | 60/60 levels |

---

## 2. Automated Godot Runtime & Progression Checks

Both progression/economy and campaign integrity test suites were executed in an isolated `$env:APPDATA` environment against the unmodified repository:

| Test Script | Command | Exit Code | Result |
|---|---|---:|---|
| `test/test_pt06b_progression_economy.gd` | `godot --headless --path . --script res://test/test_pt06b_progression_economy.gd` | `0` | **PASS** (`0 failure(s)`) |
| `test/test_pt08_campaign.gd` | `godot --headless --path . --script res://test/test_pt08_campaign.gd` | `0` | **PASS** (`ALL test_pt08_campaign PASSED`) |

### Verified Behaviors
- `LevelValidator.validate_v2()` schema validation across campaign levels.
- Sequential campaign unlock progression (`a01` -> `a60`).
- Anti-duplication coin/star reward protection on level replay.
- Hint coin debiting and save/reload persistence.
- No P0 broken gameplay, missing progression links, or data corruption detected.

---

## 3. Campaign Experience & UX Observations

While core progression and economy logic pass all automated checks, previously documented Galaxy M31 device QA (`PT08-F03`) identified two campaign-navigation UX issues (classified as P2/P3):
1. **World Title Pill Overflow:** Long world titles (e.g., `World 5 — Interdependent Reasoning (41–50)`) overflow the `CampaignMap` title pill width on mobile screens.
2. **CampaignMap World Reset on Exit:** Exiting a level back to `CampaignMap` resets the map scroll/view to World 1 rather than remaining centered on the world just played.

*(Note: No UI files were modified during PT-12A per read-only audit rules.)*
