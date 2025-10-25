#!/bin/bash
# Silent HTTP request to Hammerspoon server
# Usage: ./bin/actions/hammerspoon-call.sh /chrome

ENDPOINT="${1:-/}"
curl -s "http://localhost:8080${ENDPOINT}" > /dev/null 2>&1

