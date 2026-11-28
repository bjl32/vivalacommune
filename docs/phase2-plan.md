# Phase 2 — Implementation Plan

Phase 2 turns `timeline.md`'s 1871–1935 boundary conclusions into the 1936
starting world. The engine loads one mod file per path, so "replacing" a
vanilla file means shipping our own `history/states/171-Galicia.txt` in this
mod — the engine merges by path, and the mod's file wins.

## Deliverables (todo.md §105–127)

| # | Deliverable | File(s) |
|---|---|---|
| 1 | State ownership map | `docs/state-map.md` |
| 2 | State overrides | `history/states/*.txt` |
| 3 | Country histories | `history/countries/<TAG> - <Name>.txt` |
| 4 | Initial units | `history/units/<TAG>_1936.txt` |
| 5 | Economy baseline | `docs/economy-baseline.md` |
| 6 | 1-year dry run | `tools/smoke.sh` (observe mode) |

## Step order (one step at a time)

1. `docs/state-map.md` — map every timeline border to a vanilla state id.
   This is the source of truth for step 2; no state file is written before
   the table exists.
2. State overrides — write `owner` / `cores` / `state_category` / `buildings`
   for the states whose ownership changes vs. vanilla 1936.
3. Country histories — shadow the files the tag audit flagged (SOV, CZE, SAX,
   MON, VIN, BUK, KHI, SLV, CRO, UKR, MAN, plus the two new tags EGA/WSL),
   setting ideology, ruler, government, stability, war support, ideas,
   research, economy, conscription, and initial tech per the timeline.
4. Initial units — `history/units/<TAG>_1936.txt` for the four great powers
   and the Red bloc, matching the §1935 relative-strength table.
5. `docs/economy-baseline.md` — factory / resource / manpower baselines for
   FRA, SOV, GER, ENG, USA.
6. Dry run — `tools/smoke.sh -c -l`, then observe 1936-01 → 1937-01, check
   no bankruptcies, no AI war-declaration cascade, no unwaived errors.

## Known landmines (from tag audit)

- `MAN`'s vanilla file is spelled `Manchukou.txt` (sic) — keep the filename.
- `SAX` is a releasable in vanilla — shadow, do not append.
- `SOV` rename is a localisation change; vanilla focus trees / events that
  reference `SOV` will read as "Russia" once our history loads on top.
- `CZE` rename: same caveat.
- `VIN`, `BUK`, `KHI`, `SLV`, `CRO`, `UKR`, `MON` are tied to vanilla focus
  trees — shadow the ones we change, leave the rest to load underneath.
