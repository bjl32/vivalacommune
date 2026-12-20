# Open questions

Things `timeline.md` does not pin down, or where the engine cannot express the
timeline directly. Do not invent answers inside script files — add them here and
decide deliberately.

## Open

1. **State granularity.** `timeline.md` talks about Bohemia's ~3 million German
   speakers, Romanian-majority counties in Transylvania, and districts in Styria /
   Carinthia. Vanilla state borders may be too coarse. Options: split states (map
   edit, ruled out by D2), or approximate with `state_modifier` + events.
2. **Can a faction member refuse a call to war?** Faction rules control *who may
   call*, not *whether the called joins*. If the engine always drags members in,
   the timeline's three-way response (join / material aid / stand aside) must go
   through `scripted_diplomatic_actions` + events instead. — **Resolved in Phase 3:**
   `call_to_war_rule_faction_leader_only` only restricts who may call; the three-way
   response is implemented as an SDA (`vlc_call_to_defense`, no acceptance) plus a
   three-option event. Verify in the gate run that the engine does not also force
   members in through the ordinary Call to Arms.
3. **Polish transit rights.** The 1919 settlement bans foreign garrisons and troop
   transit through Poland. HOI4 has no directional transit: "German troops may use
   the Warsaw–Brest line but may not attack through it" has to be faked with
   military access plus flag-gated scripts. — **Partly resolved:** the ban is a flag
   (`vlc_poland_transit_ban`) lifted by the *Open the railways to transit* decision;
   directional transit remains unenforceable (documented in `docs/mechanics.md`).
4. **FI as a trust currency.** Using Faction Initiative / influence as the "standing"
   that decays when a partner stands aside is cheap and native, but players may read
   it as a generic faction score. Needs distinct UI copy. — Panel copy added;
   influence values are first-pass tuning (see `docs/phase3-verification.md`).
5. **`event_target:` in `add_to_war` / `send_equipment`.** — **Resolved:** the vote
   now reads `var:vlc_defence_caller` / `var:vlc_defence_aggressor`, country
   variables stored on the *receiver* when the call is sent. `var:<name>` is
   verified to resolve as a country value in `targeted_alliance` / `enemy` /
   `target` fields (vanilla `BBA_Ethiopia.txt` `target = ETH.ETH_occupier_country`,
   `target = var:MAN_independence_target`), and it persists across save/load, so
   the reload re-prompt works. Global event targets are no longer used for the vote.
6. **MON pact direction.** — **Resolved:** the SDA clause is now
   `AND = { original_tag = SOV  ROOT = { original_tag = MON } }` — an attacked MON
   (sender, holding `vlc_defence_call_pending` via `vlc_is_pact_state`) calls SOV
   (receiver). The earlier clause had the direction reversed (it allowed SOV→MON).
   Confirm in the gate run that an attack on MON produces a SOV vote and that no
   other pact pair is needed.
7. **Inherited GER–SOV non-aggression pact.** The GER history applies an
   unconditional Molotov–Ribbentrop NAP with SOV at start. It does not affect the
   gate, but it blocks a GER–SOV direct war until removed; decide in Phase 4
   (Great Reckoning) whether to drop it.
8. **ENG→BEL guarantee.** Britain guarantees Belgium, which auto-drag-joins ENG into
   a land war on the Low Countries, against "its government makes its own decision
   about war on land". Left in place for Phase 3; the North Sea Fleet Review chain
   (Phase 4) should address it.

## Decided

- **Version**: 1.20.x (local install `1.20.0.0.8873`, checksum `0c4f`).
- **Map**: no `map/provinces.bmp` edits; borders are state ownership + cores.
- **Factions**: native faction templates, not `create_faction`.
- **`on_war_declared`**: does not exist; use `on_declare_war`.
- **Commercial associates get no `guarantee`.** A guarantee is a standing defensive
  commitment — it drags the guarantor into any war touching the guaranteed country —
  which contradicts the timeline's commercial-only status for China, the Ottomans and
  Bulgaria. Their ties are trade + opinion + credit/arms decisions; military
  intervention needs its own decision, matching the "What bloc membership means"
  table in `timeline.md`.
- **The smoke gate classifies log lines instead of matching a marker.** `error.log` has
  no `[ERROR]` prefix (lines look like `[22:29:03][no_game_date]: ...`), so the scripts
  match message text and accept explicit, reasoned waivers from `tools/smoke-ignore.txt`.
- **ROM↔CZE guarantee removed (Phase 3).** The handoff named the ROM history's CZE
  guarantee as a bypass that auto-joins a non-treaty power into the Bohemia war.
  Both directions of the ROM↔CZE link are commented out in the country histories;
  CZE→YUG, ROM→GRE/TUR/YUG and the ENG→BEL guarantee are untouched.
- **Version**: the local install is now `Operation Postern v1.20.2.1.0f3f (cd8b)`
  (rawVersion `1.20.2.1`); `supported_version="1.20.*"` still matches.
