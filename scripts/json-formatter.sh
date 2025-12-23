#!/usr/bin/env bash
# json-formatter.sh - Shared JSON formatting utilities
#
# Usage: source json-formatter.sh

# Simple JSON escape (handles quotes and backslashes)
json_escape() {
    echo "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

# Output success JSON
json_success() {
    local result=""

    while [ $# -gt 0 ]; do
        local key="$1"
        local value=$(json_escape "$2")

        [ -n "$result" ] && result="$result, "
        result="$result\"$key\": \"$value\""

        shift 2
    done

    echo "{\"status\": \"success\", $result}"
}

# Output error JSON and exit
json_error() {
    local message=$(json_escape "$1")
    echo "{\"status\": \"error\", \"error\": \"$message\"}"
    exit 1
}
