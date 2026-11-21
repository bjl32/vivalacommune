#!/usr/bin/env sh
# Smoke test: does the mod load without [ERROR] lines in error.log? (Linux / macOS)
#
# Workflow:
#   1. tools/smoke.sh -c -l        # clear the log, launch hoi4 -debug
#   2. (get to the main menu, or load 1936, then quit the game)
#   3. tools/smoke.sh              # read the verdict
#
# Exit codes: 0 = no [ERROR] lines, 1 = [ERROR] lines found, 2 = no log file.
#
# Options:
#   -c, --clear             truncate error.log first
#   -l, --launch            start "hoi4 -debug" (does not wait for it to exit)
#   -g, --game-dir DIR      HOI4 install dir (default: detect a Steam library)
#   -u, --user-dir DIR      HOI4 user data dir (default: XDG data dir)
#   -m, --max N             how many error lines to print (default 25)

set -eu

CLEAR=0
LAUNCH=0
MAX=25
GAME_DIR=""
USER_DIR=""

while [ $# -gt 0 ]; do
    case "$1" in
        -c|--clear)     CLEAR=1 ;;
        -l|--launch)    LAUNCH=1 ;;
        -m|--max)       shift; MAX="${1:-25}" ;;
        -g|--game-dir)  shift; GAME_DIR="${1:-}" ;;
        -u|--user-dir)  shift; USER_DIR="${1:-}" ;;
        -h|--help)      sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)              printf 'unknown argument: %s\n' "$1" >&2; exit 2 ;;
    esac
    shift
done

if [ -z "$USER_DIR" ]; then
    if [ -n "${XDG_DATA_HOME:-}" ]; then
        USER_DIR="$XDG_DATA_HOME/Paradox Interactive/Hearts of Iron IV"
    else
        USER_DIR="$HOME/.local/share/Paradox Interactive/Hearts of Iron IV"
    fi
fi

LOG_DIR="$USER_DIR/logs"
LOG="$LOG_DIR/error.log"

if [ "$CLEAR" -eq 1 ]; then
    mkdir -p "$LOG_DIR"
    : > "$LOG"
    printf 'cleared  %s\n' "$LOG"
fi

if [ "$LAUNCH" -eq 1 ]; then
    if [ -z "$GAME_DIR" ]; then
        for candidate in \
            "$HOME/.steam/steam/steamapps/common/Hearts of Iron IV" \
            "$HOME/.steam/root/steamapps/common/Hearts of Iron IV" \
            "$HOME/.local/share/Steam/steamapps/common/Hearts of Iron IV" \
            "$HOME/.var/app/com.valvesoftware.Steam/data/Steam/steamapps/common/Hearts of Iron IV"
        do
            if [ -x "$candidate/hoi4" ]; then GAME_DIR="$candidate"; break; fi
        done
    fi
    if [ -z "$GAME_DIR" ] || [ ! -x "$GAME_DIR/hoi4" ]; then
        printf 'error: hoi4 binary not found - pass --game-dir\n' >&2
        exit 2
    fi
    printf 'launching %s -debug\n' "$GAME_DIR/hoi4"
    "$GAME_DIR/hoi4" -debug >/dev/null 2>&1 &
    exit 0
fi

if [ ! -f "$LOG" ]; then
    printf 'no log at %s\n' "$LOG" >&2
    printf 'run: tools/smoke.sh -c -l   then come back and run tools/smoke.sh\n' >&2
    exit 2
fi

TOTAL=$(wc -l < "$LOG" | tr -d ' ')
ERRORS=$(grep -c '\[ERROR\]' "$LOG" 2>/dev/null || true)
[ -n "$ERRORS" ] || ERRORS=0

printf '\nerror.log: %s lines, %s [ERROR]\n' "$TOTAL" "$ERRORS"

if [ "$ERRORS" -gt 0 ]; then
    printf '\n'
    grep '\[ERROR\]' "$LOG" | head -n "$MAX"
    if [ "$ERRORS" -gt "$MAX" ]; then
        printf '... and %s more\n' "$((ERRORS - MAX))"
    fi
    printf '\nFAIL\n' >&2
    exit 1
fi

printf 'PASS - no [ERROR] lines\n'
exit 0
