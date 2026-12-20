# Treaty and defence mechanics (player-facing)

This document explains the Phase 3 politics layer: who can call a defence vote,
what each response does, how procurement eligibility changes, and how to request
passage. It is written for players; script-level detail lives in the source files
and `docs/phase3-verification.md`.

## The two blocs

- **Red Commune** — led by France. Defence members: the Russian Federation,
  Bohemia, Saxony and Ukraine. Mongolia is a *regional partner*: a bilateral pact
  with Moscow that covers an attack on Mongolia, with no general obligation to the
  rest of the bloc.
- **Crown Concord** — led by Germany. Defence members: Austria and Hungary under
  land-defense agreements. Regional partners: Britain (North Sea naval defence),
  the United States (western Atlantic maritime security), Italy (its own waters and
  Mediterranean shipping) and Japan (East Asian waters). Commercial associates:
  China, the Ottomans and Bulgaria — trade, opinion and credit ties only, with no
  guarantee and no automatic war entry.

Native faction membership is the source of truth for defence members. Regional
partners, commercial associates and the Mongolian pact are represented by treaty
flags and shown in the International Relations panel; they are not faction members.

## Calling a defence vote

When a defence member is attacked in a qualifying defensive war, it may request a
defence vote from each eligible partner through the diplomacy screen
(*Request a defence vote*, 50 political power). Eligible partners are:

- countries in the same faction as the attacked country;
- for the Mongolian pact: Moscow, when Mongolia is the attacked country.

An offensive war, a war between two countries outside the treaties, and a war
involving only commercial associates produce no treaty call.

Each partner receives an event with three independent choices:

1. **Enter the war.** The partner joins the attacked country's war against its
   aggressor. No influence cost.
2. **Send material aid.** The partner stays at peace with the aggressor, sends
   200 infantry equipment to the attacked country, gains the *Material aid* idea
   (reduced lend-lease tension) and loses 10 faction influence.
3. **Stand aside.** The partner stays out of the war, loses 10 faction influence,
   takes an opinion penalty, and becomes **ineligible for joint procurement**
   until the next peace conference.

Each response takes effect once; a country that has voted cannot be called again
until peace. A vote that is still pending when the campaign is saved is
re-offered after a reload.

## Procurement eligibility

The *Joint procurement* decision (International Relations category) is available
to countries that are in a faction, a pact, or a Crown regional/commercial
association, and have **not** stood aside. Completing it costs 75 political power
and, after 15 days, returns 1% stability and 25 political power. A country that
stood aside in a defence vote loses this eligibility until the war ends.

## Requesting passage

- **Military transit** (*Request military transit*, 25 political power): the
  sender's troops may cross the receiver's territory. Requires acceptance; the
  grant is paired with a treaty flag and an opinion bonus. Commercial passage
  alone grants no troop access.
- **Poland's ban.** Poland starts with the 1919 troop-transit ban: transit
  requests to Poland are blocked until the *Open the railways to transit*
  decision lifts it. The engine has no directional transit, so "troops may cross
  but not fight through" is approximated by military access plus flag gates.
- **Military freight** (*Request military freight*, 25 political power): a
  separate permission from land transit, gated by its own flag. Suez and North
  Sea freight are represented by the regional-partner commitments (Italy for the
  Mediterranean, Britain for the North Sea); the engine cannot enforce geographic
  chokepoints, so coverage is a treaty-communication approximation, not a map rule.

## The International Relations panel

The *International Relations* decision category opens a panel listing every
treaty country with its bloc and treaty status. For the player's country it
exposes buttons to join the Red Commune or Crown Concord (250 political power,
10 faction influence from the leader) or call a faction member to war. Transit
and freight requests use the acceptance-based diplomatic actions in the
diplomacy screen.

Regional partners receive defence votes when a country covered by their regional
flag is attacked. The regional flags approximate the North Sea, western
Atlantic, Mediterranean, and East Asian commitments until Phase 4 adds
theater-specific rules.

China, the Ottoman Empire, and Bulgaria remain outside the Crown faction. When
Germany is at war, each has a separate intervention decision that sends material
support without automatic war entry.

## Known engine limitations

- Faction membership is all-or-nothing: a regional partner cannot be a member
  with a "naval only" commitment, so limited pacts live outside the native
  faction and are enforced by scripts and flags.
- The leader-only call-to-war rule still leaves the engine's ordinary Call to
  Arms available to a leader; the scripted vote is the intended path, and the
  ordinary interaction is a fallback that bypasses individual votes.
- Geographic commitments (North Sea, Suez, East Asian waters) are flag-based,
  not terrain-enforced.
