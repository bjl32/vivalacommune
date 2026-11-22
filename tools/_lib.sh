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

# Flatpak Steam maps HOME into ~/.var/app/com.valvesoftware.Steam, so a HOI4 run
# from the Flatpak build writes its logs there, not into the host ~/.local/share.
pdx_flatpak_user_dir() {
    printf '%s\n' "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Paradox Interactive/Hearts of Iron IV"
}

# Find the HOI4 install folder. Prints the path and returns 0 when found.
pdx_find_game() {
    for candidate in \
        "$HOME/.steam/steam/steamapps/common/Hearts of Iron IV" \
        "$HOME/.steam/root/steamapps/common/Hearts of Iron IV" \
        "$HOME/.local/share/Steam/steamapps/common/Hearts of Iron IV" \
        "$HOME/.var/app/com.valvesoftware.Steam/data/Steam/steamapps/common/Hearts of Iron IV" \
        "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/Hearts of Iron IV" \
        "$HOME/Library/Application Support/Steam/steamapps/common/Hearts of Iron IV"
    do
        if [ -x "$candidate/hoi4" ] || [ -x "$candidate/hoi4.app/Contents/MacOS/hoi4" ]; then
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

# User-data folder that belongs to the given install folder.
pdx_user_dir_for_game() {
    case "$1" in
        *".var/app/com.valvesoftware.Steam"*) pdx_flatpak_user_dir ;;
        *)                                    pdx_default_user_dir ;;
    esac
}

# "flatpak" when the install lives inside the Flatpak sandbox, else "direct".
# A Flatpak binary must not be launched from the host: it would run outside the
# sandbox and write its log somewhere other than the folder we are watching.
pdx_install_kind() {
    case "$1" in
        *".var/app/com.valvesoftware.Steam"*) printf 'flatpak\n' ;;
        *)                                    printf 'direct\n' ;;
    esac
}

# Best guess at the user-data folder: pair it with a detected install when possible.
pdx_resolve_user_dir() {
    if game=$(pdx_find_game); then
        pdx_user_dir_for_game "$game"
    else
        pdx_default_user_dir
    fi
}
