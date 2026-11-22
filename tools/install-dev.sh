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
#   tools/install-dev.sh --runtime flatpak  # use Flatpak Steam's XDG data folder
#
# The user-data folder is paired with the detected install: Flatpak Steam keeps both
# inside ~/.var/app/com.valvesoftware.Steam, macOS keeps the data in ~/Documents.
# Override with --user-dir when the detection guesses wrong.

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
. "$SCRIPT_DIR/_lib.sh"

REMOVE=0
REPO=""
USER_DIR=""
RUNTIME=auto

usage() {
    sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
    case "$1" in
        -r|--remove)   REMOVE=1 ;;
        --repo)        shift; REPO="${1:-}" ;;
        --user-dir)    shift; USER_DIR="${1:-}" ;;
        --runtime)     shift; RUNTIME="${1:-}" ;;
        -h|--help)     usage; exit 0 ;;
        *)             printf 'unknown argument: %s\n\n' "$1" >&2; usage; exit 2 ;;
    esac
    shift
done

case "$RUNTIME" in
    auto|native|flatpak) ;;
    *) printf 'error: --runtime must be native or flatpak\n' >&2; exit 2 ;;
esac

[ -n "$REPO" ] || REPO=$(dirname -- "$SCRIPT_DIR")

# The launcher resolves "path" in its own context, so a relative checkout path points
# at the wrong place (or nowhere). Always store an absolute path.
if [ ! -d "$REPO" ]; then
    printf 'error: %s is not a directory\n' "$REPO" >&2
    exit 1
fi
REPO=$(CDPATH= cd -- "$REPO" && pwd -P)

if [ -z "$USER_DIR" ]; then
    if [ "$RUNTIME" = auto ]; then
        GAME_DIR=$(pdx_find_game) || GAME_DIR=''
        RUNTIME=$(pdx_default_runtime "$GAME_DIR")
    fi
    USER_DIR=$(pdx_user_dir_for_runtime "$RUNTIME")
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
    printf 'error: %s has no descriptor.mod - pass --repo <path>\n' "$REPO" >&2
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
printf 'Then run: bash tools/smoke.sh -c -l\n'
