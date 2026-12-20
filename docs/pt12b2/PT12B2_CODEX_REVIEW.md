# PT-12B2 — Independent Codex Review

**Reviewer:** OpenAI Codex (`gpt-5.6-luna`, `codex exec --sandbox read-only`)  
**Session ID:** `01a293f6-9378-7800-9825-81ea5be30d71`  
**Branch Reviewed:** `feat/pt-12b2-levels-a36-a40` (base `a87621a`)

---

## 1. Review Findings

- **Critical:** None found.
- **High:** None found.
- **Medium:** None found.
- **Low:**
  - `docs/pt12b2/PROTECTED_BASE_HASHES.txt:1` — Untracked PT-12B2 documentation artifact outside the level/witness/hint diff; explicitly included and committed as part of PT-12B2 deliverables.

---

## 2. Codex Verified Checks

- Modified tracked files limited to `levels_v2/pt08/a36.json`–`a40.json`, `data/witnesses_pt08.json`, and `data/hints_pt08.json`.
- `a01`–`a35` and `a41`–`a60` unchanged relative to `a87621a`.
- Every witness exit targets a gate accepting that piece's color (`bad_exits=0` for `a36`–`a40`).
- Zero `unlock_when` gates, cycling gates, or multicolor gate acceptance.
- No save-system or economy files modified.
- *(Note: Codex sandbox lacked `godot` CLI, so Godot runtime replay, progression, and economy suites were executed separately in our local Godot 4.7.2 environment.)*
