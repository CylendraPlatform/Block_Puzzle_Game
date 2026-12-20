# PT-12B6 — Regression Report

**Engine:** Godot `v4.7.2.stable.official.ed1daf0bf`  
**Branch:** `feat/pt-12b6-levels-a56-a60` (base `a3c797c`)

---

## 1. Automated Test Results (16/16 Fast Suites Passed, 0 Failures)

| Suite | Exit Code | Status | Notes |
|---|---:|---|---|
| `test/test_pt07_levels.gd` | `0` | **PASS** | `a31`–`a33` preserved |
| `test/test_pt08_campaign.gd` | `0` | **PASS** | All 27 PT-08 levels (`a34`–`a60`), `BoardSkin`, `HintService`, progression, econ |
| `test/test_pt06b_progression_economy.gd` | `0` | **PASS** | Alpha-30 progression & economy |
| `test/test_pt09_lab.gd` | `0` | **PASS** | PT-09 Lab preserved |
| `test/test_pt10_lab.gd` | `0` | **PASS** | PT-10 Lab preserved |
| `test/test_pt11_lab.gd` | `0` | **PASS** | PT-11 Lab preserved |
| `test/test_pt12b1_campaign_map.gd` | `0` | **PASS** | PT-12B1 `CampaignMap` fixes preserved |
| `test/test_campaign_map.gd` | `0` | **PASS** | Commercial map gating, launch, stars, dev-route hiding |
| `test/test_campaign_progression.gd` | `0` | **PASS** | Chapter/mandatory/optional unlock rules |
| `test/test_campaign_store_isolation.gd` | `0` | **PASS** | Save isolation from Classic/dev stores |
| `test/test_hint_system.gd` | `0` | **PASS** | HintService lookup & rules |
| `test/test_v2_session.gd` | `0` | **PASS** | Commercial v2 session lifecycle |
| `test/test_drag.gd` | `0` | **PASS** | Drag & undo rules |
| `test/test_rules.gd` | `0` | **PASS** | Core puzzle rules |
| `test/test_services.gd` | `0` | **PASS** | Service adapters |
| `test/test_pt05db_responsive.gd` | `0` | **PASS** | `320x690`, `360x800`, `393x873`, `412x915` layouts |
| `test/test_classic_equivalence.gd` | — | **PARTIAL (`legacy-1..22` ran, 0 failures; cancelled before ~21m completion)** | Full 100-level suite (`81771` states, `1825` checks, `0` failures) passed at PT-12B1 base `a87621a`; zero `.gd` or Classic files were modified in PT-12B2–PT-12B6 |
