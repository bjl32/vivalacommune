# Phase 3 verification

Status: **implementation complete, static checks complete, runtime checks pending.**
The maintainer will run the game; the exact runtime results below are to be filled
in from that session.

## Build under test

- HOI4: **Operation Postern v1.20.2.1.0f3f (cd8b)**, rawVersion `1.20.2.1`,
  branch `1.20.2.1/develop` (from the install's `launcher-settings.json` and
  `clausewitz_branch.txt`).
- `descriptor.mod` targets `supported_version="1.20.*"`.
- Mod registration: `~/.local/share/Paradox Interactive/Hearts of Iron IV/mod/vivalacommune.mod`
  points at the repository; `dlc_load.json` was set to `enabled_mods =
  ["mod/vivalacommune.mod"]` so a fresh session loads only Viva la Commune.
- `tools/_lib.sh` `pdx_find_game` was extended with
  `$HOME/Games/steam/steamapps/common/Hearts of Iron IV` (the local install path).

## Static verification performed

Every script decision was checked against the installed game's
`documentation/*.md` and shipped scripts, not the wiki:

- **Rule schema** (`common/factions/_documentation.md` + `common/factions/rules/*.txt`):
  rule `type` tokens use the shipped plural spellings (`joining_rules`,
  `call_to_war_rules`, …); the singular forms in `_documentation.md` appear in no
  shipped rule file. `call_to_war_rule_faction_leader_only` has
  `trigger = { is_faction_leader = yes }` — it restricts who may call, confirming
  that whether a called member joins must be scripted (open question 2).
- **Template schema**: `goals` is a flat list of goal DB references (categories
  come from the goal definitions); `visible = { always = no }` is valid and makes
  a template script-only. Goal categories confirmed: `faction_goal_military_infrastructure`
  = short_term, `faction_goal_industrial_expansion` / `faction_goal_secure_european_continent`
  = medium_term, `faction_goal_rule_the_waves` / `faction_goal_the_red_tide` = long_term.
  Manifests `faction_manifest_spread_of_communism` / `faction_manifest_european_dominance` exist.
- **SDA scopes** (`common/scripted_diplomatic_actions/scripted_diplomatic_actions.txt`
  template): "root is the initiator of action and this is the target country";
  for effects/triggers "root is the sender and this is receiver". All VLC SDAs
  were rewritten to this scoping. `requires_acceptance = no` completes on send
  (used for the defence vote, whose three choices come from event options);
  `requires_acceptance = yes` is used for transit/freight/join requests.
- **`add_to_war`** (effects_documentation.md:2360): `{ targeted_alliance enemy
  hostility_reason single_target_only }`, COUNTRY scope, no targets. The vote
  event uses `targeted_alliance = event_target:vlc_defence_caller` and
  `enemy = event_target:vlc_defence_aggressor`, saved as global event targets in
  the SDA `on_sent_effect`.
- **`give_military_access`** direction: `A = { give_military_access = B }` makes B
  able to move through A (verified against `history/countries/GER - Germany.txt:487`
  and `ENG - Britain.txt:622`, and `has_military_access_to` usage in
  `AAT_Finland.txt`). Transit grants are written host-gives-traveler.
- **`on_action` hooks**: `on_declare_war` (ROOT = declarer, FROM = target),
  `on_war_relation_added` (ROOT = attacking side, FROM = defending side),
  `on_peaceconference_ended` (ROOT = country that just went to peace). There is
  **no `on_peace`** hook; the draft's `on_peace = { … }` was removed and its
  flag-clearing merged into `on_peaceconference_ended`.
- **`on_startup`** runs inside an `effect = { … }` wrapper and can scope to
  countries directly (vanilla `00_on_actions.txt` does `GER = { … }`). Setup is
  guarded by `NOT = { is_in_faction = yes }` so a loaded save is untouched.
- **Global arrays** (MTG pattern): `clear_array = global.X`,
  `add_to_array = { global.X = TAG }`, `is_in_array`, and a `dirty = global.<counter>`
  refreshed with `add_to_variable`. The IR panel uses `global.vlc_ir_panel_members`
  + `global.vlc_ir_panel_version`. There is no `global = { … }` block in vanilla;
  the draft's `global = { … }` wrapper was removed.
- **Scripted GUI** (`common/scripted_guis/_documentation.md`, MTG + ROM examples):
  `context_type = decision_category` (scope = player), `dynamic_lists` with
  `array` + `entry_container` + `change_scope = yes`, `properties` with
  `[THIS.GetFlag]` / `[THIS.GetName]`, and `<element>_visible` /
  `<element>_click_enabled` triggers. The draft's invalid `has_faction`,
  `has_military_access_with` and `is_in_peace` triggers were replaced with
  `is_in_faction`, `has_military_access_to` and `NOT = { has_war = yes }`.
- **Ideas**: national spirits live under `ideas = { country = { … } }`; the
  `picture` field takes a sprite key (`GFX_idea_generic_supply_depot` exists in
  `interface/ideas.gfx`); vanilla uses both prefixed and unprefixed picture keys.
  Unverified `duration` / `remove_on_country_load` fields were dropped.
- **Opinion modifiers** (`common/opinion_modifiers/00_opinion_modifiers.txt`):
  keys `value`, `min_trust`, `max_trust`, `decay`, timers. Five VLC modifiers added.
- **Events**: vanilla event files declare `add_namespace = <ns>` then `<ns>.<id>`;
  the VLC event file was switched to that form.
- **Inherited-history bypasses**: the ROM history grants CZE a guarantee under
  some DLC configurations (`give_guarantee`), which would auto-drag a non-treaty
  power into the Bohemia war. See the targeted fix note below. The GER history's
  unconditional Molotov–Ribbentrop non-aggression pact with SOV and the
  ENG→BEL guarantee were reviewed and left in place (they do not affect the gate;
  recorded as Phase 4 watch items).

## Targeted history fix

`history/countries/ROM - Romania.txt` can grant CZE a guarantee (DLC-gated). A
guarantee is a standing defensive commitment that auto-joins the guarantor, which
bypasses the treaty vote. The fix removes the ROM↔CZE guarantee link only (the
handoff named this relation); CZE→YUG and the ENG→BEL guarantee were left
untouched as out of scope. **Verify in the run:** when GER attacks CZE, Romania
should not auto-join.

## Gate 3 scenario (runtime — to be filled in by the maintainer's run)

Reproduction steps:

1. Fresh campaign, 1 January 1936, only Viva la Commune enabled.
2. Confirm the starting alignment list: Red = FRA/SOV/CZE/SAX/UKR; Crown =
   GER/AUS/HUN; MON, ENG, USA, ITA, JAP, CHI, TUR, BUL outside the factions;
   POL transit ban active; all at peace; IR panel text renders.
3. Debug-declare GER → CZE. From Prague's diplomacy UI send *Request a defence
   vote* to FRA, SOV, SAX and UKR.
4. From a save made while votes are pending, reload and confirm the vote is
   re-offered. Exercise all three responses (enter war / material aid / stand
   aside) for each of FRA, SOV, SAX and UKR; check war participation, the 200
   equipment delivery, influence changes, and procurement exclusion after standing
   aside. Confirm the war stays local when Paris and Moscow both stand aside.
5. Confirm an offensive war, an uncovered regional conflict, and a war involving a
   commercial associate produce no treaty call; confirm an attack on MON produces a
   SOV vote.
6. Confirm blocked Polish transit while banned, and authorized transit after the
   *Open the railways to transit* decision. Confirm freight acceptance and rejection.

Observed results: _pending_

## Smoke gate

- `bash tools/smoke.sh -c -l` then `bash tools/smoke.sh` — **pending** (the
  maintainer runs the game). Exit code 2 means unverified; record the verdict and
  any unwaived error lines here.

## Engine limitations and design choices for review

- Regional partners and the MON pact live outside the native faction (membership
  is all-or-nothing); they are flag-based and shown in the panel.
- The MON pact is directional in the SDA (only an attack on MON calls Moscow),
  implemented with a tag pair; symmetric pact flags would over-call.
- The defence vote uses `requires_acceptance = no` + event options because the
  three-way choice cannot be expressed by the binary accept/reject flow; the
  pending-vote reload path re-fires the event from `on_startup`.
- `add_to_war` / `send_equipment` target `event_target:` global event targets; if
  the engine does not resolve them in those effect fields, the join/aid options
  need a country-variable fallback (recorded in open questions).
- Influence values (leader +250 at start, −10 per aid/stand-aside vote, −100 for
  a join request) and PP costs (50 vote, 25 transit/freight, 250 join) are
  first-pass tuning, not timeline-pinned.