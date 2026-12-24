#!/usr/bin/env bash
# Run from any directory. Pass short suite names to select a subset.
set -euo pipefail

suites=(arrival storm house chapter_one notes inspection ux_regressions mobile_controls reveal graphics phase1 radio radio_audio route benchmark foundation intro_voice)
if [[ ${1:-} == -h || ${1:-} == --help ]]; then
    echo "Usage: tools/test.sh [suite ...]"
    echo "Suites: ${suites[*]}"
    echo "Set GODOT for a custom editor and TEST_LOG_DIR for persistent logs."
    exit 0
fi
if (( $# == 0 )); then
    set -- "${suites[@]}"
fi
for suite in "$@"; do
    if [[ -z $suite || $suite == *[!a-z0-9_]* || " ${suites[*]} " != *" $suite "* ]]; then
        echo "Unknown test suite '$suite'. Choose from: ${suites[*]}" >&2
        exit 2
    fi
done

root=$(cd "$(dirname "$0")/.." && pwd)
godot=${GODOT:-godot}
for executable in "$godot" timeout; do
    if ! command -v "$executable" >/dev/null; then
        echo "Cannot find $executable on PATH." >&2
        exit 2
    fi
done
logs=${TEST_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/tlf-logs.XXXXXXXX")}
mkdir -p "$logs"
echo "Test logs: $logs"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/tlf-tests.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
export XDG_DATA_HOME="$scratch/data" XDG_CONFIG_HOME="$scratch/config" XDG_CACHE_HOME="$scratch/cache"
export TMPDIR="$scratch"
export HOME="$scratch/home"
mkdir -p "$HOME"

run_check() {
    local name=$1 seconds=$2 status=0
    shift 2
    local log="$logs/$name.log"
    echo "Running $name"
    timeout --kill-after=5 "$seconds" "$godot" --headless --path "$root" "$@" >"$log" 2>&1 || status=$?
    # Godot can return zero on a script error or quit before a suite finishes.
    if (( status != 0 )) || grep -q 'ERROR:' "$log" ||
        { [[ $name != import ]] && ! grep -Eq '^\[[a-z0-9-]+\] (RESULT: )?PASS( |$)' "$log"; }; then
        tail -100 "$log" >&2
        echo "Failed $name (Godot status $status). See $log" >&2
        return 1
    fi
    echo "Passed $name"
}

run_check import 300 --import
for suite in "$@"; do
    timing=(--fixed-fps 60)
    # Follow the actual audio clock when checking timed dialogue.
    if [[ $suite == intro_voice || $suite == radio_audio ]]; then timing=(); fi
    limit=60
    if [[ $suite == route || $suite == radio_audio ]]; then limit=180; fi
    run_check "$suite" "$limit" "${timing[@]}" -s "res://tests/${suite}_check.gd"
done
