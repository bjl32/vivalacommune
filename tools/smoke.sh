#!/usr/bin/env sh
# Smoke test: does the mod load without engine errors? (Linux / macOS)
#
# HOI4's error.log has no severity prefix - a line looks like
#   [22:29:03][no_game_date]: Could not load sound file '...'
# so a literal "[ERROR]" matches nothing. This script classifies lines by message
# text, and lets known-unrelated noise be waived one pattern at a time in
# tools/smoke-ignore.txt (never by message family).
#
# A verdict also needs evidence that the run finished: -l waits for the game to exit
# and records its exit code, and the check refuses to grade a session that is missing
# or did not exit 0.
#
# Workflow:
#   1. tools/smoke.sh -c -l        # clear, launch, block until you quit the game
#   2. tools/smoke.sh              # verdict
#
# Exit codes: 0 = no unwaived errors, 1 = errors found, 2 = cannot evaluate
# (no completed session, no log, stale log, launch failed).
#
# Options:
#   -c, --clear             truncate error.log and forget any recorded session
#   -l, --launch            launch hoi4 -debug and wait for it to exit
#   -M, --manual            record a manual session (Flatpak: start through Steam)
#   -g, --game-dir DIR      HOI4 install dir (default: detect Steam / Flatpak / macOS)
#       --runtime KIND     native or flatpak (default: detect)
#   -u, --user-dir DIR      HOI4 user data dir (default: paired with the install dir)
#   -i, --ignore FILE       waiver file (default: tools/smoke-ignore.txt)
#   -m, --max N             how many error lines to print (default 25)

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
. "$SCRIPT_DIR/_lib.sh"

CLEAR=0
LAUNCH=0
MANUAL=0
MAX=25
GAME_DIR=""
USER_DIR=""
IGNORE=""
RUNTIME=auto

# Message text that indicates a real engine problem. Deliberately narrow, but it has to
# cover the diagnostics this build actually emits: bad descriptors, unknown
# trigger/effect, invalid scope, duplicate ids, unreadable files.
SEVERITY='\[(ERROR|error)\]|[[:space:]](Error|ERROR):|(^|[[:space:]])Error:'
SEVERITY="$SEVERITY|unknown (trigger|effect|command|modifier|token|definition)"
SEVERITY="$SEVERITY|could not (find|load|parse|open)|failed to (load|parse|open|create id)"
SEVERITY="$SEVERITY|invalid (supported_version|scope)"
SEVERITY="$SEVERITY|duplicate (id|identifier|definition|token|key|name)"

while [ $# -gt 0 ]; do
    case "$1" in
        -c|--clear)     CLEAR=1 ;;
        -l|--launch)    LAUNCH=1 ;;
        -M|--manual)    MANUAL=1 ;;
        -g|--game-dir)  shift; GAME_DIR="${1:-}" ;;
        --runtime)      shift; RUNTIME="${1:-}" ;;
        -u|--user-dir)  shift; USER_DIR="${1:-}" ;;
        -i|--ignore)    shift; IGNORE="${1:-}" ;;
        -m|--max)       shift; MAX="${1:-25}" ;;
        -h|--help)      sed -n '2,29p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)              printf 'unknown argument: %s\n' "$1" >&2; exit 2 ;;
    esac
    shift
done

[ -n "$IGNORE" ] || IGNORE="$SCRIPT_DIR/smoke-ignore.txt"

case "$RUNTIME" in
    auto|native|flatpak) ;;
    *) printf 'error: --runtime must be native or flatpak\n' >&2; exit 2 ;;
esac

if [ -z "$GAME_DIR" ]; then
    GAME_DIR=$(pdx_find_game "$RUNTIME") || GAME_DIR=''
elif [ "$RUNTIME" = auto ] && [ "$(pdx_install_kind "$GAME_DIR")" = native ] && pdx_has_flatpak_steam; then
    printf 'error: select --runtime native or --runtime flatpak with --game-dir when Flatpak Steam is present\n' >&2
    exit 2
fi

if [ "$RUNTIME" = auto ]; then
    RUNTIME=$(pdx_default_runtime "$GAME_DIR")
fi
[ -n "$USER_DIR" ] || USER_DIR=$(pdx_user_dir_for_runtime "$RUNTIME")

LOG_DIR="$USER_DIR/logs"
LOG="$LOG_DIR/error.log"
SESSION="$LOG_DIR/.smoke-session"
START_MARKER="$LOG_DIR/.smoke-start"

start_session() {
    mkdir -p "$LOG_DIR"
    printf 'started=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" > "$SESSION"
    touch "$START_MARKER"
}

if [ "$CLEAR" -eq 1 ]; then
    mkdir -p "$LOG_DIR"
    : > "$LOG"
    rm -f "$SESSION" "$START_MARKER"
    printf 'cleared  %s\n' "$LOG"
fi

if [ "$MANUAL" -eq 1 ]; then
    start_session
    printf 'manual=1\n' >> "$SESSION"
    printf 'recorded a manual session in %s\n\n' "$SESSION"
    printf 'Start HOI4 through Steam (do not run the binary directly), load the mod,\n'
    printf 'quit through the main menu, then run the check with the same path and runtime options.\n'
    exit 0
fi

if [ "$LAUNCH" -eq 1 ]; then
    if [ "$RUNTIME" = flatpak ] || { [ -n "$GAME_DIR" ] && [ "$(pdx_install_kind "$GAME_DIR")" = flatpak ]; }; then
        printf 'error: use --runtime flatpak -M and start the game through Steam\n' >&2
        exit 2
    fi
    if [ -z "$GAME_DIR" ]; then
        printf 'error: HOI4 install not found - pass --game-dir\n' >&2
        exit 2
    fi
    if ! BIN=$(pdx_binary "$GAME_DIR"); then
        printf 'error: no hoi4 binary under %s\n' "$GAME_DIR" >&2
        exit 2
    fi

    start_session
    printf 'launching %s -debug\n' "$BIN"
    printf 'the check waits for the game to exit; quit through the main menu when done\n'
    "$BIN" -debug >/dev/null 2>&1 &
    pid=$!
    printf 'pid=%s\n' "$pid" >> "$SESSION"

    set +e
    wait "$pid"
    code=$?
    set -e

    printf 'exit_code=%s\nfinished=%s\n' "$code" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> "$SESSION"
    if [ "$code" -ne 0 ]; then
        printf 'error: the game exited with code %s - this run cannot be graded\n' "$code" >&2
        exit 2
    fi
    printf 'session finished with exit code 0\n'
    exit 0
fi

if [ ! -f "$SESSION" ]; then
    printf 'no recorded session at %s\n' "$SESSION" >&2
    printf 'run: %s -c -l\n' "$0" >&2
    exit 2
fi

if grep -q '^manual=1$' "$SESSION" 2>/dev/null; then
    SESSION_KIND="manual (exit code unavailable)"
elif grep -q '^exit_code=0$' "$SESSION" 2>/dev/null; then
    SESSION_KIND="launched, exited 0"
else
    printf 'error: the recorded session did not finish cleanly: %s\n' \
        "$(tr '\n' ' ' < "$SESSION")" >&2
    exit 2
fi

if [ ! -f "$LOG" ]; then
    printf 'no log at %s\n' "$LOG" >&2
    exit 2
fi

if [ ! -f "$START_MARKER" ] || [ -z "$(find "$LOG" -newer "$START_MARKER" 2>/dev/null)" ]; then
    printf 'error: error.log was not updated during the recorded session\n' >&2
    exit 2
fi

# An empty log is never a pass: either the game never wrote it, or the launch died.
if [ ! -s "$LOG" ]; then
    printf 'error: error.log is empty - the game has not written it\n' >&2
    exit 2
fi

TOTAL=$(wc -l < "$LOG" | tr -d ' ')
TMP=$(mktemp 2>/dev/null || printf '/tmp/vlc-smoke.%s' "$$")
trap 'rm -f "$TMP" "$TMP.keep" "$TMP.ignore"' EXIT

grep -Ein "$SEVERITY" "$LOG" > "$TMP" 2>/dev/null || true
MATCHED=$(wc -l < "$TMP" | tr -d ' ')

: > "$TMP.ignore"
if [ -f "$IGNORE" ]; then
    grep -Ev '^[[:space:]]*(#|$)' "$IGNORE" > "$TMP.ignore" 2>/dev/null || true
fi

: > "$TMP.keep"
WAIVED=0
while IFS= read -r line; do
    if [ -s "$TMP.ignore" ] && printf '%s\n' "$line" | grep -Eqf "$TMP.ignore"; then
        WAIVED=$((WAIVED + 1))
    else
        printf '%s\n' "$line" >> "$TMP.keep"
    fi
done < "$TMP"

FAILS=$(wc -l < "$TMP.keep" | tr -d ' ')

printf '\nsession: %s\n' "$SESSION_KIND"
printf 'error.log: %s lines, %s matching engine-error patterns, %s waived\n' "$TOTAL" "$MATCHED" "$WAIVED"

if [ "$FAILS" -gt 0 ]; then
    printf '\n'
    head -n "$MAX" "$TMP.keep"
    if [ "$FAILS" -gt "$MAX" ]; then
        printf '... and %s more\n' "$((FAILS - MAX))"
    fi
    printf '\nFAIL\n' >&2
    exit 1
fi

printf 'PASS - no unwaived engine errors\n'
exit 0
