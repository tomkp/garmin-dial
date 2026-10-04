#!/bin/sh
# Starts the Connect IQ simulator unless it's running, and waits until it
# takes connections (on port 1234). Sourced by test.sh and sim.sh.
if ! lsof -nP -iTCP:1234 -sTCP:LISTEN >/dev/null 2>&1; then
    open -g -a "$SDK/bin/ConnectIQ.app"
    tries=0
    until lsof -nP -iTCP:1234 -sTCP:LISTEN >/dev/null 2>&1; do
        tries=$((tries + 1))
        if [ "$tries" -gt 60 ]; then
            echo "The simulator didn't start." >&2
            exit 1
        fi
        sleep 1
    done
fi
