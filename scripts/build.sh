#!/bin/sh
# Builds the face for a watch (fr165, or fr165m for the Music) as
# bin/DialFace-<device>.prg, to copy into the watch's GARMIN/APPS folder.
set -eu
cd "$(dirname "$0")/.."
device=${1:-fr165}
. scripts/sdk.sh
scripts/key.sh
mkdir -p bin
monkeyc -f monkey.jungle -d "$device" -y developer_key.der -r -w -o "bin/DialFace-$device.prg"
echo "Built bin/DialFace-$device.prg"
