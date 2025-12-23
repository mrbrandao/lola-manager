#!/usr/bin/env bash
# create-context.sh - Creates a workflow context file
#
# Usage: create-context.sh <module-path> <context-name> <description> [--json]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/json-formatter.sh"

MODULE_PATH=$1
CONTEXT_NAME=$2
DESCRIPTION=$3
OUTPUT_JSON=false

[[ "$4" == "--json" ]] && OUTPUT_JSON=true

# Validate
if [ -z "$MODULE_PATH" ] || [ -z "$CONTEXT_NAME" ]; then
    if [ "$OUTPUT_JSON" = true ]; then
        json_error "Missing arguments"
    fi
    echo "[ERROR] Usage: create-context.sh <module-path> <context-name> <description> [--json]" >&2
    exit 1
fi

DESCRIPTION=${DESCRIPTION:-"Workflow context"}

# Create context directory
CONTEXT_DIR="$MODULE_PATH/context"
mkdir -p "$CONTEXT_DIR"

# Create context file
cat > "$CONTEXT_DIR/$CONTEXT_NAME.context" <<EOF
**Name**: $CONTEXT_NAME.context
**Description**: $DESCRIPTION
**Triggers**: "TODO: add trigger phrases"

**Control Commands** (available at any __WAIT_USER_RESPONSE__):
- "exit" or "abort" → Exit workflow immediately
- "restart" → Restart workflow from beginning
- "continue" → Continue to next step

**Workflow Steps:**

1. TODO: Describe first step
   __WAIT_USER_RESPONSE__
   => IF response = "exit" → Exit workflow
   => IF response = "restart" → Go to step 1
   => Save response as \$VARIABLE_NAME

2. TODO: Describe second step
   \`\`\`bash
   # Add bash commands here
   \`\`\`

3. TODO: Add more steps as needed
EOF

# Output
if [ "$OUTPUT_JSON" = true ]; then
    json_success "context_path" "$CONTEXT_DIR/$CONTEXT_NAME.context" "context_name" "$CONTEXT_NAME"
    exit 0
fi

echo "[SUCCESS] Context file created: $CONTEXT_NAME.context"
echo "Path: $CONTEXT_DIR/$CONTEXT_NAME.context"
