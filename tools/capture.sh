#!/usr/bin/env bash
# Capture both flashlight states, with and without power, indoors and outside.
set -euo pipefail

if [[ ${1:-} == --help ]] || (( $# > 1 )); then
    echo 'Usage: tools/capture.sh [output directory]'
    if (( $# > 1 )); then exit 2; fi
    exit 0
fi

root=$(cd "$(dirname "$0")/.." && pwd)
output=${1:-$(mktemp -d "${TMPDIR:-/tmp}/tlf-views.XXXXXXXX")}
mkdir -p "$output"
output=$(cd "$output" && pwd)
echo "Capture directory: $output"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/tlf-capture.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
export XDG_DATA_HOME="$scratch"

capture() {
    local name=$1
    shift
    "${GODOT:-godot}" --path "$root" --fixed-fps 60 -s res://tools/capture_graphics.gd -- \
        --out="$output/$name" "$@" 2>&1 | tee "$output/$name.log"
    if grep -q 'ERROR:' "$output/$name.log" || ! grep -Fq '[capture] done ->' "$output/$name.log"; then
        echo "Capture failed. See $output/$name.log" >&2
        exit 1
    fi
}

capture main-dark
capture main-powered --powered
capture yard-dark --arrival
capture yard-powered --arrival --powered
