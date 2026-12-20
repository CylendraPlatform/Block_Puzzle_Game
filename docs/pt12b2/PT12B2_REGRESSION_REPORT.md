# PT-12B2 — Regression Report

**Engine:** Godot `v4.7.2.stable.official.ed1daf0bf`  
**Branch:** `feat/pt-12b2-levels-a36-a40` (base `a87621a`)

---

## 1. Automated Test Results (16/16 Executed Suites Passed, 0 Failures)

All suites ran in an isolated `$env:APPDATA` directory after the final edits to `a36`–`a40`:

| Suite | Exit Code | Status | Notes |
|---|---:|---|---|
| `test/test_pt07_levels.gd` | `0` | **PASS** | `a31`–`a33` preserved |
| `test/test_pt08_campaign.gd` | `0` | **PASS** | `a34`–`a60` schema, `BoardSkin`, `HintService`, replay, progression, econ |
| `test/test_pt06b_progression_economy.gd` | `0` | **PASS** | Alpha-30 progression & economy |
| `test/test_pt09_lab.gd` | `0` | **PASS** | PT-09 Lab preserved |
| `test/test_pt10_lab.gd` | `0` | **PASS** | PT-10 Lab preserved |
| `test/test_pt11_lab.gd` | `0` | **PASS** | PT-11 Lab preserved |
| `test/test_pt12b1_campaign_map.gd` | `0` | **PASS** | PT-12B1 `CampaignMap` fixes preserved |
| `test/test_campaign_map.gd` | `0` | **PASS** | Re-run cleanly after `project.godot` restoration |
| `test/test_campaign_progression.gd` | `0` | **PASS** | Chapter/mandatory/optional unlock rules |
| `test/test_campaign_store_isolation.gd` | `0` | **PASS** | Re-run cleanly after `project.godot` restoration |
| `test/test_hint_system.gd` | `0` | **PASS** | HintService lookup & rules |
| `test/test_v2_session.gd` | `0` | **PASS** | Commercial v2 session lifecycle |
| `test/test_drag.gd` | `0` | **PASS** | Drag & undo rules |
| `test/test_rules.gd` | `0` | **PASS** | Core puzzle rules |
| `test/test_services.gd` | `0` | **PASS** | Service adapters |
| `test/test_pt05db_responsive.gd` | `0` | **PASS** | `320x690`, `360x800`, `393x873`, `412x915` layouts |
| `test/test_classic_equivalence.gd` | — | **NOT RUN** | Last passed at PT-12B1 base `a87621a` (`0` failures across 100 levels); zero `.gd` or Classic files modified in PT-12B2 |
