# PT-10 Independent Codex Review

**Reviewer:** OpenAI Codex CLI (`codex exec --sandbox read-only`)  
**Log:** `build/logs/pt10_codex_review.txt`  
**Note:** Captured separately from implementation team self-checks.

---

## Verdict: CONDITIONAL PASS

### Verified by Codex
- PT-10 is isolated behind `gameplay/pt10_lab_enabled` / `pt10_lab`; commercial routing and `PT09Lab` paths remain intact.
- `GameScreen` treats PT-10 levels as custom levels: no campaign progress persistence, no commercial coin rewards, no commercial hint charges, and return routing correctly targets `PT10Lab`.
- `test/test_pt10_lab.gd` passed (`exit 0`), verifying `P10-A`–`P10-D` schema validation, zero immediate exits, witness replay, hints and themes, `PT09Lab` preservation, and Alpha-30 catalog preservation.
- `P10-A`–`P10-D` use schema v2 and valid `PuzzleEngine` gate/blocker/trigger structures.
- Dependency claims are appropriately bounded by the `60k`-state search caveat; gate-lock invariants support the stated ordering constraints.
- Difficulty comparison labels witness optimality as unknown and keeps human difficulty/enjoyment pending.

### Conditions / Gaps Noted by Codex & Dispositions
1. **`verify_pt10_lab.gd` `FileAccess` write & `user://logs` inside Codex's `--sandbox read-only`:** Because Codex executed inside a read-only filesystem sandbox without isolated `APPDATA`, writes to `res://data/hints_pt10.json` and `user://logs/` were blocked by the sandbox. Outside the read-only sandbox with isolated `$env:APPDATA`, `verify_pt10_lab.gd` completed with `exit 0` and generated `data/hints_pt10.json`.
2. **Baseline `ObjectDB` exit leak:** Pre-existing `2 ObjectDB instances leaked` / `1 resources still in use` (`Audio` autoload `music_loop.wav`) across all headless runs.
3. **Full `a01`–`a60` + save/economy isolation:** Verified via `test/test_pt08_campaign.gd` (`EXIT_CODE=0` in `build/logs/pt10_regression.log`) alongside `test/test_pt10_lab.gd`.
4. **Console UTF-8 display (`—` / `•`):** `scripts/ui/pt10_lab.gd` is UTF-8 and renders `—` and `•` cleanly on Galaxy M31 (`build/qa/pt10_device/m31_pt10_lab.png`); Windows PowerShell 5.1 stdout displayed UTF-8 punctuation as mojibake.
5. **Founder Gate 17:** Human playtesting of `P10-A`–`P10-D` on `Blockscapes-PT10-Lab.apk` remains pending.
