# Blockscapes — GitHub Backup Verification

**Date:** 2026-12-18  
**Repository URL:** `https://github.com/CylendraPlatform/Block_Puzzle_Game.git`  
**Push Method:** Normal non-force `git push -u origin ...` (`main` untouched at `2ab25abbee4d26291bffcc127788175074be987c`)

## 1. Verified Backup & Feature Branches on GitHub

| Branch | Local SHA | Confirmed Remote SHA (`git ls-remote origin`) |
|---|---|---|
| `backup/pt-06b-latest-verified` | `880d019389ee4f44b27bc47bd8ce28017b9e87ac` | `880d019389ee4f44b27bc47bd8ce28017b9e87ac` |
| `feat/pt-06b-gameplay-acceptance` | `f5132da4ba7798cdab02215146154c4e76d1e4b5` | `f5132da4ba7798cdab02215146154c4e76d1e4b5` |
| `feat/pt-06a-alpha30-quality-gate` | `8713e6b9e267d46b5937e00d7e15e470116cd818` | `8713e6b9e267d46b5937e00d7e15e470116cd818` |
| `feat/pt-05d-b-production-visual` | `885e60333077cf150d408f4cc0e44fa92e7b6214` | `885e60333077cf150d408f4cc0e44fa92e7b6214` |
| `feat/pt-05c-unified-product` | `7edcee4bd6747046dc0f644ce61cf36e4a5ac8ca` | `7edcee4bd6747046dc0f644ce61cf36e4a5ac8ca` |
| `feat/pt-05b-art08-visual-transformation` | `0e50ec9ff3e8500d1eb2b7d60cdcd58a534f15c7` | `0e50ec9ff3e8500d1eb2b7d60cdcd58a534f15c7` |
| `feat/pt-05a-level-factory` | `401f4c55e950248c6fecc002d692898dddd79f63` | `401f4c55e950248c6fecc002d692898dddd79f63` |
| `feat/pt-04d-puzzle-depth` | `45e4f2ecf51f233efc1bf984b66b805784557cf5` | `45e4f2ecf51f233efc1bf984b66b805784557cf5` |
| `feat/pt-04-vertical-slice` | `486a68ea45b3b26dea1b4e2ccd0a8c9d606dbf50` | `486a68ea45b3b26dea1b4e2ccd0a8c9d606dbf50` |
| `feat/pt-03-economy-assistance` | `157562e8322586ddcddc2698bc870ef8dd870229` | `157562e8322586ddcddc2698bc870ef8dd870229` |
| `feat/pt-02-visual-gameplay` | `1c1f6741bb3c1834a6f898e6c5363b11f8178588` | `1c1f6741bb3c1834a6f898e6c5363b11f8178588` |
| `feat/r3-04-android-acceptance` | `39f0f1ccda3f649f81bdd1a1841baeab56198301` | `39f0f1ccda3f649f81bdd1a1841baeab56198301` |
| `feat/r3-03-campaign-map` | `70ee4388a18359e7e92fcd94ed724e50e9c8e8e7` | `70ee4388a18359e7e92fcd94ed724e50e9c8e8e7` |
| `feat/r3-02-commercial-gameplay` | `3f25f5fc9f89afaa162c0094a0eba63426f07d46` | `3f25f5fc9f89afaa162c0094a0eba63426f07d46` |
| `feat/r3-01-campaign-foundation` | `d21587fa63b7971d3f2acff80440498767969980` | `d21587fa63b7971d3f2acff80440498767969980` |
| `chore/r0-d-governance-housekeeping` | `bc553b3d6044010d7a8f9e70fa875755321fccff` | `bc553b3d6044010d7a8f9e70fa875755321fccff` |

## 2. Intentionally Excluded Files & Remaining Uncommitted Work

- **Intentionally excluded (`.gitignore`):** `build/`, `*.apk`, `.godot/`, `*.import`, keystores/secrets.
- **Remaining uncommitted changes in `D:\Block_Puzzle_Game_AG`:** None (after committing `design_handoff/PT05DA_HANDOFF/` on `backup/pt-06b-latest-verified`).
- **Remaining untracked files in other worktrees:** Only generated Godot `.uid` sidecar files in `D:\Block_Puzzle_Game` and `wt_r1`/`wt_r2`/`wt_sec_iap` (no source code or assets).

## 3. Recovery Commands

```powershell
git clone https://github.com/CylendraPlatform/Block_Puzzle_Game.git Blockscapes_Restored
cd Blockscapes_Restored
git checkout backup/pt-06b-latest-verified
```
