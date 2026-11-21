# API index — verified against the local 1.20.x install

Everything here was read out of the installed game on 2026-11-21
(`C:\Program Files (x86)\Steam\steamapps\common\Hearts of Iron IV`,
`Operation Postern v1.20.0.0.8873 (0c4f)`). When in doubt, check the file, not the
wiki: the wiki's examples are written against older patches.

## Where the authoritative documentation lives

| What | Path |
|---|---|
| Effects, all of them | `documentation/effects_documentation.md` |
| Triggers | `documentation/triggers_documentation.md` |
| Modifiers | `documentation/modifiers_documentation.md` |
| Localisation formatters / objects | `documentation/loc_formatter_documentation.md`, `loc_objects_documentation.md` |
| Math / script collections | `documentation/script_math_functions.md`, `script_collection_*.md` |
| Console commands | `documentation/console_commands_documentation.md` |

Grep pattern that saves the most time:

```powershell
$g = 'C:\Program Files (x86)\Steam\steamapps\common\Hearts of Iron IV'
Select-String -Path "$g\documentation\effects_documentation.md" -Pattern '^## give_military_access' -Context 0,20
```

## Factions (the backbone of Red / Crown)

Native since 1.19 content and still current in 1.20 — the old "make a faction with
`create_faction` and bolt on opinion modifiers" approach is obsolete.

| Item | Detail |
|---|---|
| Docs | `common/factions/_documentation.md` |
| Create | `create_faction_from_template = faction_template_id` (COUNTRY scope) |
| Old way | `create_faction` is marked **OBSOLETE** in the docs — do not use |
| Templates | `common/factions/templates/*.txt` (`allies.txt`, `axis.txt` are good models) |
| Manifests (main goal) | `common/factions/goals/faction_manifests.txt` |
| Goals | `common/factions/goals/faction_goals_{short,medium,long}_term.txt`, supports `progress` and `ratio_progress` |
| Rules | `common/factions/rules/*.txt` — `joining_rules`, `war_declaration_rules`, `call_to_war_rules`, `peace_rules`, `change_leader_rules`, `dismissal_rules` |
| Effects | `set_faction_rule`, `add_faction_goal`, `add_faction_influence_score`, `set_faction_leader`, `add_to_faction` |
| Triggers | `has_faction_template`, `faction_influence_score`, `faction_influence_rank`, `has_faction_goal` |
| Currency | FI = Faction Initiative; console shortcut `fi X` |

### Gotcha: `type =` spelling
`_documentation.md` lists the rule types in the singular (`joining_rule`,
`call_to_war_rule`). The shipped files use the **plural** (`type = joining_rules`,
`type = call_to_war_rules`). Copy the spelling from the existing rule files.

### Rule costs after the 1.19.4 balance pass
- `war_declaration_rule_faction_leader_only` → −5% war support, −5% stability
- `call_to_war_rule_faction_leader_only` → −5% political power
- `call_to_war_rule_major_only` → −2.5% political power

## Custom diplomatic actions

`common/scripted_diplomatic_actions/` — one commented template file ships with the
game; copy it and fill in.

| Key | Meaning |
|---|---|
| `allowed` / `visible` / `selectable` | gating, root = sender, `FROM`/this = receiver |
| `requires_acceptance = yes` | target must accept; enables the accept/reject popups |
| `cost` / `command_power` | PP / CP price |
| `on_sent_effect`, `complete_effect`, `reject_effect` | hooks |
| `send_scripted_gui` | optional send-confirmation GUI, use `diplomatic_action` as context |
| `can_be_sent` | disables the send button |

This is the right tool for "call an ally to a defence vote", "ask for transit
rights", "ask to move military freight through Suez".

## War / peace hooks (`common/on_actions/00_on_actions.txt`)

Verified names — note there is **no** `on_war_declared`:

- `on_declare_war`
- `on_war_relation_added` (fires for every pair that enters war, always)
- `on_war` (fires once when a country enters war with anyone)
- `on_capitulation`, `on_capitulation_immediate`
- `on_peaceconference_started`, `on_peaceconference_ended`
- `on_startup`
- `on_wargoal_expire`

## Naval treaties

There is **no** `common/naval_treaty` folder. The Washington / London treaties are a
`decision` + `scripted_gui` pair:

- `common/decisions/MTG_naval_treaty.txt`
- `common/scripted_guis/MTG_naval_treaty_scripted_gui.txt`

The May 1936 North Sea fleet review should be built by copying that pair and
changing the tonnage numbers, not by inventing a system.

## 1.20 additions worth knowing (they touch Phase 2 / Phase 4)

- **Army HQs + ship captains** (Thunder at Our Gates): `history/countries/*.txt`
  now calls `set_grand_doctrine` and `add_breakthrough_progress { specialization = ... }`.
  Any history file we write should stay consistent with that model.
- **Doctrine trees** live in `common/doctrines/`, not the old `common/technologies`
  doctrine entries.
- **Balance baseline for this patch**: tank chassis tiers give −5% / +5% / +10% / +12.5%
  soft-hard-air attack from module additive stats; SAMs roughly 9× stronger;
  motorised HP 25 → 27.5; cavalry +20% breakthrough. Re-derive any numbers written
  before October 2026.
