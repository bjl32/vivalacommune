# Tag audit — 62 tags from `timeline.md`

Checked 2026-11-21 against:
- `common/country_tags/00_countries.txt` (tag registry)
- `history/countries/` (per-country history, this install uses the `TAG - Name.txt` convention)

Result: **only 2 tags need creating**. `timeline.md` already guessed this ("`EGA` and `WSL` are proposed custom IDs") — that guess is now verified.

## Full table

| tag | 时间线执政槽位 | vanilla 有这个 tag | vanilla history 文件 | 处理 |
|---|---|---|---|---|
| `FRA` | communism | 是 | FRA - France.txt | 复用 |
| `SOV` | communism | 是 | SOV - Soviet union.txt | 复用 + 改名 |
| `CZE` | communism | 是 | CZE - Czechoslovakia.txt | 复用 + 改名 |
| `SAX` | communism | 是 | SAX - Saxony.txt | 复用 |
| `UKR` | communism | 是 | UKR - Ukraine.txt | 复用 |
| `MON` | communism | 是 | MON - Mongolia.txt | 复用 |
| `PRC` | communism | 是 | PRC - ComChina.txt | 复用 |
| `ENG` | democratic | 是 | ENG - Britain.txt | 复用 |
| `IRE` | democratic | 是 | IRE - Ireland.txt | 复用 |
| `SPR` | democratic | 是 | SPR - Spain.txt | 复用 |
| `BEL` | democratic | 是 | BEL - Belgium.txt | 复用 |
| `SWI` | democratic | 是 | SWI - Switzerland.txt | 复用 |
| `DEN` | democratic | 是 | DEN - Denmark.txt | 复用 |
| `SWE` | democratic | 是 | SWE - Sweden.txt | 复用 |
| `FIN` | democratic | 是 | FIN - Finland.txt | 复用 |
| `LIT` | democratic | 是 | LIT - Lithuania.txt | 复用 |
| `CRO` | democratic | 是 | CRO - Croatia.txt | 复用 |
| `SLV` | democratic | 是 | SLV - Slovenia.txt | 复用 |
| `EGA` | democratic | 否 | — | **新建** |
| `GEO` | democratic | 是 | GEO - Georgia.txt | 复用 |
| `ARM` | democratic | 是 | ARM - Armenia.txt | 复用 |
| `AZR` | democratic | 是 | AZR - Azerbaijan.txt | 复用 |
| `USA` | democratic | 是 | USA - USA.txt | 复用 |
| `COL` | democratic | 是 | COL - Colombia.txt | 复用 |
| `PAN` | democratic | 是 | PAN - Panama.txt | 复用 |
| `PAR` | democratic | 是 | PAR - Paraguay.txt | 复用 |
| `AST` | democratic | 是 | AST - Australia.txt | 复用 |
| `SAF` | democratic | 是 | SAF - South Africa.txt | 复用 |
| `PHI` | democratic | 是 | PHI - Philippines.txt | 复用 |
| `GER` | neutrality | 是 | GER - Germany.txt | 复用 |
| `ITA` | neutrality | 是 | ITA - Italy.txt | 复用 |
| `AUS` | neutrality | 是 | AUS - Austria.txt | 复用 |
| `HUN` | neutrality | 是 | HUN - Hungary.txt | 复用 |
| `BUL` | neutrality | 是 | BUL - Bulgaria.txt | 复用 |
| `ROM` | neutrality | 是 | ROM - Romania.txt | 复用 |
| `SER` | neutrality | 是 | SER - Serbia.txt | 复用 |
| `GRE` | neutrality | 是 | GRE - Greece.txt | 复用 |
| `POL` | neutrality | 是 | POL - Poland.txt | 复用 |
| `POR` | neutrality | 是 | POR - Portugal.txt | 复用 |
| `TUR` | neutrality | 是 | TUR - Turkey.txt | 复用 |
| `EGY` | neutrality | 是 | EGY - Egypt.txt | 复用 |
| `SAU` | neutrality | 是 | SAU - Saudi Arabia.txt | 复用 |
| `PER` | neutrality | 是 | PER - Persia.txt | 复用 |
| `AFG` | neutrality | 是 | AFG - Afghanistan.txt | 复用 |
| `BUK` | neutrality | 是 | BUK - Bukharan Republic.txt | 复用 |
| `KHI` | neutrality | 是 | KHI - Khiva.txt | 复用 |
| `MOR` | neutrality | 是 | MOR - Morocco.txt | 复用 |
| `TUN` | neutrality | 是 | TUN - Tunisia.txt | 复用 |
| `ETH` | neutrality | 是 | ETH - Ethiopia.txt | 复用 |
| `WSL` | neutrality | 否 | — | **新建** |
| `JAP` | neutrality | 是 | JAP - Japan.txt | 复用 |
| `MAN` | neutrality | 是 | MAN - Manchukou.txt | 复用 |
| `CHI` | neutrality | 是 | CHI - China.txt | 复用 |
| `VIN` | neutrality | 是 | VIN - Vietnam.txt | 复用 |
| `CAM` | neutrality | 是 | CAM - Cambodia.txt | 复用 |
| `SIA` | neutrality | 是 | SIA - Siam.txt | 复用 |
| `RAJ` | neutrality | 是 | RAJ - British Raj.txt | 复用 |
| `MEX` | neutrality | 是 | MEX - Mexico.txt | 复用 |
| `CUB` | neutrality | 是 | CUB - Cuba.txt | 复用 |
| `BRA` | neutrality | 是 | BRA - Brazil.txt | 复用 |
| `ARG` | neutrality | 是 | ARG - Argentina.txt | 复用 |
| `BOL` | neutrality | 是 | BOL - Bolivia.txt | 复用 |

Totals: 58 reuse · 2 reuse + rename · 2 create.

## What this means for the mod

### Created tags (`common/country_tags/vlc_countries.txt`)
- `EGA` — Eastern Galicia, democratic, capital Lviv
- `WSL` — Wassoulou, neutrality (traditional monarchy)

Both also need, in Phase 2: `history/countries`, `gfx/flags` (82x52 / 41x26 /
10x7 + one flag per ideology variant), and state ownership. The colour and
`graphical_culture` stubs already exist in `common/countries/`.

### Renamed tags
- `SOV` — Soviet Union → **Russian Federation** (the timeline's federal republic)
- `CZE` — Czechoslovakia → **Bohemia** (Prague's republican government)

Renaming is a localisation change. Two consequences to keep in mind:
- `common/countries/Soviet Union.txt` / `Czechoslovakia.txt` still hold the
  vanilla colours and graphical cultures — fine unless we want new colours.
- Vanilla content that refers to `SOV` (focus trees, events, ideas) will read
  as "Russia" once we replace its history. Phase 2 must shadow
  `history/countries/SOV - Soviet union.txt` and
  `history/countries/CZE - Czechoslovakia.txt` with our own files, or the
  vanilla politics will load on top of our world.

### Reused tags — landmines
- `SAX` is Saxony in vanilla and already has `history/countries/SAX - Saxony.txt`
  (a releasable). We must shadow that file, not append to it.
- `VIN` (Vietnam), `BUK` (Bukharan Republic), `KHI` (Khiva), `SLV` (Slovenia),
  `CRO`, `UKR`, `MON` all exist with vanilla histories and are
  partly tied to vanilla focus trees. Phase 2 shadows the ones we change.
- `MAN`'s vanilla history file is spelled `Manchukou.txt` (sic) — keep the
  same filename when shadowing.

## Verification command

```powershell
# re-run the whole audit in one go
$g = 'C:\Program Files (x86)\Steam\steamapps\common\Hearts of Iron IV'
Select-String -Path "$g\common\country_tags\00_countries.txt" -Pattern '^\s*(FRA|SOV|GER|ITA|ENG|USA|JAP|CHI|PRC|MAN|CZE|SAX|UKR|MON|POL)\s*='
Get-ChildItem "$g\history\countries" -File | Select-Object -ExpandProperty Name
```
