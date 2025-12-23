#!/usr/bin/env bash
# create-command.sh - Adds a slash command to a module
#
# Usage: create-command.sh <module-path> <command-name> <description> <arg-hint> [--json]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/json-formatter.sh"

MODULE_PATH=$1
COMMAND_NAME=$2
DESCRIPTION=$3
ARG_HINT=$4
OUTPUT_JSON=false

[[ "$5" == "--json" ]] && OUTPUT_JSON=true

# Validate
if [ -z "$MODULE_PATH" ] || [ -z "$COMMAND_NAME" ]; then
    if [ "$OUTPUT_JSON" = true ]; then
        json_error "Missing arguments"
    fi
    echo "[ERROR] Usage: create-command.sh <module-path> <command-name> <description> <arg-hint> [--json]" >&2
    exit 1
fi

DESCRIPTION=${DESCRIPTION:-"Command description"}
ARG_HINT=${ARG_HINT:-""}

# Create commands directory
COMMANDS_DIR="$MODULE_PATH/commands"
mkdir -p "$COMMANDS_DIR"

# Create command file
cat > "$COMMANDS_DIR/$COMMAND_NAME.md" <<EOF
---
description: $DESCRIPTION
argument-hint: "$ARG_HINT"
---

TODO: Add prompt instructions for this command.

Use \`\$ARGUMENTS\` to reference all arguments as a single string.
Use \`\$1\`, \`\$2\`, etc. for positional arguments.

## Example

If user runs: \`/$COMMAND_NAME $ARG_HINT\`

TODO: Describe expected behavior
EOF

# Update module.yml
if ! grep -q "^commands:" "$MODULE_PATH/.lola/module.yml"; then
    echo "commands:" >> "$MODULE_PATH/.lola/module.yml"
fi

if ! grep -q "  - $COMMAND_NAME" "$MODULE_PATH/.lola/module.yml"; then
    sed -i "/^commands:/a\\  - $COMMAND_NAME" "$MODULE_PATH/.lola/module.yml"
fi

# Output
if [ "$OUTPUT_JSON" = true ]; then
    json_success "command_path" "$COMMANDS_DIR/$COMMAND_NAME.md" "command_name" "$COMMAND_NAME"
    exit 0
fi

echo "[SUCCESS] Command added: /$COMMAND_NAME"
echo "Path: $COMMANDS_DIR/$COMMAND_NAME.md"
