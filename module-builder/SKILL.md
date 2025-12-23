---
name: module-builder
description: Create and manage Lola modules using pattern analysis and workflow guidance. Use when building new modules, adding skills/commands, or restructuring existing modules. Applies Agent Skills best practices with cross-assistant compatibility.
allowed-tools: [Read, Write, Bash]
---

# Module Builder Skill

Expert assistant for creating production-ready Lola modules that work across Claude Code, Cursor, and Gemini CLI.

## What This Skill Does

Combines Lola's module system with Claude Agent Skills architecture:
- **Intelligent analysis**: Analyzes your problem and recommends optimal structure
- **Pattern recognition**: Identifies Simple, Reference, Workflow, or Automation patterns
- **Workflow guidance**: Step-by-step creation with wait points
- **Best practices**: Enforces frontmatter validation, progressive disclosure, tool restrictions

## When to Use This Skill

- Create a new Lola module from scratch
- Add skills or commands to existing modules
- Update skill descriptions for better discovery
- Organize supporting files (templates, scripts, references)
- Learn Agent Skills best practices

## Triggers

Monitor user messages and load the appropriate workflow:

- "create module", "new module", "new lola module", "make a module", "build a skill" => Read and execute `.lola/modules/lola-manager/context/create.context`
- "update module", "add to module", "extend module", "add skill", "add command", "new command", "create command" => Read and execute `.lola/modules/lola-manager/context/update.context`

## Workflow Execution Rules

When a trigger is detected:

1. **Load context file**: Use `bash` to read the appropriate `.context` file from `.lola/modules/lola-manager/context/`
2. **Follow workflow strictly**: Execute each step sequentially
3. **Wait for user input**: Pause at `__WAIT_USER_RESPONSE__` markers
4. **Maintain state**: Track variables using `$VARIABLE_NAME` convention (use sparingly - 3-7 max for attention)
5. **Automate with scripts**: Use bash commands and scripts for file operations
6. **Use templates**: Load templates from `.lola/modules/lola-manager/templates/` and replace `{{PLACEHOLDERS}}`
7. **Validate structure**: Check frontmatter YAML, name format, description quality
8. **Teach concepts**: Explain Agent Skills concepts as you work

## Key Concepts

### Progressive Disclosure
Skills load in three stages:
- **Level 1 (Metadata)**: Frontmatter (~100 tokens)
- **Level 2 (Instructions)**: SKILL.md body (<5k tokens)
- **Level 3 (Resources)**: Additional files loaded as needed

### SKILL.md Frontmatter
Required fields with validation:
- `name`: lowercase, hyphens, max 64 chars
- `description`: WHAT + WHEN + keywords, max 1024 chars
- `allowed-tools`: Optional restrictions for security

### Supporting Files
- `REFERENCE.md`: Large documentation
- `context/`: Interactive workflows with `__WAIT_USER_RESPONSE__`
- `templates/`: File generation with `{{VARIABLE}}` placeholders
- `scripts/`: Bash/Python for heavy lifting (--json flag supported)
- `commands/`: Slash commands for quick actions

### Pattern Recognition
Four patterns for module structure:
- **Pattern A**: Simple Skill (single SKILL.md)
- **Pattern B**: Reference Skill (SKILL.md + REFERENCE.md)
- **Pattern C**: Interactive Workflow (triggers + context files)
- **Pattern D**: Automation (templates + scripts)

## Best Practices Enforced

- ✅ One capability per skill
- ✅ Clear descriptions: WHAT + WHEN + keywords
- ✅ Proper validation: name format, lengths, reserved words
- ✅ Tool restrictions when appropriate
- ✅ Cross-compatible: Claude Code, Cursor, Gemini CLI

## Examples

### Example 1: Simple Skill
User: "Create a module for git workflow best practices"
→ Analyzes: Single capability, straightforward guidance
→ Recommends: Pattern A (Simple Skill)
→ Creates: SKILL.md with git workflow instructions

### Example 2: Workflow Skill
User: "Guide users through project setup step by step"
→ Analyzes: Multi-step process, user input required
→ Recommends: Pattern C (Interactive Workflow)
→ Creates: SKILL.md with triggers + context/ files

### Example 3: Automation Skill
User: "Generate boilerplate code from templates"
→ Analyzes: File generation, scaffolding
→ Recommends: Pattern D (Automation)
→ Creates: SKILL.md + templates/ + scripts/

### Example 4: Adding Commands
User: "Add a command to quick-commit changes"
→ Uses: update.context workflow
→ Creates: commands/quick-commit.md with argument handling
→ Updates: module.yml commands list

## Troubleshooting

- **Trigger not working**: Verify phrase matches trigger patterns
- **Workflow interrupted**: Respond with "next" or "continue" at wait points
- **Validation errors**: Name must be lowercase with hyphens only, description max 1024 chars
