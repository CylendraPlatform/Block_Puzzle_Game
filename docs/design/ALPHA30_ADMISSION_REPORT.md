# Alpha 30-Level Content Admission Report (PT-05A)

- **Levels evaluated:** 30
- **Solved:** 30/30
- **Max structural Jaccard similarity:** 0.94 (flagged >=0.90 pairs: [('a05', 'a06', 0.92), ('a07', 'a11', 0.92), ('a09', 'a13', 0.93), ('a11', 'a19', 0.92), ('a20', 'a22', 0.94)])

| ID | Name | Board | Pieces (Shapes) | Occ | Init Exits | Mechanics | Steps (Non-Exit) | Optimality |
|---|---|---|---|---:|---:|---|---|---|
| `a01` | First Slide | 5x5 (w=0) | 2 (2) | 0.16 | 0 | base | 4 (2) | PROVEN_OPTIMAL |
| `a02` | Two-Way Lane | 5x5 (w=0) | 3 (3) | 0.24 | 1 | base | 5 (2) | PROVEN_OPTIMAL |
| `a03` | Pillar Bend | 5x5 (w=1) | 4 (4) | 0.33 | 0 | base | 10 (6) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a04` | Corner Swap | 5x5 (w=2) | 4 (3) | 0.30 | 0 | base | 12 (8) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a05` | Boxed In | 6x6 (w=1) | 5 (5) | 0.34 | 0 | base | 11 (6) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a06` | Twin Doors | 6x6 (w=2) | 5 (4) | 0.38 | 0 | base | 13 (8) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a07` | Zigzag Bench | 6x6 (w=2) | 6 (4) | 0.32 | 0 | base | 14 (8) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a08` | Cross-Traffic | 6x6 (w=1) | 6 (5) | 0.37 | 0 | base | 15 (9) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a09` | Tight Corner | 6x6 (w=2) | 7 (5) | 0.44 | 1 | base | 17 (10) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a10` | Workshop Master | 6x6 (w=2) | 7 (6) | 0.50 | 0 | base | 16 (9) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a11` | Harbor Latch | 6x6 (w=1) | 6 (4) | 0.31 | 0 | unlock_when | 16 (10) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a12` | Double Latch | 6x6 (w=2) | 7 (4) | 0.35 | 0 | unlock_when | 17 (10) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a13` | Tide Counter | 6x6 (w=2) | 7 (5) | 0.44 | 0 | counter | 17 (10) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a14` | Breakwater | 7x7 (w=2) | 8 (5) | 0.34 | 1 | counter, unlock_when | 16 (8) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a15` | Driftwood Pier | 6x6 (w=1) | 7 (4) | 0.34 | 3 | blocker | 10 (3) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a16` | Twin Reefs | 7x7 (w=2) | 9 (4) | 0.34 | 3 | blocker | 19 (10) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a17` | Foggy Hold | 6x6 (w=1) | 7 (3) | 0.29 | 2 | blocker, hidden | 11 (4) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a18` | Cargo Vault | 7x7 (w=2) | 9 (4) | 0.30 | 3 | counter, hidden, unlock_when | 12 (3) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a19` | Calm Mooring | 6x6 (w=2) | 6 (3) | 0.26 | 0 | unlock_when | 14 (8) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a20` | Lockkeeper Pier | 7x7 (w=2) | 10 (5) | 0.43 | 0 | blocker, counter, hidden, unlock_when | 26 (16) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a21` | Meridian Gate | 7x7 (w=3) | 10 (4) | 0.37 | 0 | blocker, counter | 22 (12) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a22` | Starlight Vault | 7x7 (w=2) | 10 (5) | 0.40 | 2 | blocker, hidden, unlock_when | 20 (10) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a23` | Relay Tower | 7x7 (w=3) | 11 (3) | 0.39 | 0 | counter, unlock_when | 31 (20) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a24` | Eclipse Corridor | 7x7 (w=4) | 11 (3) | 0.40 | 0 | blocker, counter | 27 (16) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a25` | Zenith Terrace | 7x7 (w=2) | 8 (5) | 0.34 | 0 | color_schedule, hidden, unlock_when | 16 (8) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a26` | Astrolabe Ring | 7x7 (w=4) | 11 (4) | 0.42 | 3 | blocker, counter, hidden | 27 (16) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a27` | Nebula Lock | 7x7 (w=5) | 12 (4) | 0.45 | 0 | blocker, counter, unlock_when | 34 (22) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a28` | Quiet Dome | 7x7 (w=3) | 10 (5) | 0.41 | 0 | blocker, color_schedule, hidden, unlock_when | 24 (14) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a29` | Grand Bastion | 7x7 (w=5) | 12 (3) | 0.43 | 0 | blocker, counter, hidden, unlock_when | 31 (19) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
| `a30` | Observatory Zenith | 7x7 (w=5) | 13 (3) | 0.45 | 0 | blocker, counter, hidden, unlock_when | 33 (20) | BOUNDED_WITNESS_OPTIMALITY_UNKNOWN |
