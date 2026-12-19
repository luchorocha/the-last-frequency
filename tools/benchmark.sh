#!/usr/bin/env bash
# Release comparison: repeat identical captures, keeping live weather separate.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
godot=${GODOT:-godot}
if [[ ${1:-} == --help ]]; then
    echo 'Usage: tools/benchmark.sh [output directory]'
    echo 'Runs three fixed-weather comparisons (600 frames/pose) and one live storm.'
    exit 0
fi
if (( $# > 1 )); then
    echo 'Usage: tools/benchmark.sh [output directory]' >&2
    exit 2
fi
reports=${1:-$(mktemp -d "${TMPDIR:-/tmp}/tlf-reports.XXXXXXXX")}
mkdir -p "$reports"
reports=$(cd "$reports" && pwd)
echo "Benchmark reports: $reports"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/tlf-benchmark.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
export XDG_DATA_HOME="$scratch"

for run in fixed-1 fixed-2 fixed-3 live; do
    args=()
    if [[ $run == live ]]; then args+=(--live-storm); fi
    echo "Measuring $run"
    "$godot" --path "$root" -s res://tools/benchmark_perf.gd -- \
        --size=1280x720 --presets=low,medium,high --warmup=30 --samples=600 \
        --seed=317 --out="$reports/$run.json" "${args[@]}" 2>&1 | tee "$reports/$run.log"
    if [[ ! -s $reports/$run.json ]] || grep -q 'ERROR:' "$reports/$run.log" ||
        ! grep -Fq '[benchmark] report ->' "$reports/$run.log"; then
        echo "Benchmark failed. See $reports/$run.log" >&2
        exit 1
    fi
done
