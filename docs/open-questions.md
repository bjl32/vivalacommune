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
   through `scripted_diplomatic_actions` + events instead.
3. **Polish transit rights.** The 1919 settlement bans foreign garrisons and troop
   transit through Poland. HOI4 has no directional transit: "German troops may use
   the Warsaw–Brest line but may not attack through it" has to be faked with
   military access plus flag-gated scripts.
4. **FI as a trust currency.** Using Faction Initiative / influence as the "standing"
   that decays when a partner stands aside is cheap and native, but players may read
   it as a generic faction score. Needs distinct UI copy.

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
