# PT-12B1 — Findings Register

| ID | Severity | Component / Scope | Description | Disposition |
|---|---|---|---|---|
| **PT12B1-F01** | **Resolved** | `a35` (`BoardSkin`) | Initial `a35` prototype had overlapping right gates (`lo:1..3` & `lo:3..5`), triggering `BoardSkin` polygon clipping fallback. | **Fixed** before final build using non-overlapping right gates (`0..2` & `4..6`); `BoardSkin` `bad=0, fallback=0`. |
| **PT12B1-F02** | **Resolved** | `CampaignMap` | Exiting a level reset `CampaignMap` to World 1, and World 4–6 titles overflowed the pill. | **Fixed** in `scripts/ui/campaign_map.gd`; verified by `test_pt12b1_campaign_map.gd` and Galaxy M31 screenshots. |
| **PT12B1-F03** | **Low (Open)** | Edited JSON files | CRLF -> LF line-ending normalization in `a31`–`a35` and witness/hint JSONs increases diff size. | Accepted; `git diff --check` clean and JSON valid. |
| **PT12B1-F04** | **Pending Gate** | `a31`–`a35` Gameplay | Human difficulty, fairness, and enjoyment of `a31`–`a35` are provisional until Founder playtest. | **Pending Founder playtesting** on `Blockscapes-PT12B1.apk`. |
