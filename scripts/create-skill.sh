#!/usr/bin/env bash
# create-skill.sh - Adds a new skill to an existing module
#
# Usage: create-skill.sh <module-path> <skill-name> <skill-purpose> [--json]
#
# Note: For creating a NEW module, use `lola mod init` instead
# This script is for adding a skill to an EXISTING module

set -e

MODULE_PATH=$1
SKILL_NAME=$2
SKILL_PURPOSE=$3
OUTPUT_JSON=false

[[ "$4" == "--json" ]] && OUTPUT_JSON=true

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/json-formatter.sh"

# Validate
if [ -z "$MODULE_PATH" ] || [ -z "$SKILL_NAME" ] || [ -z "$SKILL_PURPOSE" ]; then
    if [ "$OUTPUT_JSON" = true ]; then
        json_error "Missing arguments"
    fi
    echo "[ERROR] Usage: create-skill.sh <module-path> <skill-name> <skill-purpose> [--json]" >&2
    exit 1
fi

# Check module exists
if [ ! -f "$MODULE_PATH/.lola/module.yml" ]; then
    if [ "$OUTPUT_JSON" = true ]; then
        json_error "Not a valid module path"
    fi
    echo "[ERROR] $MODULE_PATH is not a valid module (missing .lola/module.yml)" >&2
    exit 1
fi

# Create skill directory and SKILL.md
SKILL_DIR="$MODULE_PATH/$SKILL_NAME"
mkdir -p "$SKILL_DIR"

cat > "$SKILL_DIR/SKILL.md" <<EOF
---
name: $SKILL_NAME
description: $SKILL_PURPOSE
---

# ${SKILL_NAME^} Skill

## Overview

$SKILL_PURPOSE

## Instructions

TODO: Add step-by-step guidance

## Examples

TODO: Add concrete examples
EOF

# Update module.yml
if ! grep -q "^skills:" "$MODULE_PATH/.lola/module.yml"; then
    echo "skills:" >> "$MODULE_PATH/.lola/module.yml"
fi

if ! grep -q "  - $SKILL_NAME" "$MODULE_PATH/.lola/module.yml"; then
    sed -i "/^skills:/a\\  - $SKILL_NAME" "$MODULE_PATH/.lola/module.yml"
fi

# Output
if [ "$OUTPUT_JSON" = true ]; then
    json_success "skill_path" "$SKILL_DIR" "skill_name" "$SKILL_NAME"
    exit 0
fi

echo "[SUCCESS] Skill added: $SKILL_NAME"
echo "Path: $SKILL_DIR/SKILL.md"
