#!/usr/bin/env bash
# {{SCRIPT_NAME}} - {{SCRIPT_DESCRIPTION}}
#
# Usage: {{USAGE_EXAMPLE}}
#        {{USAGE_EXAMPLE}} --json    # Output JSON format
#
# Returns: Markdown-compatible text by default, JSON with --json flag

set -e  # Exit on error

OUTPUT_JSON=false

# Parse flags
while [[ $# -gt 0 ]]; do
    case $1 in
        --json)
            OUTPUT_JSON=true
            shift
            ;;
        *)
            {{PARAMETER_NAME}}=$1
            shift
            ;;
    esac
done

# {{FUNCTION_DESCRIPTION}}
function main() {
    {{SCRIPT_LOGIC}}

    # Output results
    if [ "$OUTPUT_JSON" = true ]; then
        # JSON format for programmatic consumption
        echo "{\"status\": \"success\", \"result\": \"$RESULT\"}"
    else
        # Markdown-compatible text format (default)
        echo "✅ {{OPERATION}} completed successfully"
        echo "Result: $RESULT"
    fi
}

main
