# Phase 2 verification

## 29 November 2026 observe run

- Build at launch: `0016845` on `phase-2/world`, with local EGA and WSL flag edits.
- HOI4: Operation Postern v1.20.1.0.0fd1, checksum `b6dc`. The log lists only Viva la Commune as active and includes By Blood Alone, No Step Back and No Compromise, No Surrender.
- Campaign started on 1 January 1936 and reached 3 January 1937 at 17:00. The session produced `vivalacommune-test-till37.hoi4`.
- The game log records two local wars declared by Xinjiang on 11 November. They follow the installed Chinese warlord content. No major-power war or bankruptcy appears in the game log.
- The run exposed missing Cambodian, Georgian and Azerbaijani unit files, invalid French carrier aircraft, fascism-only German division naming groups, a stale West Banat controller and insufficient factory slots in Paris and Brandenburg. Commit `4764f61` addresses these findings.

## Gate status

The documented borders, province lists and static starting balance were checked against the installed game data. An isolated launch of `4764f61` confirmed the mod was loaded alone and logged no history errors before the main menu. A fresh observe run on the corrected build, a starting-map screenshot and confirmation of campaign outcomes remain pending. Start a new campaign so the equipment and state-history fixes load.
