# Phase 2 verification

## 29 November 2026 observe run

- Build at launch: `0016845` on `phase-2/world`, with local EGA and WSL flag edits.
- HOI4: Operation Postern v1.20.1.0.0fd1, checksum `b6dc`. The log lists only Viva la Commune as active and includes By Blood Alone, No Step Back and No Compromise, No Surrender.
- Campaign started on 1 January 1936 and reached 3 January 1937 at 17:00. The session produced `vivalacommune-test-till37.hoi4`.
- The game log records two local wars declared by Xinjiang on 11 November. They follow the installed Chinese warlord content. No major-power war or bankruptcy appears in the game log.
- The run exposed missing Cambodian, Georgian and Azerbaijani unit files, invalid French carrier aircraft, fascism-only German division naming groups, a stale West Banat controller and insufficient factory slots in Paris and Brandenburg. Commit `4764f61` addresses these findings.

## 29 November 2026 follow-up run

- Build at launch: `d9828bf` with the local EGA and WSL flag edits. HOI4 v1.20.1.0.0fd1, checksum `70d8`, with only Viva la Commune active.
- The fresh observer campaign started on 1 January 1936 and saved on 2 January 1937 at 07:00 as `vvlcm-test2-t37.hoi4`. The campaign and AI logs contain no reported declarations of war, capitulations, annexations or bankruptcies.
- The raw error log no longer reports the aircraft, missing OOB, division naming, controller or factory slot defects from the first run. The debug counter includes many Swiss neighbor-initialization messages. The log also contains inactive workshop descriptor warnings, asset diagnostics, and AI command warnings. Two exact scope diagnostics from the installed Kemalist officer update are listed in the smoke waivers.
- Starting-map screenshots: [Europe](screenshots/1936-europe.png), [Eurasia](screenshots/1936-eurasia.png), [Africa and Asia](screenshots/1936-africa-and-asia.png), and [Americas](screenshots/1936-americas.png).

## Gate status

The one-year runtime check passed on the tested build. The map review found a Russian enclave at Poltava. The ownership correction in `c28ac19` was checked against the vanilla state geometry and starting unit positions. The archived map and tested save predate this correction. The balance table reflects the corrected map and uses static starting deployments and state totals.
