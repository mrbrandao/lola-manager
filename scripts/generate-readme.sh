#!/usr/bin/env bash
# generate-readme.sh - Generates README.md from template following man page format
#
# Usage: generate-readme.sh <module-path> [--json]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/json-formatter.sh"

MODULE_PATH=$1
OUTPUT_JSON=false

[[ "$2" == "--json" ]] && OUTPUT_JSON=true

# Validate
if [ -z "$MODULE_PATH" ] || [ ! -d "$MODULE_PATH" ]; then
    if [ "$OUTPUT_JSON" = true ]; then
        json_error "Invalid module path"
    fi
    echo "[ERROR] Usage: generate-readme.sh <module-path> [--json]" >&2
    exit 1
fi

MODULE_PATH=$(cd "$MODULE_PATH" && pwd)
MODULE_NAME=$(basename "$MODULE_PATH")

# Read module.yml
MODULE_YML="$MODULE_PATH/.lola/module.yml"
if [ ! -f "$MODULE_YML" ]; then
    if [ "$OUTPUT_JSON" = true ]; then
        json_error "Missing .lola/module.yml"
    fi
    echo "[ERROR] Missing .lola/module.yml" >&2
    exit 1
fi

VERSION=$(grep "^version:" "$MODULE_YML" | cut -d' ' -f2 | xargs || echo "0.1.0")
DESCRIPTION=$(grep "^description:" "$MODULE_YML" | cut -d':' -f2- | xargs)

# Load template
TEMPLATE_PATH="$SCRIPT_DIR/../templates/readme-template.md"
if [ ! -f "$TEMPLATE_PATH" ]; then
    if [ "$OUTPUT_JSON" = true ]; then
        json_error "Template not found"
    fi
    echo "[ERROR] Template not found: $TEMPLATE_PATH" >&2
    exit 1
fi

README_CONTENT=$(cat "$TEMPLATE_PATH")

# Extract first sentence for one-line description
ONE_LINE=$(echo "$DESCRIPTION" | head -n1 | cut -d'.' -f1)

# Build feature list
FEATURES=""
[ -d "$MODULE_PATH"/*/SKILL.md ] && FEATURES="${FEATURES}- Intelligent skill guidance following Agent Skills best practices\n"
[ -d "$MODULE_PATH/commands" ] && FEATURES="${FEATURES}- Quick-access slash commands\n"
[ -d "$MODULE_PATH/context" ] && FEATURES="${FEATURES}- Interactive workflow with step-by-step guidance\n"
[ -d "$MODULE_PATH/templates" ] && FEATURES="${FEATURES}- File generation from templates\n"
[ -d "$MODULE_PATH/scripts" ] && FEATURES="${FEATURES}- Automation scripts for heavy lifting\n"
FEATURES="${FEATURES}- Cross-assistant compatible (Claude Code, Cursor, Gemini CLI)"

# Build file tree components
SKILLS_TREE=""
COMMANDS_TREE=""
CONTEXT_TREE=""
TEMPLATES_TREE=""
SCRIPTS_TREE=""

# Skills
for skill_file in "$MODULE_PATH"/*/SKILL.md; do
    if [ -f "$skill_file" ]; then
        skill_name=$(basename "$(dirname "$skill_file")")
        skill_desc=$(grep "^description:" "$skill_file" | cut -d':' -f2- | xargs || echo "Skill description")
        SKILLS_TREE="${SKILLS_TREE}├── ${skill_name}/\n│   └── SKILL.md                # ${skill_desc}\n"
    fi
done

# Commands
if [ -d "$MODULE_PATH/commands" ]; then
    COMMANDS_TREE="├── commands/\n"
    for cmd_file in "$MODULE_PATH/commands"/*.md; do
        if [ -f "$cmd_file" ]; then
            cmd_name=$(basename "$cmd_file" .md)
            COMMANDS_TREE="${COMMANDS_TREE}│   ├── ${cmd_name}.md\n"
        fi
    done
fi

# Contexts
if [ -d "$MODULE_PATH/context" ]; then
    CONTEXT_TREE="├── context/\n"
    for ctx_file in "$MODULE_PATH/context"/*.context; do
        if [ -f "$ctx_file" ]; then
            ctx_name=$(basename "$ctx_file")
            CONTEXT_TREE="${CONTEXT_TREE}│   ├── ${ctx_name}\n"
        fi
    done
fi

# Templates
if [ -d "$MODULE_PATH/templates" ]; then
    TEMPLATES_TREE="├── templates/\n│   └── *.md                    # File templates\n"
fi

# Scripts
if [ -d "$MODULE_PATH/scripts" ]; then
    SCRIPTS_TREE="└── scripts/\n"
    for script_file in "$MODULE_PATH/scripts"/*.{sh,py}; do
        if [ -f "$script_file" ]; then
            script_name=$(basename "$script_file")
            SCRIPTS_TREE="${SCRIPTS_TREE}    ├── ${script_name}\n"
        fi
    done
fi

# Simple substitutions
README_CONTENT="${README_CONTENT//\{\{MODULE_NAME\}\}/$MODULE_NAME}"
README_CONTENT="${README_CONTENT//\{\{VERSION\}\}/$VERSION}"
README_CONTENT="${README_CONTENT//\{\{ONE_LINE_DESCRIPTION\}\}/$ONE_LINE}"
README_CONTENT="${README_CONTENT//\{\{DETAILED_DESCRIPTION\}\}/$DESCRIPTION}"
README_CONTENT="${README_CONTENT//\{\{FEATURE_LIST\}\}/$FEATURES}"
README_CONTENT="${README_CONTENT//\{\{SKILLS_LIST\}\}/$SKILLS_TREE}"
README_CONTENT="${README_CONTENT//\{\{COMMANDS_LIST\}\}/$COMMANDS_TREE}"
README_CONTENT="${README_CONTENT//\{\{CONTEXT_LIST\}\}/$CONTEXT_TREE}"
README_CONTENT="${README_CONTENT//\{\{TEMPLATES_LIST\}\}/$TEMPLATES_TREE}"
README_CONTENT="${README_CONTENT//\{\{SCRIPTS_LIST\}\}/$SCRIPTS_TREE}"
README_CONTENT="${README_CONTENT//\{\{MODULE_SOURCE\}\}/.}"
README_CONTENT="${README_CONTENT//\{\{WHAT_IT_DOES\}\}/$DESCRIPTION}"
README_CONTENT="${README_CONTENT//\{\{WHEN_TO_USE\}\}/Use when $DESCRIPTION}"
README_CONTENT="${README_CONTENT//\{\{STRUCTURE_DESCRIPTION\}\}/Organized following Lola module standards with skills, commands, contexts, templates, and scripts.}"
README_CONTENT="${README_CONTENT//\{\{SKILLS_DOCUMENTATION\}\}/(See SKILL.md files for details)}"
README_CONTENT="${README_CONTENT//\{\{COMMANDS_DOCUMENTATION\}\}/(See commands/ directory)}"
README_CONTENT="${README_CONTENT//\{\{CONTEXT_DOCUMENTATION\}\}/(See context/ directory)}"
README_CONTENT="${README_CONTENT//\{\{TEMPLATES_DOCUMENTATION\}\}/(See templates/ directory)}"
README_CONTENT="${README_CONTENT//\{\{SCRIPTS_DOCUMENTATION\}\}/(See scripts/ directory)}"
README_CONTENT="${README_CONTENT//\{\{EXAMPLE_1_TITLE\}\}/Basic Usage}"
README_CONTENT="${README_CONTENT//\{\{EXAMPLE_1_DESCRIPTION\}\}/Install the module and interact with it through your AI assistant.}"
README_CONTENT="${README_CONTENT//\{\{EXAMPLE_1_LANGUAGE\}\}/bash}"
README_CONTENT="${README_CONTENT//\{\{EXAMPLE_1_CODE\}\}/lola install $MODULE_NAME -a claude-code}"
README_CONTENT="${README_CONTENT//\{\{EXAMPLE_2_TITLE\}\}/Verify Installation}"
README_CONTENT="${README_CONTENT//\{\{EXAMPLE_2_DESCRIPTION\}\}/Check that the module was installed correctly.}"
README_CONTENT="${README_CONTENT//\{\{EXAMPLE_2_LANGUAGE\}\}/bash}"
README_CONTENT="${README_CONTENT//\{\{EXAMPLE_2_CODE\}\}/lola mod info $MODULE_NAME}"
README_CONTENT="${README_CONTENT//\{\{CONFIGURATION_DETAILS\}\}/No additional configuration required.}"
README_CONTENT="${README_CONTENT//\{\{RELATED_LINKS\}\}/}"
README_CONTENT="${README_CONTENT//\{\{LICENSE_INFO\}\}/See module source for license information.}"

# Write README.md
echo -e "$README_CONTENT" > "$MODULE_PATH/README.md"

# Output
if [ "$OUTPUT_JSON" = true ]; then
    json_success "readme_path" "$MODULE_PATH/README.md" "module_name" "$MODULE_NAME"
    exit 0
fi

echo "[SUCCESS] README.md generated for $MODULE_NAME"
echo "Path: $MODULE_PATH/README.md"
