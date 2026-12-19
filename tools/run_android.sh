#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
adb=${ADB:-adb}

if ! command -v "$adb" >/dev/null; then
    echo "Cannot find $adb. Set ADB to the Android Debug Bridge executable." >&2
    exit 1
fi

mapfile -t devices < <("$adb" devices | awk 'NR > 1 && $2 == "device" { print $1 }')
if (( ${#devices[@]} == 0 )); then
    echo "No authorized Android devices found. Connect a device and enable USB debugging." >&2
    exit 1
fi

serial=${ANDROID_SERIAL:-}
if [[ -n $serial ]]; then
    found=false
    for device in "${devices[@]}"; do
        if [[ $device == "$serial" ]]; then
            found=true
            break
        fi
    done
    if ! $found; then
        echo "ANDROID_SERIAL '$serial' is not an authorized connected device." >&2
        exit 1
    fi
elif (( ${#devices[@]} == 1 )); then
    serial=${devices[0]}
else
    printf 'Multiple Android devices found: %s\n' "${devices[*]}" >&2
    echo "Set ANDROID_SERIAL to the device serial to use." >&2
    exit 1
fi

"$root/build.sh" --android --debug

apk="$root/dist/debug/the-last-frequency.apk"
if [[ ! -s $apk ]]; then
    echo "Android export did not produce $apk." >&2
    exit 1
fi

package_id=$(awk '
    /^\[preset\.[0-9]+\]$/ { in_android = 0 }
    /^name="Android"$/ { in_android = 1; next }
    in_android && /^package\/unique_name=/ {
        sub(/^[^=]*="/, "")
        sub(/".*$/, "")
        print
        exit
    }
' "$root/export_presets.cfg")
if [[ -z $package_id ]]; then
    echo "Could not read package/unique_name from the Android export preset." >&2
    exit 1
fi

echo "Installing $apk on $serial"
"$adb" -s "$serial" install -r "$apk"
echo "Launching $package_id on $serial"
"$adb" -s "$serial" shell monkey -p "$package_id" -c android.intent.category.LAUNCHER 1
