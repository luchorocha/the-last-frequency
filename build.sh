#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'HELP'
Usage: ./build.sh (--windows | --linux | --android | --all) ... [--debug]

Combine platform flags to export any subset. Release builds go to dist/
and debug builds to dist/debug/. Set GODOT to override the Godot executable.
HELP
}

windows=false
linux=false
android=false
mode=release
for flag in "$@"; do
    case "$flag" in
        --windows) windows=true ;;
        --linux) linux=true ;;
        --android) android=true ;;
        --all) windows=true; linux=true; android=true ;;
        --debug) mode=debug ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown flag: $flag" >&2; usage >&2; exit 2 ;;
    esac
done

if ! ($windows || $linux || $android); then
    usage >&2
    exit 2
fi

godot=${GODOT:-godot}
if ! command -v "$godot" >/dev/null; then
    echo "Cannot find $godot. Set GODOT to the Godot editor executable." >&2
    exit 1
fi

root=$(cd "$(dirname "$0")" && pwd)
out="$root/dist"
if [[ $mode == debug ]]; then
    out="$out/debug"
fi
mkdir -p "$out"
if [[ ! -e "$root/export_presets.cfg" ]]; then
    cp "$root/tools/export_presets.cfg.example" "$root/export_presets.cfg"
fi

"$godot" --headless --path "$root" --import

build() {
    local preset=$1 target="$out/the-last-frequency.$2"
    shift 2
    echo "Building $preset ($mode)"
    "$godot" --headless --path "$root" "$@" "--export-$mode" "$preset" "$target"
    echo "Built $target"
}

if $windows; then
    build "Windows Desktop" exe
fi
if $linux; then
    build Linux x86_64
fi
if $android; then
    options=()
    if [[ ! -d "$root/android/build" ]]; then
        options+=(--install-android-build-template)
    fi
    build Android apk "${options[@]}"
fi
