# State ownership map — 1936 starting world

Source of truth for step 2 (state overrides). Every timeline border
conclusion is mapped to a vanilla state id; the new owner and cores are
listed. States whose ownership does not change vs. vanilla 1936 are
listed in a "no change" section at the bottom.

Convention: "override" means shipping our own `history/states/<id>-<Name>.txt`
in the mod; the engine merges by path, mod file wins.

## Changes vs. vanilla 1936

### Poland — Congress Poland and prewar German provinces

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 63 | WestPrussen | GER | **POL** | POL | 1919: Germany keeps Danzig + prewar provinces |
| 66 | Niederschlesien | GER | **POL** | POL | 1919: prewar provinces |
| 67 | Oberschlesien | GER | **POL** | POL | 1919: prewar provinces |
| 68 | Wartheland | GER | **POL** | POL | 1919: prewar provinces |
| 85 | Danzig | POL | **GER** | GER | 1919: Germany keeps Danzig |

Note: states 63/66/67/68 are currently owned by GER in vanilla 1936
(they are the Silesian/Prussian provinces that were part of prewar Germany
but transferred to Poland in 1919 in our timeline). The 1919 settlement
sends them to POL; Danzig (85) goes the other way to GER.

### Eastern Galicia — new tag EGA

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 171 | Galicia | SPR | **EGA** | EGA | 1919: Eastern Galicia remains a neutral republic |

State 171 currently has cores `GLC` and `SPR`. The new file should set
`owner = EGA` and `add_core_of = EGA`.

### Western Galicia — absorbed into Poland

States 89 (Krakow), 90 (Lwow), 91 (Tarnopol), 92 (Lublin), 93 (Volhynian)
already have `owner = POL` in vanilla 1936 and carry `add_core_of = POL`.
No override needed; these are already correctly owned by Poland.

### Ukraine — four states transferred from SOV to UKR

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 192 | Odessa | SOV | **UKR** | UKR | 1919: Ukraine holds Odesa |
| 193 | Kiev | SOV | **UKR** | UKR | 1919: Ukraine governs from Kyiv |
| 221 | Kharkov | SOV | **UKR** | UKR | 1919: Ukraine holds Kharkiv |
| 227 | Stalino | SOV | **UKR** | UKR | 1919: Donbas west of Don Host boundary |

State 227 (Stalino) is the Donbas coal region; the timeline says Ukraine
holds the Donbas west of the old Don Host boundary. In vanilla 1936 the
Don Host line falls roughly at the Donets river; state 227 is on the
Ukrainian side. No further Ukrainian states need transfer.

### Bohemia — CZE becomes "Bohemia"

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 9 | Czechoslovakia | CZE | CZE | CZE | No change; rename handled in localisation |
| 69 | Sudatenland | CZE | CZE | CZE, GER | No change (Sudetenland stays in Bohemia) |
| 74 | East Sudatenland | CZE | CZE | CZE, GER | No change |
| 75 | Moravia | CZE | CZE | CZE | No change |

Slovakia (70, 71) and Carpathian Ruthenia (73) are transferred to HUN:

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 70 | Slovakia | CZE | **HUN** | HUN | 1919: Budapest retains Slovak lands |
| 71 | East Slovakia | CZE | **HUN** | HUN | 1919: Budapest retains Slovak lands |
| 73 | Carpathian Ruthenia | CZE | **HUN** | HUN | 1919: Budapest retains Slovak lands |

### Hungary — Transylvania returned to HUN

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 76 | Northern Transylvania | ROM | **HUN** | HUN | 1919: Budapest retains Transylvania |
| 83 | crisana | ROM | **HUN** | HUN | 1919: Budapest retains Transylvania |
| 84 | Transylvania | ROM | **HUN** | HUN | 1919: Budapest retains Transylvania |
| 82 | Banat | ROM | **HUN** | HUN | 1919: Budapest retains Transylvania (Banat is part of the Tisza–Danube region) |

Note: state 82 (Banat) is currently owned by ROM with cores ROM and TRA.
The 1919 settlement gives Transylvania back to Hungary; Banat (the
multi-ethnic triangle south of the Tisza) was part of the old Hungarian
kingdom. Transfer it to HUN.

### Croatia — Dalmatia and coastal states

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 103 | Croatia | YUG | **CRO** | CRO | 1919: Croatia governs most of Dalmatia |
| 109 | Eastern Croatia | YUG | **CRO** | CRO | 1919: Croatia governs most of Dalmatia |
| 163 | Dalmatia | ITA | **CRO** | CRO | 1919: Croatia governs most of Dalmatia |

### Slovenia — new tag SLV

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 102 | North-Eastern Slovenia | YUG | **SLV** | SLV | 1919: Ljubljana wins recognition as a separate Slovene state |

### Bosnia — no change (stays with YUG / or assign to CRO?)

State 104 (Bosnia) currently has owner YUG with cores YUG and BOS.
The 1919 settlement does not explicitly assign Bosnia; it was part of the
Austro-Hungarian remainder. In our timeline, Bosnia was under Ottoman
rule (the Ottoman Empire kept Bosnia). Transfer to TUR:

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 104 | Bosnia | YUG | **TUR** | BOS | Ottoman Empire keeps Bosnia |

### Montenegro / Macedonia / Kosovo — YUG remainder

States 105 (Montenegro), 106 (Macedonia), 107 (Kosovo), 108 (Eastern Serbia)
currently have owner YUG. In our timeline, Yugoslavia as a state does not
exist (the 1919 settlement did not create it). These regions were part of
the Ottoman Empire or Serbia. Transfer to SER:

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 105 | Montenegro | YUG | **SER** | SER | Serbia (Ottoman remainder) |
| 106 | Macedonia | YUG | **SER** | SER | Serbia (Ottoman remainder) |
| 107 | Kosavo | YUG | **SER** | SER | Serbia (Ottoman remainder) |
| 108 | Eastern Serbia | YUG | **SER** | SER | Serbia |

### Romania — Bessarabia stays with ROM

States 78 (Bessarabia) and 76 (Northern Transylvania) are already
correctly owned by ROM (78) and transferred to HUN (76, above). No further
Romanian changes.

### Alsace-Lorraine — no change

State 17 (Alsace Lorraine) already has owner FRA. The 1871 Brussels
treaty restored the prewar border; this matches the 1936 vanilla state.
No override needed.

### Saxony — independent communist state (tag SAX)

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 65 | Sachsen | GER | **SAX** | SAX | Saxony is an independent state in this timeline |

State 65 (Sachsen) currently has `owner = GER` with cores `GER` and `SAX`.
The override sets `owner = SAX` and `add_core_of = SAX` only. `SAX -
Saxony.txt` (vanilla) already has `capital = 65`, so it needs no shadow.

### Wassoulou — new tag WSL

| State id | Vanilla name | Vanilla owner | New owner | Cores (new) | Timeline source |
|---|---|---|---|---|---|
| 556 | Mali | FRA | **WSL** | WSL | 1900: Wassoulou remains independent, trading through French ports |

State 556 (Mali) currently has `owner = FRA` and `add_core_of = MLI`. The
override sets `owner = WSL` and `add_core_of = WSL`.

## No-change states (ownership matches timeline)

| State id | Name | Owner | Rationale |
|---|---|---|---|
| 17 | Alsace Lorraine | FRA | 1871 Brussels treaty restored prewar border |
| 4 | Austria | AUS | No change in timeline |
| 152 | Upper Austria | AUS | No change |
| 43 | Hungary | HUN | No change (Transylvania returned, see above) |
| 155 | Western Hungary | HUN | No change |
| 63–68 | German states | (see Poland section) | |
| 137 | Crimea | SOV | Crimea autonomous in Russian federation |
| 146–150 | Finland states | FIN | Finland independent |
| 11 | Kaunas | LIT | Lithuania independent |
| 12 | Latvia | LAT | Latvia in Russian federation (regional) |
| 13 | Estonia | EST | Estonia in Russian federation (regional) |

## Summary of state overrides to write in step 2

| State id | Action |
|---|---|
| 171 | Override: owner SPR→EGA, cores GLC/SPR→EGA |
| 192 | Override: owner SOV→UKR, cores SOV/UKR→UKR |
| 193 | Override: owner SOV→UKR, cores SOV/UKR→UKR |
| 221 | Override: owner SOV→UKR, cores SOV/UKR→UKR |
| 227 | Override: owner SOV→UKR, cores SOV/UKR→UKR |
| 70 | Override: owner CZE→HUN, cores CZE/SLO→HUN |
| 71 | Override: owner CZE→HUN, cores CZE/SLO→HUN |
| 73 | Override: owner CZE→HUN, cores CZE/SLO/UKR/HUN→HUN |
| 76 | Override: owner ROM→HUN, cores ROM/TRA→HUN |
| 83 | Override: owner ROM→HUN, cores ROM/TRA→HUN |
| 84 | Override: owner ROM→HUN, cores ROM/TRA→HUN |
| 82 | Override: owner ROM→HUN, cores ROM/TRA→HUN |
| 102 | Override: owner YUG→SLV, cores YUG/SLV→SLV |
| 103 | Override: owner YUG→CRO, cores YUG/CRO→CRO |
| 109 | Override: owner YUG→CRO, cores YUG/CRO→CRO |
| 163 | Override: owner ITA→CRO, cores YUG/CRO/LBV→CRO |
| 104 | Override: owner YUG→TUR, cores YUG/BOS→BOS |
| 105 | Override: owner YUG→SER, cores YUG→SER |
| 106 | Override: owner YUG→SER, cores YUG→SER |
| 107 | Override: owner YUG→SER, cores YUG→SER |
| 108 | Override: owner YUG→SER, cores YUG→SER |
| 63 | Override: owner GER→POL, cores GER/KSH/PRE→POL |
| 66 | Override: owner GER→POL, cores GER/SIL/PRE→POL |
| 67 | Override: owner GER→POL, cores GER/SIL/PRE→POL |
| 68 | Override: owner GER→POL, cores GER/PRE→POL |
| 85 | Override: owner POL→GER, cores POL→GER |
| 556 | Override: owner FRA→WSL, cores MLI→WSL |
| 65 | Override: owner GER→SAX, cores GER/SAX→SAX |

30 states to override.
