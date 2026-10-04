#!/bin/sh
# Runs the unit tests in test/ on the simulator, starting it if need be, and
# fails if any test does.
set -eu
cd "$(dirname "$0")/.."
device=${1:-fr165}
. scripts/sdk.sh
scripts/key.sh
mkdir -p bin
monkeyc -f "monkey.jungle;test.jungle" -d "$device" -y developer_key.der -t -o bin/test.prg
. scripts/simulator.sh
# monkeydo exits with 1 even when every test passes: go by its summary.
output=$(monkeydo bin/test.prg "$device" -t 2>&1) || true
echo "$output" | sed -n '/^RESULTS/,$p'
echo "$output" | grep -q '^PASSED' || { echo "$output" | grep -B2 -A6 'ERROR$\|FAIL$'; exit 1; }
