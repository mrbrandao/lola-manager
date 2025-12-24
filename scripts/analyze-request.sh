#!/usr/bin/env bash
# Analyze module description and recommend structure
# Usage: analyze-request.sh --name MODULE_NAME --description DESC [--json]

set -e

# Source common utilities
SCRIPT_DIR="$(CDPATH="" cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

# Parse arguments
JSON_MODE=false
MODULE_NAME=""
DESCRIPTION=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --json)
            JSON_MODE=true
            shift
            ;;
        --name)
            MODULE_NAME="$2"
            shift 2
            ;;
        --description)
            DESCRIPTION="$2"
            shift 2
            ;;
        --help|-h)
            echo "Usage: $0 --name MODULE_NAME --description DESC [--json]"
            echo ""
            echo "Analyzes module description and recommends structure"
            echo ""
            echo "Options:"
            echo "  --name NAME          Module name"
            echo "  --description DESC   Module description/purpose"
            echo "  --json               Output in JSON format"
            echo "  --help, -h           Show this help"
            exit 0
            ;;
        *)
            echo "Error: Unknown option $1" >&2
            exit 1
            ;;
    esac
done

# Validate inputs
if [[ -z "$MODULE_NAME" ]]; then
    echo "Error: --name is required" >&2
    exit 1
fi

if [[ -z "$DESCRIPTION" ]]; then
    echo "Error: --description is required" >&2
    exit 1
fi

# Validate module name
if ! validate_module_name "$MODULE_NAME"; then
    exit 1
fi

# Convert description to lowercase for pattern matching
DESC_LOWER=$(echo "$DESCRIPTION" | tr '[:upper:]' '[:lower:]')

# Pattern detection
PATTERN="simple"
RATIONALE=""
SKILL=true
COMMANDS=()
CONTEXTS=()
TEMPLATES=()
SCRIPTS=()
AGENTS=()
ALLOWED_TOOLS=("Read")

# Detect automation pattern
if echo "$DESC_LOWER" | grep -qE '(template|generate|automate|boilerplate|scaffold|create files|script)'; then
    PATTERN="automation"
    TEMPLATES+=("output-template.md")
    SCRIPTS+=("process-data.sh")
    ALLOWED_TOOLS=("Read" "Write" "Bash")
    RATIONALE="Detected automation keywords (template, generate, automate, etc.). Module will generate files from templates."

# Detect workflow pattern
elif echo "$DESC_LOWER" | grep -qE '(step|workflow|interactive|guide through|wizard|multi-step|process|procedure)'; then
    PATTERN="workflow"
    CONTEXTS+=("main-workflow.md")
    ALLOWED_TOOLS=("Read" "Write" "Bash")
    RATIONALE="Detected workflow keywords (step, interactive, guide through, etc.). Module will guide users through a multi-step process."

# Detect reference pattern
elif echo "$DESC_LOWER" | grep -qE '(reference|documentation|comprehensive|detailed guide|extensive|in-depth|complete guide)'; then
    PATTERN="reference"
    ALLOWED_TOOLS=("Read")
    RATIONALE="Detected reference keywords (documentation, comprehensive, detailed, etc.). Module will provide extensive reference documentation."

# Default to simple pattern
else
    PATTERN="simple"
    ALLOWED_TOOLS=("Read")
    RATIONALE="No special keywords detected. Module will provide simple guidance and best practices."
fi

# Detect if commands are needed
if echo "$DESC_LOWER" | grep -qE '(command|shortcut|quick|slash command|trigger)'; then
    COMMANDS+=("main-action")
    if [[ ! " ${ALLOWED_TOOLS[@]} " =~ " Write " ]]; then
        ALLOWED_TOOLS+=("Write")
    fi
fi

# Detect if agents are needed
if echo "$DESC_LOWER" | grep -qE '(agent|subagent|delegate|parallel|concurrent)'; then
    AGENTS+=("helper-agent")
fi

# Build JSON output
build_json() {
    local commands_json=$(array_to_json "${COMMANDS[@]}")
    local contexts_json=$(array_to_json "${CONTEXTS[@]}")
    local templates_json=$(array_to_json "${TEMPLATES[@]}")
    local scripts_json=$(array_to_json "${SCRIPTS[@]}")
    local agents_json=$(array_to_json "${AGENTS[@]}")
    local tools_json=$(array_to_json "${ALLOWED_TOOLS[@]}")

    cat <<EOF
{
  "module_name": "$(json_escape "$MODULE_NAME")",
  "pattern": "$PATTERN",
  "components": {
    "skill": $SKILL,
    "commands": $commands_json,
    "contexts": $contexts_json,
    "templates": $templates_json,
    "scripts": $scripts_json,
    "agents": $agents_json
  },
  "allowed_tools": $tools_json,
  "rationale": "$(json_escape "$RATIONALE")"
}
EOF
}

# Output
if [[ "$JSON_MODE" == "true" ]]; then
    build_json
else
    echo "Module Analysis Results:"
    echo "  Name: $MODULE_NAME"
    echo "  Pattern: $PATTERN"
    echo "  Rationale: $RATIONALE"
    echo ""
    echo "Components:"
    echo "  Skill: yes"
    [[ ${#COMMANDS[@]} -gt 0 ]] && echo "  Commands: ${COMMANDS[*]}"
    [[ ${#CONTEXTS[@]} -gt 0 ]] && echo "  Contexts: ${CONTEXTS[*]}"
    [[ ${#TEMPLATES[@]} -gt 0 ]] && echo "  Templates: ${TEMPLATES[*]}"
    [[ ${#SCRIPTS[@]} -gt 0 ]] && echo "  Scripts: ${SCRIPTS[*]}"
    [[ ${#AGENTS[@]} -gt 0 ]] && echo "  Agents: ${AGENTS[*]}"
    echo ""
    echo "Allowed Tools: ${ALLOWED_TOOLS[*]}"
fi
