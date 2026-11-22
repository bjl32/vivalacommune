#!/usr/bin/env sh
# Smoke test: does the mod load without engine errors? (Linux / macOS)
#
# HOI4's error.log has no severity prefix - a line looks like
#   [22:29:03][no_game_date]: Could not load sound file '...'
# so matching a literal "[ERROR]" catches nothing. This script classifies lines by
# their message text instead, and lets known-unrelated noise be waived explicitly in
# tools/smoke-ignore.txt (one extended regex per line, "#" for comments).
#
# Workflow:
#   1. tools/smoke.sh -c -l        # clear the log, launch hoi4 -debug, verify it stayed up
#   2. (get to the main menu, or load 1936, then quit the game)
#   3. tools/smoke.sh              # read the verdict
#
# Exit codes: 0 = no unwaived errors, 1 = errors found, 2 = cannot evaluate (no log,
# stale log, launch failed).
#
# Options:
#   -c, --clear             truncate error.log and write a session marker
#   -l, --launch            start "hoi4 -debug" and verify it is still running
#   -w, --wait N            seconds to wait before the liveness check (default 5)
#   -g, --game-dir DIR      HOI4 install dir (default: detect Steam / Flatpak / macOS)
#   -u, --user-dir DIR      HOI4 user data dir (default: paired with the install dir)
#   -i, --ignore FILE       waiver file (default: tools/smoke-ignore.txt)
#   -m, --max N             how many error lines to print (default 25)

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
. "$SCRIPT_DIR/_lib.sh"

CLEAR=0
LAUNCH=0
MAX=25
WAIT=5
GAME_DIR=""
USER_DIR=""
IGNORE=""

# Message text that indicates a real engine problem. Deliberately narrow: it must
# catch our own mistakes (bad descriptor, unknown trigger/effect, unreadable file)
# without flagging every benign diagnostic.
SEVERITY='\[(ERROR|error)\]|[[:space:]](Error|ERROR):|(^|[[:space:]])Error:'
SEVERITY="$SEVERITY|unknown (trigger|effect|command|modifier|token|definition)"
SEVERITY="$SEVERITY|could not (find|load|parse|open)|failed to (load|parse|open)"
SEVERITY="$SEVERITY|invalid supported_version"

while [ $# -gt 0 ]; do
    case "$1" in
        -c|--clear)     CLEAR=1 ;;
        -l|--launch)    LAUNCH=1 ;;
        -w|--wait)      shift; WAIT="${1:-5}" ;;
        -g|--game-dir)  shift; GAME_DIR="${1:-}" ;;
        -u|--user-dir)  shift; USER_DIR="${1:-}" ;;
        -i|--ignore)    shift; IGNORE="${1:-}" ;;
        -m|--max)       shift; MAX="${1:-25}" ;;
        -h|--help)      sed -n '2,26p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)              printf 'unknown argument: %s\n' "$1" >&2; exit 2 ;;
    esac
    shift
done

[ -n "$IGNORE" ] || IGNORE="$SCRIPT_DIR/smoke-ignore.txt"

if [ -z "$GAME_DIR" ]; then
    if GAME_DIR=$(pdx_find_game); then :; else GAME_DIR=""; fi
fi

if [ -z "$USER_DIR" ]; then
    if [ -n "$GAME_DIR" ]; then
        USER_DIR=$(pdx_user_dir_for_game "$GAME_DIR")
    else
        USER_DIR=$(pdx_default_user_dir)
    fi
fi

LOG_DIR="$USER_DIR/logs"
LOG="$LOG_DIR/error.log"
MARKER="$LOG_DIR/.smoke-session"

if [ "$CLEAR" -eq 1 ]; then
    mkdir -p "$LOG_DIR"
    : > "$LOG"
    date > "$MARKER"
    printf 'cleared  %s\n' "$LOG"
fi

if [ "$LAUNCH" -eq 1 ]; then
    if [ -z "$GAME_DIR" ]; then
        printf 'error: HOI4 install not found - pass --game-dir\n' >&2
        exit 2
    fi
    if ! BIN=$(pdx_binary "$GAME_DIR"); then
        printf 'error: no hoi4 binary under %s\n' "$GAME_DIR" >&2
        exit 2
    fi
    printf 'launching %s -debug\n' "$BIN"
    "$BIN" -debug >/dev/null 2>&1 &
    pid=$!
    sleep "$WAIT"
    if ! kill -0 "$pid" 2>/dev/null; then
        printf 'error: the game exited within %ss - launch failed, log not trustworthy\n' "$WAIT" >&2
        exit 2
    fi
    printf 'running (pid %s) after %ss\n' "$pid" "$WAIT"
    exit 0
fi

if [ ! -f "$LOG" ]; then
    printf 'no log at %s\n' "$LOG" >&2
    printf 'run: tools/smoke.sh -c -l   then come back and run tools/smoke.sh\n' >&2
    exit 2
fi

# An empty log is never a pass: either the game never wrote it, or the launch died.
if [ ! -s "$LOG" ]; then
    printf 'error: error.log is empty - the game has not written it (or a launch died)\n' >&2
    printf 'run: tools/smoke.sh -c -l\n' >&2
    exit 2
fi

# A cleared session must also have a newer file: otherwise a stale log from a previous
# run would look like a fresh pass.
if [ -f "$MARKER" ]; then
    if [ -z "$(find "$LOG" -newer "$MARKER" 2>/dev/null)" ]; then
        printf 'error: error.log was not rewritten after the last --clear\n' >&2
        exit 2
    fi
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

printf '\nerror.log: %s lines, %s matching engine-error patterns, %s waived\n' "$TOTAL" "$MATCHED" "$WAIVED"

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
