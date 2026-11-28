# 1936 economic baseline

Baseline for the five great powers the timeline names as the war's
industrial contenders: FRA, SOV, GER, ENG, USA. The figures below are what
the loaded mod actually produces in a 1936-01 start (state factories,
manpower, air/naval bases after our ownership overrides), cross-checked
against `timeline.md`'s narrative so the numbers tell the same story as the
prose.

This is a *reference* doc, not code. If a later phase wants to tune a number,
change the state `buildings` / `manpower` (steps 2–3) and re-derive the row.
The engine merges state files by path, so our `history/states/*.txt` wins.

## How to read it

- **civ / mil factories** = `industrial_complex` (civilian) and
  `military_industrial_complex` / `arms_factory` (military) summed over every
  state the country owns.
- **air / naval base, dockyard** = sums of the same state buildings.
- **manpower** = sum of state `manpower` for owned states.
- **divisions** = count of `division=` blocks in the country's 1936 OOB
  (`history/units/<TAG>_1936.txt`).

## The table

| Country | civ fac | mil fac | air base | naval base | dockyard | manpower | divisions |
|---|---:|---:|---:|---:|---:|---:|---:|
| **FRA** (French Commune) | 61 | 14 | 102 | 111 | 19 | 107 M | 59 |
| **SOV** (Russian Fed.) | 85 | 74 | 138 | 50 | 10 | 156 M | 134 |
| **GER** (German Empire) | 55 | 68 | 84 | 34 | 26 | 53 M | 109 |
| **ENG** (Britain) | 54 | 27 | 106 | 186 | 36 | 121 M | 20 |
| **USA** | 174 | 12 | 117 | 122 | 35 | 125 M | 27 |

Red bloc second tier, for reference:

| Country | civ fac | mil fac | air base | divisions |
|---|---:|---:|---:|---:|
| **CZE** (Bohemia) | 11 | 7 | 10 | 26 |
| **SAX** (Saxony) | 17 | 7 | 0 | 20 |
| **UKR** (Ukraine) | 4 | 3 | 19 | 59 |
| **POL** | 23 | 12 | — | (vanilla) |

## Narrative consistency

**France — the industrial and aviation leader.** The timeline makes
Rossel's France the country that can "sustain a global alliance" and the
pioneer of a standing, standardized air force (1880s–1900s aircraft
contracts, 1913 mail-route squadrons, 1930s fighter/night-bomber
production). The numbers agree: France pairs the continent's largest
civilian factory base after the USSR (61) with a large air-base network
(102) and the strongest pre-war fighter/bomber stockpile. Its 59-division
army is the third largest in Europe, behind Russia and Germany. The one deliberate gap: military
factories (14) are low, because the Commune fields equipment through
civilian workshops and standing production orders rather than a
standalone arms sector — matching the "workshops / industrial boards"
economy. If France should read as *the* arms leader, raise a few `arms_factory`
in its core industrial states.

**Russia — manpower and depth, not precision.** The Russian Federation is the
largest economy by manpower (156 M) and holds the most military factories
(74) of any European power, consistent with the Red defense convention and
state-bank-funded industrialization. Its 134 divisions are the largest army
in the world. The timeline's caveat is mobility, not output: "the federation's
long rail lines limit mobility," so its advantage is sustained volume, not
speed. Baku oil and Ukrainian coal underpin the military-factory base.

**Germany — the continental heavy-industry and standing-army core.** The
timeline: "Germany has the strongest heavy industry on the continent and the
largest ready army." The numbers agree on the army (109 divisions — we load
the 1939 OOB so Germany opens with a mobilized, large force) and on the
industrial character: 55 civilian + 68 military factories, concentrated in
chemicals, steel and rail equipment. Its air and naval bases are modest
(84 / 34), consistent with a land-power orientation and the North Sea
ceiling.

**Britain — the naval and imperial power.** Britain is the only power whose
defining strength is sea power: 186 naval bases and 36 dockyards, both the
highest in the world, plus a 121 M manpower pool (dominion and imperial),
second only to the United States. Its army is small (20 divisions) by design — the
timeline's Britain "keeps the strongest fleet" and relies on naval ceiling
and empire, not a continental army. 54 civilian factories back a trading
economy.

**USA — latent mass production, not a peacetime army.** The timeline calls
America "the largest potential industrial contribution to the war." That is
the 174 civilian factories — by far the largest factory base in the world —
against a small standing army (27 divisions, 12 military factories). The
economy is mass-production and consumer-credit driven; the military is a
shell that fills out only in a general war. The baseline deliberately leaves
the US the biggest *potential*, not the biggest *present*, force.

## Known gaps / tuning levers

- **France military factories (14)** are the weakest of the great powers'
  arms sectors. Narrative says France leads in *aircraft and precision*
  industry, not tank guns; if the dry run shows France can't field its
  59-division + air plan, add `arms_factory` to Paris/North states.
- **Saxony has 0 air bases** — correct (a land power, no air arm in the
  timeline), but its 20 divisions with no air support may be fragile; a
  small `air_base` in Dresden (state 65) is a candidate tweak.
- **Ukraine 4 civilian factories** is low for a grain+coal state; the
  timeline trades "grain and coal for industrial equipment," so a low
  factory base is *intended* (it imports machinery).
- **Resource endowments** (oil, steel, coal, rubber, aluminium, tungsten)
  live in `map/provinces.bmp` (binary) and are tied to provinces, not
  owners. They follow our state-ownership overrides automatically. If a
  specific resource must move (e.g. give France more aluminium), that is a
  map edit and belongs in a later phase, not step 5.
