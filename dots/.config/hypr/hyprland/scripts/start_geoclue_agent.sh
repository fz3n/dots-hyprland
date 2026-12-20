#!/usr/bin/bash

# Check if GeoClue agent is already running
if /usr/bin/pgrep -f 'geoclue-2.0/demos/agent' > /dev/null; then
    echo "GeoClue agent is already running."
    exit 0
fi

AGENT_PATH=/usr/lib/geoclue-2.0/demos/agent

if [ -x "$AGENT_PATH" ]; then
    echo "Starting GeoClue agent from: $AGENT_PATH"
    "$AGENT_PATH" & # starts in the background
    exit 0
fi

echo "GeoClue agent not found at $AGENT_PATH."
echo "Please install GeoClue."
exit 1
