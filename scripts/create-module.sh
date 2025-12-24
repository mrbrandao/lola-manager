#!/usr/bin/env bash
# Create a complete Lola module from LLM-generated content
# Usage: create-module.sh --plan PLAN_JSON --content CONTENT_JSON --output PATH [--json]

set -e

# Source common utilities
SCRIPT_DIR="$(CDPATH="" cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

# Parse arguments
JSON_MODE=false
PLAN_FILE=""
CONTENT_FILE=""
OUTPUT_PATH=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --json) JSON_MODE=true; shift ;;
        --plan) PLAN_FILE="$2"; shift 2 ;;
        --content) CONTENT_FILE="$2"; shift 2 ;;
        --output) OUTPUT_PATH="$2"; shift 2 ;;
        --help|-h)
            echo "Usage: $0 --plan PLAN_FILE --content CONTENT_FILE --output PATH [--json]"
            exit 0
            ;;
        *) echo "Error: Unknown option $1" >&2; exit 1 ;;
    esac
done

# Validate inputs
if [[ -z "$PLAN_FILE" ]] || [[ ! -f "$PLAN_FILE" ]]; then
    echo "Error: Valid --plan file is required" >&2
    exit 1
fi

if [[ -z "$CONTENT_FILE" ]] || [[ ! -f "$CONTENT_FILE" ]]; then
    echo "Error: Valid --content file is required" >&2
    exit 1
fi

if [[ -z "$OUTPUT_PATH" ]]; then
    echo "Error: --output is required" >&2
    exit 1
fi

# Read JSON files
PLAN=$(cat "$PLAN_FILE")
CONTENT=$(cat "$CONTENT_FILE")

# Extract module name and pattern from plan
MODULE_NAME=$(echo "$PLAN" | grep -o '"module_name"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/"module_name"[[:space:]]*:[[:space:]]*"\([^"]*\)"/\1/')
PATTERN=$(echo "$PLAN" | grep -o '"pattern"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/"pattern"[[:space:]]*:[[:space:]]*"\([^"]*\)"/\1/')

# Extract complete file content from content JSON
# LLM should generate: skill_content, readme_content, command_content, etc.
SKILL_CONTENT=$(echo "$CONTENT" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('skill_content', ''))" 2>/dev/null || echo "")
README_CONTENT=$(echo "$CONTENT" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('readme_content', ''))" 2>/dev/null || echo "")

# Fallback: build from fragments if skill_content not provided
if [[ -z "$SKILL_CONTENT" ]]; then
    SKILL_DESC=$(echo "$CONTENT" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('skill_description', '$MODULE_NAME module'))" 2>/dev/null || echo "$MODULE_NAME module")
    EXAMPLES=$(echo "$CONTENT" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('examples', 'Add examples'))" 2>/dev/null || echo "Add examples")
    ALLOWED_TOOLS=$(echo "$PLAN" | python3 -c "import sys, json; data=json.load(sys.stdin); print(str(data.get('allowed_tools', ['Read'])))" 2>/dev/null || echo "['Read']")

    SKILL_CONTENT="---
name: $MODULE_NAME
description: $SKILL_DESC
allowed-tools: $ALLOWED_TOOLS
---

# $MODULE_NAME Skill

$SKILL_DESC

## Examples

$EXAMPLES
"
fi

# Create module directory structure
mkdir -p "$OUTPUT_PATH"
cd "$OUTPUT_PATH"

# Track created files
FILES_CREATED=()

# Create skills directory and SKILL.md
mkdir -p "skills/$MODULE_NAME"
SKILL_FILE="skills/$MODULE_NAME/SKILL.md"
echo "$SKILL_CONTENT" > "$SKILL_FILE"
FILES_CREATED+=("$SKILL_FILE")

# Create README.md
README_FILE="README.md"
if [[ -n "$README_CONTENT" ]]; then
    echo "$README_CONTENT" > "$README_FILE"
else
    cat > "$README_FILE" <<EOF
# $MODULE_NAME

Pattern: $PATTERN

## Installation

\`\`\`bash
lola mod add .
lola install $MODULE_NAME -a claude-code
\`\`\`

## Usage

[Add usage instructions]

## License

GPL-3.0-or-later
EOF
fi
FILES_CREATED+=("$README_FILE")

# Create components based on plan
# Check if commands are needed (non-empty array)
if echo "$PLAN" | grep -q '"commands"[[:space:]]*:[[:space:]]*\["'; then
    mkdir -p "commands"
    COMMAND_CONTENT=$(echo "$CONTENT" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('command_content', ''))" 2>/dev/null || echo "")
    if [[ -n "$COMMAND_CONTENT" ]]; then
        COMMAND_FILE="commands/main-action.md"
        echo "$COMMAND_CONTENT" > "$COMMAND_FILE"
        FILES_CREATED+=("$COMMAND_FILE")
    fi
fi

# Check if contexts are needed (non-empty array)
if echo "$PLAN" | grep -q '"contexts"[[:space:]]*:[[:space:]]*\["'; then
    mkdir -p "context"
    CONTEXT_CONTENT=$(echo "$CONTENT" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('context_content', ''))" 2>/dev/null || echo "")
    if [[ -n "$CONTEXT_CONTENT" ]]; then
        CONTEXT_FILE="context/main-workflow.md"
        echo "$CONTEXT_CONTENT" > "$CONTEXT_FILE"
        FILES_CREATED+=("$CONTEXT_FILE")
    fi
fi

# Check if templates are needed (non-empty array)
if echo "$PLAN" | grep -q '"templates"[[:space:]]*:[[:space:]]*\["'; then
    mkdir -p "templates"
    TEMPLATE_FILE="templates/output-template.md"
    cat > "$TEMPLATE_FILE" <<'EOF'
# {{TITLE}}

{{CONTENT}}
EOF
    FILES_CREATED+=("$TEMPLATE_FILE")
fi

# Check if scripts are needed (non-empty array)
if echo "$PLAN" | grep -q '"scripts"[[:space:]]*:[[:space:]]*\["'; then
    mkdir -p "scripts"
    SCRIPT_FILE="scripts/process-data.sh"
    cat > "$SCRIPT_FILE" <<'EOF'
#!/usr/bin/env bash
# Process data for module

echo "Processing..."
EOF
    chmod +x "$SCRIPT_FILE"
    FILES_CREATED+=("$SCRIPT_FILE")
fi

# Run validation
MODULE_ROOT=$(get_module_root)
VALIDATION_RESULT="passed"
if [[ -f "$MODULE_ROOT/scripts/validate-module.sh" ]]; then
    if ! bash "$MODULE_ROOT/scripts/validate-module.sh" "$OUTPUT_PATH" >/dev/null 2>&1; then
        VALIDATION_RESULT="failed"
    fi
fi

# Build output
if [[ "$JSON_MODE" == "true" ]]; then
    FILES_JSON=$(array_to_json "${FILES_CREATED[@]}")
    cat <<EOF
{
  "success": true,
  "module_path": "$(json_escape "$OUTPUT_PATH")",
  "files_created": $FILES_JSON,
  "validation": "$VALIDATION_RESULT"
}
EOF
else
    echo "Module created successfully!"
    echo "  Path: $OUTPUT_PATH"
    echo "  Pattern: $PATTERN"
    echo "  Files created: ${#FILES_CREATED[@]}"
    echo "  Validation: $VALIDATION_RESULT"
    echo ""
    echo "Files:"
    for file in "${FILES_CREATED[@]}"; do
        echo "  - $file"
    done
fi
