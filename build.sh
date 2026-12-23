#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'HELP'
Usage: ./build.sh (--windows | --linux | --android | --all) ... [--debug]

Combine platform flags to export any subset. Release builds go to dist/
and debug builds to dist/debug/. Set GODOT to override the Godot executable.
If Godot's signing settings are missing, Android releases can use the
existing android/release.keystore and prompt for its password.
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

prepare_android_signing() {
    # Leave configured exports to Godot. A fresh .godot/ loses the signing
    # settings even when the project still has its original upload key.
    if [[ -e "$root/.godot/export_credentials.cfg" || ! -f "$root/android/release.keystore" ||
          -n ${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-} ]]; then
        return
    fi
    # Only the named, signed APK preset needs a key.
    awk '/^\[preset\.[0-9]+\]$/ { android = 0 }
         /^name="Android"$/ { android = 1 }
         android && /^package\/signed=true$/ { signed = 1 }
         END { exit !signed }' "$root/export_presets.cfg" || return 0

    export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$root/android/release.keystore"
    export GODOT_ANDROID_KEYSTORE_RELEASE_USER="${GODOT_ANDROID_KEYSTORE_RELEASE_USER:-upload}"
    # Test for a value without expanding the password into a shell trace.
    if [[ -t 0 && -z ${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:+set} ]]; then
        local prompt="Password for android/release.keystore ($GODOT_ANDROID_KEYSTORE_RELEASE_USER): "
        IFS= read -rs -p "$prompt" GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD || return 1
        echo >&2
    fi
    if [[ -z ${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:+set} ]]; then
        echo "Missing Android release password. Run ./build.sh --android in a terminal," >&2
        echo "configure Release in Godot, or set GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD." >&2
        return 1
    fi
    export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
}

if $windows; then
    build "Windows Desktop" exe
fi
if $linux; then
    build Linux x86_64
fi
if $android; then
    if [[ $mode == release ]]; then
        prepare_android_signing
    fi
    options=()
    if [[ ! -d "$root/android/build" ]]; then
        options+=(--install-android-build-template)
    fi
    build Android apk "${options[@]}"
fi
