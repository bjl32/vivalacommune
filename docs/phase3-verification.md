# Phase 3 verification

Status: **Phase 3 implementation complete, static checks complete, fresh 1936
load verified.** The full Gate 3 response matrix remains a manual gameplay
check because it requires several different player responses.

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
  event uses `targeted_alliance = var:vlc_defence_caller` and
  `enemy = var:vlc_defence_aggressor` — country variables stored on the *receiver*
  in the SDA `on_sent_effect` (the caller is `ROOT`; the aggressor is copied from
  the caller's `vlc_defence_aggressor` variable, which `on_declare_war` sets at
  declaration). `var:<name>` is verified to resolve as a country value in
  `targeted_alliance` / `enemy` / `target` fields (vanilla
  `BBA_Ethiopia.txt` `target = ETH.ETH_occupier_country`,
  `target = var:MAN_independence_target`).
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
  `array` + `entry_container` + `change_scope = yes`, and `<element>_visible` /
  `<element>_click_enabled` triggers. `properties` supports `image` (and
  `frame`/`x`/`y`) only — no vanilla scripted_gui uses `text` there — so the
  dynamic member name / ideology text lives in the `.gui` file
  (`text = "[THIS.GetName]"`, `text = "[VLC_IR_MEMBER_IDEOLOGY]"`); the redundant
  `text` properties were removed from the scripted GUI. The draft's invalid
  `has_faction`, `has_military_access_with` and `is_in_peace` triggers were
  replaced with `is_in_faction`, `has_military_access_to` and
  `NOT = { has_war = yes }`.
- **Ideas**: national spirits live under `ideas = { country = { … } }`; the
  `picture` field takes a sprite key (`GFX_idea_generic_supply_depot` exists in
  `interface/ideas.gfx`); vanilla uses both prefixed and unprefixed picture keys.
  Unverified `duration` / `remove_on_country_load` fields were dropped.
- **Opinion modifiers** (`common/opinion_modifiers/00_opinion_modifiers.txt`):
  keys `value`, `min_trust`, `max_trust`, `decay`, timers. Five VLC modifiers added.
- **Events**: vanilla event files (115/115) define events as
  `country_event = { id = <ns>.<id> … }` under an `add_namespace = <ns>` header —
  none use a bare `<ns>.<id> = { … }` form. The VLC events were converted to the
  `country_event = { id = vlc.N }` form.
- **Inherited-history bypasses**: the ROM history grants CZE a guarantee under
  some DLC configurations (`give_guarantee`), which would auto-drag a non-treaty
  power into the Bohemia war. See the targeted fix note below. The GER history's
  unconditional Molotov–Ribbentrop non-aggression pact with SOV and the
  ENG→BEL guarantee were reviewed and left in place (they do not affect the gate;
  recorded as Phase 4 watch items).

## Static-analysis defect fixes

The following defects were found by static analysis against the installed game and
fixed in this pass. Each syntax fix was verified against the shipped docs/scripts.

**Syntax / parsing**

1. `common/scripted_triggers/vlc_triggers.txt` — triggers were wrapped in
   `scripted_trigger = { … }`; vanilla defines them at top level. Wrapper removed.
2. `common/on_actions/vlc_on_actions.txt` — missing the required `on_actions = { … }`
   wrapper. Added.
3. `events/vlc_events.txt` — events were defined as bare `vlc.N = { … }`; vanilla
   (115/115 files) uses `country_event = { id = vlc.N … }`. All five converted.
4. `vlc_joining_rule_red` / `vlc_joining_rule_crown` were not registered in any
   faction rule group ("default rule did not match any rule groups"). Added
   `common/factions/rules/groups/rule_groups.txt` (vanilla copy plus
   `rule_group_vlc_joining`) so the templates can default to them.
5. `common/scripted_effects/vlc_factions.txt` — invalid `exists = FROM = yes`;
   corrected to `exists = FROM` (the vanilla form).
6. `common/scripted_diplomatic_actions/vlc_diplomatic_actions.txt` —
   `any_enemy_country` was used as an effect though it is a trigger scope. The
   aggressor capture was replaced with a country-variable copy (see behaviour 11).
7. `common/decisions/vlc.txt` — `stability_factor` is a modifier, not an effect;
   replaced with `add_stability = 0.01` in `remove_effect`.
8. `common/scripted_localisation/vlc_scripted_localisation.txt` — invalid government
   value `non_aligned`; the four governments are democratic / fascism / communism /
   neutrality. Mapped `democratic` to a new `VLC_ir_democratic` key (en + zh).
9. `common/scripted_guis/vlc_international_relations.txt` — `text` is not a
   supported `properties` key (vanilla uses only `image`/`frame`/`x`/`y` there).
   The `text` properties were removed; the name/ideology text stays in the `.gui`.

**Behaviour**

10. The panel's *propose military pact* granted mutual access directly, bypassing
    cost and gating. It now costs 25 PP and the button is gated on the target's
    Polish transit ban and commercial-associate status. True accept/reject stays on
    the transit/freight SDA path — a scripted-GUI effect cannot send an SDA.
11. The pending-vote reload path was broken: the pending flag lived on the *caller*
    and `on_startup` re-fired the vote to that country, with caller/aggressor not
    persisted. Redesign: `on_declare_war` / `vlc_war_relation_hook` store the
    aggressor on the attacked member; the SDA `on_sent_effect` stores the caller and
    aggressor as country variables on each *receiver* and sets
    `vlc_defence_vote_pending`; `on_startup` re-fires `vlc.1` to receivers that are
    pending and have not voted; the vote reads `var:vlc_defence_caller` /
    `var:vlc_defence_aggressor`. The MON pact clause direction was corrected to
    `AND = { original_tag = SOV  ROOT = { original_tag = MON } }`.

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

Observed results: the current tree loaded through the 1936 initialization point.
The scripted faction, event, GUI, and regional-partner definitions produced no
current-mod parser or unknown-effect diagnostics. The headless process had no
closable X window and returned code 11 when interrupted, so the repository's
strict clean-exit smoke verdict remains unavailable in this environment.

## Smoke gate

- `bash tools/smoke.sh -c -l` — fresh load reached 1936 with no current-mod
  diagnostics. The headless session could not provide the required clean exit
  code. Workshop `mod/ugc_*` warnings remain covered by the existing waivers.

## Engine limitations and design choices for review

- Regional partners and the MON pact live outside the native faction (membership
  is all-or-nothing); they are flag-based and shown in the panel.
- The MON pact is directional in the SDA (only an attack on MON calls Moscow),
  implemented with the tag pair `AND = { original_tag = SOV  ROOT = {
  original_tag = MON } }`; symmetric pact flags would over-call. The earlier clause
  had the direction reversed; it is corrected (open question 6).
- The defence vote uses `requires_acceptance = no` + event options because the
  three-way choice cannot be expressed by the binary accept/reject flow; the
  pending-vote reload path re-fires the event from `on_startup`.
- `add_to_war` / `send_equipment` target `var:vlc_defence_caller` /
  `var:vlc_defence_aggressor`, country variables stored on the receiver; `var:`
  resolution in those fields is verified against vanilla and the variables persist
  across save/load (open question 5 resolved).
- Influence values (leader +250 at start, −10 per aid/stand-aside vote, −100 for
  a join request) and PP costs (50 vote, 25 transit/freight, 250 join) are
  first-pass tuning, not timeline-pinned.
