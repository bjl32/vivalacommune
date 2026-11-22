# Viva la Commune

A Hearts of Iron IV total-conversion mod: what if the Paris Commune survived the
spring of 1871, and Europe's 1936 is a contest between a Red bloc led by a French
commune-federation and a Crown bloc led by the German Empire?

The scenario is specified in [`timeline.md`](timeline.md) — 370 lines covering 1871
to the 1 January 1936 start. The implementation plan is [`todo.md`](todo.md),
split into five sequential phases.

## Status

**Phase 1 — skeleton.** The mod loads as an empty shell: it registers the two
country tags that do not exist in vanilla, ships localisation stubs, and adds the
tooling and audited reference docs. Nothing is playable yet; there is no bookmark,
no country history and no territory.

| Phase | What it delivers | State |
|---|---|---|
| 1 | skeleton, tag audit, API index, tooling | in progress |
| 2 | 1936 world: states, country history, armies, bookmark | not started |
| 3 | politics: Red/Crown factions, treaty status, defence votes | not started |
| 4 | content: focus trees, eight 1936 decisions, the Great Reckoning | not started |
| 5 | polish: localisation, GFX, balance, QA, release | not started |

## Requirements

- Hearts of Iron IV **1.20.x** (developed against `1.20.0.0.8873`, checksum `0c4f`)
- Windows: PowerShell 5.1 or 7 for `tools\*.ps1` (the `.cmd` wrappers pick whichever exists)
- Linux / macOS: any POSIX `sh`, plus `bash tools/smoke.sh` for the error-log gate

## Dev install

Use the `.cmd` wrappers — they find PowerShell 7 if present, fall back to Windows
PowerShell 5.1, and pass `-ExecutionPolicy Bypass` so an AllSigned / RemoteSigned
policy cannot block the scripts:

```bat
rem point the launcher at this working copy (re-run if the repo moves)
tools\install-dev.cmd

rem then in the launcher: Mods -> enable "Viva la Commune (dev)" -> Play
```

Smoke test — the gate for every phase is "no unwaived engine errors". Note that HOI4's
`error.log` has no `[ERROR]` prefix; lines look like
`[22:29:03][no_game_date]: Could not load sound file '...'`, so the scripts classify by
message text and take explicit waivers from `tools/smoke-ignore.txt`:

```bat
rem clear the log, launch with -debug, and block until you quit the game
tools\smoke.cmd -Clear -Launch

rem exit 0 = clean, 1 = unwaived errors, 2 = cannot evaluate
rem (no completed session, no log, empty log, or the game did not exit 0)
tools\smoke.cmd
```

The launch records the game's exit code in the session marker, and the check refuses to
grade a session that is missing or did not exit 0 — a process that survives for a few
seconds and then crashes is not a pass.

Unregister the dev install with `tools\install-dev.cmd -Remove`.
If you prefer calling the `.ps1` files directly, run them as
`powershell -ExecutionPolicy Bypass -File tools\smoke.ps1 ...`.

### Linux / macOS

The same two scripts exist as POSIX `sh`, so no PowerShell is involved:

```sh
# writes the .mod into the user-data folder that matches the detected install
bash tools/install-dev.sh
# launcher -> Mods -> enable "Viva la Commune (dev)" -> Play

# clear the log, launch `hoi4 -debug`, block until you quit the game
bash tools/smoke.sh -c -l

# exit 0 = clean, 1 = unwaived errors, 2 = cannot evaluate
bash tools/smoke.sh
```

- The user-data folder is paired with the detected install: XDG for a normal Steam
  install, `~/.var/app/com.valvesoftware.Steam/.local/share/...` for the Flatpak build,
  `~/Documents/Paradox Interactive/...` on macOS. Override with `--user-dir`.
- The game binary is auto-detected across Steam, Flatpak and the macOS `.app` bundle;
  override with `-g/--game-dir`.
- **Flatpak installs are never launched from the host**: the raw binary would run outside
  the sandbox and write its log somewhere other than the folder we watch. Run
  `bash tools/smoke.sh -M` to record a manual session, start the game through Steam, quit,
  then run the check — the verdict says `manual (exit code unavailable)`.
- The launch records the game's exit code; a session that does not exit 0 is not graded.
- Waivers live in `tools/smoke-ignore.txt` — one narrow regex per line, each with a
  written reason (currently: other mods' `mod/ugc_*` descriptors, and four named
  base-game menu sounds). Anything not waived fails the gate.
- `bash tools/install-dev.sh --remove` unregisters the mod.
- **Paths are case-sensitive on Linux.** A folder or file name that differs from the
  vanilla spelling (`common/Country_tags/` instead of `common/country_tags/`) works on
  Windows and silently fails on Linux. Always copy the exact vanilla folder names.
  `.gitattributes` pins `.sh` to LF for the same reason — a CRLF shell script dies on
  `\r` before it runs a single line.

### If your machine refuses unsigned scripts

The wrappers already bypass the execution policy for that invocation, which is the
portable answer (it works for every collaborator without touching their certificate
store). If you want real signatures instead, run once:

```powershell
powershell -ExecutionPolicy Bypass -File tools\sign-scripts.ps1
```

That creates a local self-signed code-signing certificate (`CN=Viva la Commune Dev Tools`),
trusts it for the current user (`CurrentUser\TrustedPublisher`), and signs every
`tools\*.ps1`. It is optional and reversible — `tools\sign-scripts.ps1 -Untrust`
removes the certificate and the trust entry. Note that a self-signed certificate only
helps on the machine that created it; other collaborators still need the `.cmd` path.


## Repository layout

```
common/country_tags/   vlc_countries.txt — ONLY the tags vanilla does not have (EGA, WSL)
common/countries/      colour + graphical culture for those tags
docs/                  tag-audit.md, api-index.md, open-questions.md
history/               per-country history, states, OOB (empty until Phase 2)
localisation/          english + simp_chinese
tools/                 install-dev / smoke, in four flavours:
                         .ps1  PowerShell      .cmd  wrappers (bypass execution policy)
                         .sh   POSIX shell     _lib.*  shared path detection
                       smoke-ignore.txt   waivers for the error-log gate
descriptor.mod         mod manifest (supported_version 1.20.*)
```

Directories that Phase 3–4 will need (`common/factions`, `common/scripted_diplomatic_actions`,
`common/scripted_guis`, `common/on_actions`, …) already exist with `.gitkeep` files so
the layout in `todo.md` matches the repo.

## Conventions

- **Do not re-register vanilla tags.** `common/country_tags/vlc_countries.txt` holds
  only `EGA` and `WSL`; duplicate registration creates duplicate country definitions.
- **Shadow, don't append.** To change a vanilla country, add a file with the *same
  filename* under `history/countries/` (e.g. `SOV - Soviet union.txt`), so it replaces
  the vanilla file instead of stacking on top of it.
- **Localisation files must be UTF-8 with BOM**, otherwise the game silently drops the
  file. Keys for anything we add are prefixed `VLC_`.
- **Verify against the install, not the wiki.** `docs/api-index.md` records what was
  actually checked in this 1.20.x build, including two places where the shipped
  documentation is misleading.
- **One phase at a time**, each phase ends with a `tools\smoke.ps1` run and a commit.

## Troubleshooting

**`git push` fails with `Failed to connect to github.com:443 over proxy`** — a proxy is
hardcoded in your git config but nothing is listening on it. Either start the proxy, or drop
the setting and go direct:

```powershell
git config --global --unset http.proxy
git config --global --unset https.proxy
```

To use a local proxy for a single command instead of permanently:
`git -c http.proxy=http://127.0.0.1:7897 -c https.proxy=http://127.0.0.1:7897 push`

## Documentation

| File | Contents |
|---|---|
| [`timeline.md`](timeline.md) | the setting, 1871–1936 (source of truth for content) |
| [`todo.md`](todo.md) | five-phase implementation plan, gates, progress |
| [`docs/tag-audit.md`](docs/tag-audit.md) | all 62 tags: exists in vanilla, ruling slot, action |
| [`docs/api-index.md`](docs/api-index.md) | verified engine APIs: factions, diplomatic actions, hooks, naval treaties |
| [`docs/open-questions.md`](docs/open-questions.md) | undecided design points and engine limits |
