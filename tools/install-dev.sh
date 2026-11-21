#!/usr/bin/env sh
# Register this working copy as a HOI4 mod (Linux / macOS dev install).
#
# Writes "<user data>/mod/vivalacommune.mod" pointing at this repository, so the
# launcher picks the mod up without copying files around. Re-run it if the repo moves.
#
# Usage:
#   tools/install-dev.sh                 # install
#   tools/install-dev.sh --remove        # uninstall
#   tools/install-dev.sh --user-dir DIR  # non-standard HOI4 user data folder
#   tools/install-dev.sh --repo DIR      # point at another checkout
#
# The HOI4 user data folder is $XDG_DATA_HOME/Paradox Interactive/Hearts of Iron IV,
# falling back to ~/.local/share/Paradox Interactive/Hearts of Iron IV.

set -eu

REMOVE=0
REPO=""
USER_DIR=""

usage() {
    sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
    case "$1" in
        -r|--remove)   REMOVE=1 ;;
        --repo)        shift; REPO="${1:-}" ;;
        --user-dir)    shift; USER_DIR="${1:-}" ;;
        -h|--help)     usage; exit 0 ;;
        *)             printf 'unknown argument: %s\n\n' "$1" >&2; usage; exit 2 ;;
    esac
    shift
done

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
[ -n "$REPO" ] || REPO=$(dirname -- "$SCRIPT_DIR")

if [ -z "$USER_DIR" ]; then
    if [ -n "${XDG_DATA_HOME:-}" ]; then
        USER_DIR="$XDG_DATA_HOME/Paradox Interactive/Hearts of Iron IV"
    else
        USER_DIR="$HOME/.local/share/Paradox Interactive/Hearts of Iron IV"
    fi
fi

MOD_DIR="$USER_DIR/mod"
MOD_FILE="$MOD_DIR/vivalacommune.mod"

if [ "$REMOVE" -eq 1 ]; then
    if [ -f "$MOD_FILE" ]; then
        rm -f "$MOD_FILE"
        printf 'removed %s\n' "$MOD_FILE"
    else
        printf 'nothing to remove (%s does not exist)\n' "$MOD_FILE"
    fi
    exit 0
fi

if [ ! -f "$REPO/descriptor.mod" ]; then
    printf "error: %s has no descriptor.mod - pass --repo <path>\n" "$REPO" >&2
    exit 1
fi

mkdir -p "$MOD_DIR"

cat > "$MOD_FILE" <<EOF
name="Viva la Commune (dev)"
path="$REPO"
supported_version="1.20.*"
EOF

printf 'wrote    %s\n' "$MOD_FILE"
printf 'path     %s\n\n' "$REPO"
printf 'Next: start HOI4 -> launcher -> Mods -> enable "Viva la Commune (dev)" -> Play.\n'
printf 'Then run: bash tools/smoke.sh\n'
