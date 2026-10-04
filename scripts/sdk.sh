#!/bin/sh
# Puts the SDK that SdkManager has chosen on the PATH: monkeyc, monkeydo and
# the simulator. Sourced by the other scripts.
config="$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg"
if [ ! -f "$config" ]; then
    echo "No Connect IQ SDK: open SdkManager and download one (see README)." >&2
    exit 1
fi
SDK=$(cat "$config")
SDK=${SDK%/}
PATH="$SDK/bin:$PATH"
export SDK PATH
