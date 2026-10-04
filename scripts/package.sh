#!/bin/sh
# Packages the face for every watch in manifest.xml as bin/DialFace.iq, to
# upload to the Connect IQ store (https://apps.garmin.com/developer/upload).
set -eu
cd "$(dirname "$0")/.."
. scripts/sdk.sh
scripts/key.sh
mkdir -p bin
monkeyc -f monkey.jungle -e -y developer_key.der -r -w -o bin/DialFace.iq
echo "Packaged bin/DialFace.iq"
