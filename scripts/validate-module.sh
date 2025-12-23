#!/usr/bin/env bash
# validate-module.sh - Validates Lola module structure
#
# Usage: validate-module.sh <module-path> [--json]

set -e

MODULE_PATH=$1
OUTPUT_JSON=false

[[ "$2" == "--json" ]] && OUTPUT_JSON=true

# Validate input
if [ -z "$MODULE_PATH" ]; then
    if [ "$OUTPUT_JSON" = true ]; then
        echo "{\"status\": \"error\", \"error\": \"Missing module path\"}"
        exit 1
    fi
    echo "[ERROR] Usage: validate-module.sh <module-path> [--json]" >&2
    exit 1
fi

ERRORS=()

# Check module.yml exists
if [ ! -f "$MODULE_PATH/.lola/module.yml" ]; then
    ERRORS+=("Missing .lola/module.yml")
fi

# Check for skills listed in module.yml
if [ -f "$MODULE_PATH/.lola/module.yml" ]; then
    # Extract skills from module.yml (simplified - real implementation would use proper YAML parsing)
    SKILLS=$(grep -A 100 "^skills:" "$MODULE_PATH/.lola/module.yml" | grep "^  - " | sed 's/^  - //' || true)

    for skill in $SKILLS; do
        if [ ! -f "$MODULE_PATH/$skill/SKILL.md" ]; then
            ERRORS+=("Skill '$skill' listed but $skill/SKILL.md not found")
        fi

        # Check frontmatter
        if [ -f "$MODULE_PATH/$skill/SKILL.md" ]; then
            if ! grep -q "^name:" "$MODULE_PATH/$skill/SKILL.md"; then
                ERRORS+=("Skill '$skill': Missing 'name' in frontmatter")
            fi
            if ! grep -q "^description:" "$MODULE_PATH/$skill/SKILL.md"; then
                ERRORS+=("Skill '$skill': Missing 'description' in frontmatter")
            fi
        fi
    done
fi

# Output results
if [ "$OUTPUT_JSON" = true ]; then
    if [ ${#ERRORS[@]} -eq 0 ]; then
        echo "{\"valid\": true, \"errors\": []}"
        exit 0
    fi

    printf '{"valid": false, "errors": ['
    printf '"%s",' "${ERRORS[@]}" | sed 's/,$//'
    echo ']}'
    exit 1
fi

if [ ${#ERRORS[@]} -eq 0 ]; then
    echo "[SUCCESS] Module structure is valid"
    exit 0
fi

echo "[ERROR] Validation errors found:"
for err in "${ERRORS[@]}"; do
    echo "  - $err"
done
exit 1
