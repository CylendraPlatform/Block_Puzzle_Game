# PT-08 Difficulty Progression Report (Levels 34–60)

All metrics below are measured directly from `data/pt08_factory_provenance.json` and `data/witnesses_pt08.json`. Witness lengths are bounded A* witnesses (`BOUNDED_WITNESS_OPTIMALITY_UNKNOWN`), not proven global optima.

## 1. Per-Level Metrics (`a34`–`a60`)
| ID | Silhouette | Playable | Occ | Free | Steps | Non-Exit | Multi-Move | Avg Branch | Decision Pts | Dead-End Sample | Explored | Seed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a34 | Twin Bays | 51 | 0.549 | 23 | 36 | 23 | 9 | 20.5 | 33 | 1.00 | 1600 | 11427 |
| a35 | Stepped Funnel | 40 | 0.650 | 14 | 30 | 20 | 6 | 15.9 | 26 | 1.00 | 2035 | 11539 |
| a36 | U-Channel | 39 | 0.641 | 14 | 24 | 14 | 3 | 15.0 | 21 | 1.00 | 857 | 11642 |
| a37 | Zigzag Hall | 43 | 0.628 | 16 | 36 | 24 | 6 | 17.0 | 33 | 1.00 | 9659 | 11732 |
| a38 | U-Channel | 39 | 0.615 | 15 | 29 | 20 | 6 | 17.2 | 27 | 1.00 | 2373 | 11830 |
| a39 | Stepped Funnel | 40 | 0.625 | 15 | 31 | 21 | 6 | 17.3 | 29 | 1.00 | 2360 | 11925 |
| a40 | T-Junction | 36 | 0.611 | 14 | 21 | 13 | 4 | 12.7 | 19 | 1.00 | 1897 | 12025 |
| a41 | Zigzag Hall | 43 | 0.628 | 16 | 35 | 23 | 5 | 18.2 | 31 | 1.00 | 2870 | 12128 |
| a42 | T-Junction | 36 | 0.694 | 11 | 47 | 37 | 7 | 9.6 | 43 | 1.00 | 8111 | 12213 |
| a43 | Stepped Funnel | 40 | 0.675 | 13 | 37 | 25 | 7 | 17.1 | 35 | 1.00 | 5564 | 12301 |
| a44 | Stepped Funnel | 40 | 0.625 | 15 | 35 | 25 | 6 | 13.8 | 30 | 1.00 | 2030 | 12550 |
| a45 | U-Channel | 39 | 0.667 | 13 | 31 | 20 | 7 | 13.4 | 26 | 1.00 | 473 | 12533 |
| a46 | Asymmetric Cross | 46 | 0.587 | 19 | 35 | 23 | 6 | 14.9 | 33 | 1.00 | 1965 | 12604 |
| a47 | U-Channel | 39 | 0.641 | 14 | 30 | 20 | 6 | 14.6 | 26 | 1.00 | 911 | 12781 |
| a48 | Zigzag Hall | 43 | 0.628 | 16 | 37 | 25 | 9 | 16.5 | 34 | 1.00 | 3758 | 12861 |
| a49 | U-Channel | 39 | 0.667 | 13 | 39 | 28 | 8 | 14.2 | 37 | 1.00 | 6757 | 12939 |
| a50 | Asymmetric Cross | 46 | 0.587 | 19 | 35 | 23 | 8 | 17.5 | 33 | 1.00 | 9180 | 13060 |
| a51 | U-Channel | 39 | 0.692 | 12 | 36 | 25 | 7 | 16.9 | 33 | 1.00 | 2234 | 13107 |
| a52 | Asymmetric Cross | 46 | 0.696 | 14 | 35 | 20 | 6 | 15.7 | 33 | 1.00 | 724 | 13228 |
| a53 | Stepped Funnel | 40 | 0.675 | 13 | 32 | 21 | 8 | 15.2 | 30 | 1.00 | 2882 | 13311 |
| a54 | Zigzag Hall | 43 | 0.674 | 14 | 36 | 24 | 7 | 15.7 | 33 | 1.00 | 1761 | 13405 |
| a55 | Asymmetric Cross | 47 | 0.681 | 15 | 34 | 19 | 4 | 24.5 | 32 | 1.00 | 4103 | 13535 |
| a56 | Twin Bays | 51 | 0.647 | 18 | 45 | 29 | 10 | 19.2 | 39 | 1.00 | 10662 | 13635 |
| a57 | Twin Bays | 50 | 0.660 | 17 | 47 | 31 | 9 | 20.8 | 44 | 1.00 | 4359 | 13744 |
| a58 | Zigzag Hall | 43 | 0.674 | 14 | 31 | 19 | 6 | 15.1 | 29 | 1.00 | 4477 | 13801 |
| a59 | Asymmetric Cross | 47 | 0.681 | 15 | 39 | 24 | 9 | 19.1 | 36 | 1.00 | 2840 | 13921 |
| a60 | Citadel Vault | 53 | 0.623 | 20 | 49 | 33 | 8 | 19.2 | 44 | 1.00 | 6922 | 14065 |

## 2. Batch Comparison vs. PT-07B (`a31`–`a33`)
- **Batch A (`a34`–`a40`):** Mean occupancy `0.617`, mean witness steps `29.6`, mean non-exit moves `19.3`, mean displaced pieces `5.7`.
- **Batch B (`a41`–`a50`):** Mean occupancy `0.639`, mean witness steps `35.1`, mean non-exit moves `24.6`, mean displaced pieces `6.9`.
- **Batch C (`a51`–`a60`):** Mean occupancy `0.670`, mean witness steps `37.4`, mean non-exit moves `24.5`, mean displaced pieces `7.4`.
- **Milestone `a60`:** `49` steps (`33` non-exit), `8` multi-move pieces, `44` decision points, `6922` states explored.

*Note: Automated metrics measure structural search depth and displacement; actual human perceived difficulty remains PENDING Founder playtesting.*
