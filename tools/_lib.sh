#!/usr/bin/env sh
# Shared HOI4 path detection for tools/*.sh. Sourced, never executed directly.
#
# The point is to pair the user-data folder with the *same* installation we would
# launch: a Flatpak Steam install keeps both its game and its Paradox data inside
# the sandbox (~/.var/app/...), and macOS keeps the user data in ~/Documents.

pdx_os() {
    uname -s 2>/dev/null || printf 'unknown\n'
}

# Default Paradox user-data folder for this OS.
pdx_default_user_dir() {
    if [ "$(pdx_os)" = "Darwin" ]; then
        printf '%s\n' "$HOME/Documents/Paradox Interactive/Hearts of Iron IV"
    elif [ -n "${XDG_DATA_HOME:-}" ]; then
        printf '%s\n' "$XDG_DATA_HOME/Paradox Interactive/Hearts of Iron IV"
    else
        printf '%s\n' "$HOME/.local/share/Paradox Interactive/Hearts of Iron IV"
    fi
}

pdx_has_flatpak_steam() {
    [ -d "$HOME/.var/app/com.valvesoftware.Steam" ] ||
        flatpak info com.valvesoftware.Steam >/dev/null 2>&1
}

# Find the HOI4 install folder. Prints the path and returns 0 when found.
pdx_find_game() {
    for candidate in \
        "$HOME/.steam/steam/steamapps/common/Hearts of Iron IV" \
        "$HOME/.steam/root/steamapps/common/Hearts of Iron IV" \
        "$HOME/Games/steam/steamapps/common/Hearts of Iron IV" \
        "$HOME/.local/share/Steam/steamapps/common/Hearts of Iron IV" \
        "$HOME/.var/app/com.valvesoftware.Steam/data/Steam/steamapps/common/Hearts of Iron IV" \
        "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/Hearts of Iron IV" \
        "$HOME/Library/Application Support/Steam/steamapps/common/Hearts of Iron IV"
    do
        if pdx_binary "$candidate" >/dev/null &&
            { [ "${1:-auto}" = auto ] || [ "$(pdx_install_kind "$candidate")" = "$1" ]; }; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    return 1
}

# Path of the game binary inside an install folder (Linux vs macOS bundle layout).
pdx_binary() {
    if [ -x "$1/hoi4" ]; then
        printf '%s\n' "$1/hoi4"
    elif [ -x "$1/hoi4.app/Contents/MacOS/hoi4" ]; then
        printf '%s\n' "$1/hoi4.app/Contents/MacOS/hoi4"
    else
        return 1
    fi
}

pdx_install_kind() {
    physical=$(CDPATH= cd -- "$1" 2>/dev/null && pwd -P) || physical=''
    case "$1/:$physical/" in
        */.var/app/com.valvesoftware.Steam/*) printf 'flatpak\n' ;;
        *) printf 'native\n' ;;
    esac
}

pdx_default_runtime() {
    if [ -n "$1" ]; then
        pdx_install_kind "$1"
    elif pdx_has_flatpak_steam; then
        printf 'flatpak\n'
    else
        printf 'native\n'
    fi
}

pdx_user_dir_for_runtime() {
    if [ "$1" = flatpak ]; then
        printf '%s\n' "$HOME/.var/app/com.valvesoftware.Steam/data/Paradox Interactive/Hearts of Iron IV"
    else
        pdx_default_user_dir
    fi
}
