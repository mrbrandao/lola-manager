#!/usr/bin/env bash
# Common functions and variables for all lola-manager scripts

# Get the module root directory (where this script lives)
get_module_root() {
    local script_dir="$(CDPATH="" cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    (cd "$script_dir/.." && pwd)
}

# Get current date in ISO format
get_current_date() {
    date +"%Y-%m-%d"
}

# Get current datetime in ISO format
get_current_datetime() {
    date +"%Y-%m-%dT%H:%M:%S%z"
}

# Validate module name (lowercase, hyphenated, max 64 chars, no reserved words)
validate_module_name() {
    local name="$1"
    local reserved_words="test|tmp|temp|module|skill|command|agent|context|template|script"

    # Check if empty
    if [[ -z "$name" ]]; then
        echo "ERROR: Module name cannot be empty" >&2
        return 1
    fi

    # Check length
    if [[ ${#name} -gt 64 ]]; then
        echo "ERROR: Module name too long (max 64 characters)" >&2
        return 1
    fi

    # Check format (lowercase, hyphens, numbers only)
    if [[ ! "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
        echo "ERROR: Module name must be lowercase letters, numbers, and hyphens only" >&2
        return 1
    fi

    # Check for reserved words
    if [[ "$name" =~ ^($reserved_words)$ ]]; then
        echo "ERROR: '$name' is a reserved word and cannot be used as module name" >&2
        return 1
    fi

    return 0
}

# Escape string for JSON
json_escape() {
    local string="$1"
    # Escape backslashes, quotes, newlines, tabs
    printf '%s' "$string" | \
        sed 's/\\/\\\\/g' | \
        sed 's/"/\\"/g' | \
        sed ':a;N;$!ba;s/\n/\\n/g' | \
        sed 's/\t/\\t/g'
}

# Check if file exists
check_file() {
    local file="$1"
    local label="$2"
    if [[ -f "$file" ]]; then
        echo "  ✓ $label"
        return 0
    else
        echo "  ✗ $label"
        return 1
    fi
}

# Check if directory exists and is not empty
check_dir() {
    local dir="$1"
    local label="$2"
    if [[ -d "$dir" && -n $(ls -A "$dir" 2>/dev/null) ]]; then
        echo "  ✓ $label"
        return 0
    else
        echo "  ✗ $label"
        return 1
    fi
}

# Convert array to JSON array
array_to_json() {
    local items=("$@")
    if [[ ${#items[@]} -eq 0 ]]; then
        echo "[]"
        return
    fi

    local json="["
    local first=true
    for item in "${items[@]}"; do
        if [[ "$first" == "true" ]]; then
            first=false
        else
            json="$json,"
        fi
        json="$json\"$(json_escape "$item")\""
    done
    json="$json]"
    echo "$json"
}

# Parse JSON value (basic parser for simple key-value pairs)
json_value() {
    local json="$1"
    local key="$2"
    echo "$json" | grep -o "\"$key\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | \
        sed "s/\"$key\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\"/\1/"
}
