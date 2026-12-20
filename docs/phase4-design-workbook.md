# Viva la Commune — Phase 4 Design Workbook

Print this workbook and fill it in before implementing Phase 4. Use the scenario
text in `Viva la Commune.md` and the completed Phase 3 mechanics as the starting
constraints. Leave a field blank when the design is deliberately undecided.

## Design record

| Field | Decision |
|---|---|
| Designer | |
| Date | |
| Design version | |
| Review date | |
| Phase 4 target commit | |
| Phase 4 scope owner | |

## Phase 4 outcome

Write the player experience this phase must deliver in one paragraph.

______________________________________________________________________________

______________________________________________________________________________

______________________________________________________________________________

### Completion standard

- [ ] Four major focus trees are playable.
- [ ] The selected minor-country trees are playable.
- [ ] All eight 1936 decision points can appear and resolve.
- [ ] The Great Reckoning chain has a complete local-war branch and escalation branch.
- [ ] Crown internal responses can change treaty participation.
- [ ] AI countries can progress without an immediate scripted world war.
- [ ] A fresh 1936 campaign reaches 1937-06-01 without a content deadlock.
- [ ] Every new player-facing key has English and Simplified Chinese text.

Additional completion conditions

______________________________________________________________________________

______________________________________________________________________________

## Fixed inputs from earlier phases

These inputs should remain stable unless this workbook records an explicit change.

| Input | Current value | Change required |
|---|---|---|
| HOI4 version | 1.20.x | |
| Map approach | State ownership and cores, no province map redraw | |
| Red leader | France | |
| Crown leader | Germany | |
| Red defense members | France, Russian Federation, Bohemia, Saxony, Ukraine | |
| Crown defense members | Germany, Austria, Hungary | |
| Red regional partner | Mongolia with Moscow | |
| Crown regional partners | Britain, United States, Italy, Japan | |
| Crown commercial associates | China, Ottoman Empire, Bulgaria | |
| Defense response choices | Enter war, material aid, stand aside | |
| Transit system | Acceptance-based diplomatic action | |
| Procurement penalty | Standing aside removes eligibility until peace | |

Changes to fixed inputs and their reason

______________________________________________________________________________

______________________________________________________________________________

## 1. Phase boundaries and content budget

### Include in Phase 4

- [ ] Focus trees
- [ ] 1936 decision chains
- [ ] Great Reckoning escalation
- [ ] Crown treaty reviews
- [ ] AI strategy and weights
- [ ] Content-specific ideas and modifiers
- [ ] Events needed to connect the above

### Defer to Phase 5

- [ ] Final GFX
- [ ] Final balance pass
- [ ] Full localisation audit
- [ ] Release packaging
- [ ] Multiplayer or achievement support

Other deferred work

______________________________________________________________________________

### Implementation order

Number the work packages in the order they should be built.

| Work package | Order | Dependency | Owner |
|---|---:|---|---|
| Shared scripted effects and triggers | | | |
| France focus tree | | | |
| Russian Federation focus tree | | | |
| German Empire focus tree | | | |
| Britain focus tree | | | |
| Minor-country trees | | | |
| 1936 decision chains | | | |
| Great Reckoning | | | |
| AI strategy | | | |
| Integration and QA | | | |

## 2. Major focus-tree plan

Choose the branches each country must have at the end of Phase 4. Record the
political, economic, military, and diplomatic purpose of each branch.

### France — French Commune

| Branch | Include | Purpose | Required decisions or events |
|---|---|---|---|
| Commune and council government | [ ] | | |
| National production plan | [ ] | | |
| Air force and engine program | [ ] | | |
| Red defense leadership | [ ] | | |
| Poland and Lviv diplomacy | [ ] | | |
| Spain and Ethiopia support | [ ] | | |
| Other | [ ] | | |

Starting political tension

______________________________________________________________________________

France's strongest player choice

______________________________________________________________________________

### Russian Federation

| Branch | Include | Purpose | Required decisions or events |
|---|---|---|---|
| Federal consolidation | [ ] | | |
| Regional budget autonomy | [ ] | | |
| Western railway investment | [ ] | | |
| Mongolia defense pact | [ ] | | |
| Ukraine and Eastern Galicia | [ ] | | |
| Red defense commitment | [ ] | | |
| Other | [ ] | | |

Starting political tension

______________________________________________________________________________

Russian Federation's strongest player choice

______________________________________________________________________________

### German Empire

| Branch | Include | Purpose | Required decisions or events |
|---|---|---|---|
| Crown leadership and Reichstag funding | [ ] | | |
| Continental defense | [ ] | | |
| Polish transit objective | [ ] | | |
| Bohemian autonomy settlement | [ ] | | |
| Bohemian plebiscite and ultimatum | [ ] | | |
| North Sea fleet review | [ ] | | |
| Other | [ ] | | |

Starting political tension

______________________________________________________________________________

German Empire's strongest player choice

______________________________________________________________________________

### Britain

| Branch | Include | Purpose | Required decisions or events |
|---|---|---|---|
| North Sea fleet ceiling | [ ] | | |
| Suez and Mediterranean freight | [ ] | | |
| Irish constitutional settlement | [ ] | | |
| Indian provincial elections | [ ] | | |
| Crown land-war restraint | [ ] | | |
| Atlantic and Pacific commitments | [ ] | | |
| Other | [ ] | | |

Starting political tension

______________________________________________________________________________

Britain's strongest player choice

______________________________________________________________________________

## 3. Minor-country content plan

Select the countries that receive dedicated trees, shared trees, or decision-only
content. Avoid creating a full tree without a defined player choice.

| Country | Dedicated tree | Shared tree | Decision-only | Main conflict | Required outcome |
|---|---:|---:|---:|---|---|
| Bohemia `CZE` | [ ] | [ ] | [ ] | | |
| Saxony `SAX` | [ ] | [ ] | [ ] | | |
| Poland `POL` | [ ] | [ ] | [ ] | | |
| Ukraine `UKR` | [ ] | [ ] | [ ] | | |
| Italy `ITA` | [ ] | [ ] | [ ] | | |
| Japan `JAP` | [ ] | [ ] | [ ] | | |
| United States `USA` | [ ] | [ ] | [ ] | | |
| China `CHI` | [ ] | [ ] | [ ] | | |
| Ottoman Empire `TUR` | [ ] | [ ] | [ ] | | |
| Bulgaria `BUL` | [ ] | [ ] | [ ] | | |
| Spain `SPR` | [ ] | [ ] | [ ] | | |
| Ethiopia `ETH` | [ ] | [ ] | [ ] | | |

Other countries in scope

______________________________________________________________________________

## 4. Eight 1936 decision chains

For every decision, fill the fields before writing script. Each chain needs a
visible entry condition, player-facing choices, effects, AI behavior, and a
defined resolution state.

### Decision 1 — Warsaw rail conference

| Field | Design |
|---|---|
| Target month or date | January 1936 |
| Countries that can act | |
| Entry trigger | |
| Political context | |
| Choice A | |
| Choice A effects | |
| Choice B | |
| Choice B effects | |
| Choice C | |
| Choice C effects | |
| Kyiv mediation option | |
| Transit consequence | |
| AI preference | |
| Failure or timeout result | |

Notes

______________________________________________________________________________

### Decision 2 — Spanish election

| Field | Design |
|---|---|
| Target month or date | March 1936 |
| Countries that can act | |
| Entry trigger | |
| Coalition or election choices | |
| Relief-spending consequence | |
| Catalan-autonomy consequence | |
| Officer-appointment consequence | |
| Union-response consequence | |
| Government stability result | |
| AI preference | |
| Failure or timeout result | |

Notes

______________________________________________________________________________

### Decision 3 — Ethiopian talks

| Field | Design |
|---|---|
| Target month or date | Spring 1936 |
| Countries that can act | |
| Entry trigger | |
| Ethiopian demand | |
| Italian choice | |
| British Suez choice | |
| Freight-access consequence | |
| War consequence | |
| AI preference | |
| Failure or timeout result | |

Notes

______________________________________________________________________________

### Decision 4 — North Sea fleet review

| Field | Design |
|---|---|
| Target month or date | May 1936 |
| Countries that can act | |
| Entry trigger | |
| German request | |
| British response | |
| Fleet ceiling value | |
| Crown land-war assurance | |
| Treaty privilege consequence | |
| AI preference | |
| Failure or timeout result | |

Notes

______________________________________________________________________________

### Decision 5 — China's northern policy

| Field | Design |
|---|---|
| Target month or date | Midyear 1936 |
| Countries that can act | |
| Entry trigger | |
| Resistance-to-Japan choice | |
| Negotiation-with-Communists choice | |
| Provincial cooperation result | |
| Japanese response | |
| Crown commercial consequence | |
| AI preference | |
| Failure or timeout result | |

Notes

______________________________________________________________________________

### Decision 6 — Bohemian districts

| Field | Design |
|---|---|
| Target month or date | Midyear 1936 |
| Countries that can act | |
| Entry trigger | |
| Prague autonomy offer | |
| Berlin plebiscite demand | |
| Dresden union response | |
| Vienna freight response | |
| Refusal consequence | |
| Great Reckoning flag or stage | |
| AI preference | |
| Failure or timeout result | |

Notes

______________________________________________________________________________

### Decision 7 — Mexico's oil dispute

| Field | Design |
|---|---|
| Target month or date | Later 1936 |
| Countries that can act | |
| Entry trigger | |
| Arbitration choice | |
| Hard-line choice | |
| Union consequence | |
| Foreign-company consequence | |
| Export consequence | |
| AI preference | |
| Failure or timeout result | |

Notes

______________________________________________________________________________

### Decision 8 — American election

| Field | Design |
|---|---|
| Target month or date | November 1936 |
| Countries that can act | |
| Entry trigger | |
| Recovery-program choice | |
| Atlantic-defense choice | |
| Pacific-fleet choice | |
| Domestic-relief consequence | |
| Crown regional consequence | |
| AI preference | |
| Failure or timeout result | |

Notes

______________________________________________________________________________

## 5. Great Reckoning design

Define the chain as explicit states. Every transition needs a trigger, a player
choice when appropriate, and a recovery or escalation result.

| Stage | State name | Entry trigger | Player choice | Success result | Failure result |
|---:|---|---|---|---|---|
| 0 | Bohemian dispute open | | | | |
| 1 | Autonomy negotiation | | | | |
| 2 | Plebiscite demand | | | | |
| 3 | Prague refusal | | | | |
| 4 | German intervention | | | | |
| 5 | Red defense vote | | | | |
| 6 | Local war | | | | |
| 7 | Material-support settlement | | | | |
| 8 | Direct war with France or Russia | | | | |
| 9 | Great Reckoning active | | | | |

### Escalation rules

- [ ] A local war can end with material aid and no Great Reckoning.
- [ ] The Great Reckoning requires Germany to enter a direct war with France or Russia.
- [ ] Polish transit remains a secondary route.
- [ ] Treaty votes cannot fire twice for the same war.
- [ ] Standing aside changes procurement eligibility.
- [ ] Peace clears temporary vote and war-state flags.
- [ ] Save and reload preserves the current stage.

Additional escalation rule

______________________________________________________________________________

### Great Reckoning consequences

| System | Consequence before escalation | Consequence after escalation |
|---|---|---|
| Red influence | | |
| Crown influence | | |
| Britain | | |
| Poland | | |
| Ukraine and Eastern Galicia | | |
| Austria and Hungary | | |
| Military production | | |
| World tension | | |

## 6. Crown treaty reviews

Plan the internal Crown response when Italy or Japan starts an offensive, and
when Germany escalates in Central Europe.

| Theater | Trigger | Mediation option | Volunteer-support option | Suspend privileges option | AI rule |
|---|---|---|---|---|---|
| Ethiopia | | | | | |
| China and Japan | | | | | |
| Bohemia | | | | | |
| Poland | | | | | |
| North Sea | | | | | |

## 7. Ideas, modifiers, and scripted interfaces

List each new persistent mechanic and the condition that removes it.

| ID or name | Country or scope | Effect | Added by | Removed by | Localisation complete |
|---|---|---|---|---|---:|
| | | | | | [ ] |
| | | | | | [ ] |
| | | | | | [ ] |
| | | | | | [ ] |
| | | | | | [ ] |
| | | | | | [ ] |

Shared scripted effects required by Phase 4

______________________________________________________________________________

Shared scripted triggers required by Phase 4

______________________________________________________________________________

## 8. AI pacing

Set the desired behavior before assigning weights.

| Country or bloc | First priority | Second priority | War threshold | Avoid until | Notes |
|---|---|---|---|---|---|
| France | | | | | |
| Russian Federation | | | | | |
| Germany | | | | | |
| Britain | | | | | |
| Italy | | | | | |
| Japan | | | | | |
| United States | | | | | |
| Bohemia | | | | | |
| Poland | | | | | |

### World-war guardrails

- [ ] Germany does not immediately choose the most escalatory Bohemian route.
- [ ] France and Russia can choose material aid without automatic intervention.
- [ ] Britain can remain out of a continental land war.
- [ ] Italy and Japan can create separate theaters.
- [ ] Commercial associates do not enter a war automatically.
- [ ] The AI can resolve a decision chain without waiting for a human-only action.

Additional guardrail

______________________________________________________________________________

## 9. Localisation and player communication

### Required text groups

- [ ] Focus names and descriptions
- [ ] Decision names and descriptions
- [ ] Event titles and descriptions
- [ ] Event options and tooltips
- [ ] Ideas and modifiers
- [ ] AI-visible treaty explanations
- [ ] Great Reckoning stage explanations
- [ ] Error or blocked-action feedback

Terminology decisions

| Concept | English term | Simplified Chinese term | Notes |
|---|---|---|---|
| Red bloc | | | |
| Crown bloc | | | |
| Defense member | | | |
| Regional partner | | | |
| Commercial associate | | | |
| Stand aside | | | |
| Great Reckoning | | | |

## 10. Test plan

### Focus-tree tests

| Test | Country | Starting save | Expected result | Passed |
|---|---|---|---|---:|
| Branch can start | | | | [ ] |
| Mutually exclusive branch is blocked | | | | [ ] |
| Branch survives save and reload | | | | [ ] |
| AI completes a valid branch | | | | [ ] |

### Decision-chain tests

| Test | Decision | Choice path | Expected flags or effects | Passed |
|---|---|---|---|---:|
| Entry trigger | | | | [ ] |
| Each option resolves once | | | | [ ] |
| Timeout resolves | | | | [ ] |
| Save and reload preserves state | | | | [ ] |
| AI path resolves | | | | [ ] |

### Great Reckoning tests

- [ ] Negotiated Bohemian settlement keeps the war local.
- [ ] Refused plebiscite reaches German intervention.
- [ ] Bohemia can request all intended defence responses.
- [ ] Material aid keeps the responding country out of the war.
- [ ] Standing aside removes procurement eligibility.
- [ ] Direct war with France or Russia activates the Great Reckoning.
- [ ] A peace conference clears temporary Phase 4 flags.
- [ ] A pending vote survives save and reload.

## 11. Open decisions

Record every unresolved choice here instead of silently choosing during coding.

| ID | Question | Options | Selected option | Reason | Owner |
|---|---|---|---|---|---|
| P4-01 | | | | | |
| P4-02 | | | | | |
| P4-03 | | | | | |
| P4-04 | | | | | |
| P4-05 | | | | | |
| P4-06 | | | | | |
| P4-07 | | | | | |
| P4-08 | | | | | |

## 12. Approval before implementation

- [ ] The focus-tree branches are approved.
- [ ] The eight decision chains are approved.
- [ ] Great Reckoning transitions are approved.
- [ ] AI guardrails are approved.
- [ ] New ideas and modifiers are approved.
- [ ] Localisation terminology is approved.
- [ ] Deferred content is recorded.

Final notes

______________________________________________________________________________

______________________________________________________________________________

Designer signature ____________________________  Date ________________________

Reviewer signature ____________________________  Date ________________________
