# lola-manager

## NAME

**lola-manager** - Build Lola modules with workflow guidance following Agent Skills best practices

## SYNOPSIS

```bash
# Install to Claude Code
lola mod add .
lola install lola-manager -a claude-code

# Install to Cursor
lola install lola-manager -a cursor

# Install to Gemini CLI
lola install lola-manager -a gemini
```

## DESCRIPTION

lola-manager creates and manages Lola modules interactively. It analyzes
your module description, recommends optimal structure (Simple Skill,
Reference Skill, Interactive Workflow, or Automation Skill), and guides
you through creating all components: skills, commands, workflows,
templates, and scripts. Generates README documentation automatically.

Follows Claude Agent Skills best practices: progressive disclosure,
proper frontmatter validation, and tool restrictions. Works across
Claude Code, Cursor, and Gemini CLI.

## STATUS

**This is an initial version in beta testing.**

## STRUCTURE

This module contains the following components:

Organized following Lola module standards with skills, commands, contexts, templates, and scripts.

```
lola-manager/
├── .lola/
│   └── module.yml              # Module manifest
├── module-builder/
│   └── SKILL.md                # Create and manage Lola modules workflow 
│                               # building new modules, adding skills/commands,
│                               # or updating existing
├── context/
│   ├── create.context
│   ├── readme.context
│   ├── update.context
├── templates/
│   └── *.md                    # File templates
└── scripts/
    ├── create-command.sh
    ├── create-context.sh
    ├── create-skill.sh
    ├── generate-readme.sh
    ├── json-formatter.sh
    ├── validate-module.sh

```

## EXAMPLES

### Create a New Module

Trigger the workflow by saying "create a new module" to your AI
assistant:

```
User: create a new module
Claude: I'm the Lola Manager and will guide you through creating
        a new module following Agent Skills best practices.

        What's the name of your module?

User: my-awesome-skill

Claude: What does this module do? Describe its purpose and all
        capabilities.

User: Provides git workflow best practices and commit message
      guidelines

Claude: Based on your description, here's what I recommend:

        📦 Module: my-awesome-skill
        Main Skill: Simple Skill
        → SKILL.md with guidance and examples
        Tools: allowed-tools: [Read]

        Ready to build? (yes/customize/exit/restart)
```

### Update an Existing Module

Add components to an existing module:

```
User: add a command to my module

Claude: Which module do you want to update?

User: my-awesome-skill

Claude: What command do you want to add?
```

## FILES

**module-builder/SKILL.md**
    Main skill. Triggers on "create module" or "update module".

**context/create.context**
    Module creation workflow with intelligent pattern detection.

**context/update.context**
    Workflow for extending existing modules.

**context/readme.context**
    README generation workflow using man page format.

**templates/skill-template.md**
    Template for simple skills.

**templates/workflow-skill-template.md**
    Template for workflow-based skills.

**templates/context-template.md**
    Template for workflow context files.

**templates/command-template.md**
    Template for slash commands.

**templates/readme-template.md**
    Template for module README files.

**scripts/create-skill.sh**
    Adds a skill to an existing module.
    Usage: create-skill.sh <module-path> <skill-name> <purpose>

**scripts/create-command.sh**
    Adds a slash command to a module.
    Usage: create-command.sh <module-path> <name> <desc> <hint>

**scripts/create-context.sh**
    Creates a workflow context file.
    Usage: create-context.sh <module-path> <name> <description>

**scripts/generate-readme.sh**
    Generates README.md from template.
    Usage: generate-readme.sh <module-path> [--json]

**scripts/validate-module.sh**
    Validates module structure and frontmatter.
    Usage: validate-module.sh <module-path> [--json]

**scripts/json-formatter.sh**
    Shared JSON utilities for all scripts. Sourced, not called
    directly.

## INSTALLATION

### Prerequisites

- Lola CLI installed (see [Lola Documentation](https://github.com/mrbrandao/lola))
- One or more supported AI assistants:
  - Claude Code
  - Cursor
  - Gemini CLI

### Installation Steps

1. **Add the module to your registry:**
   ```bash
   lola mod add .
   ```

2. **Install to your preferred assistant:**
   ```bash
   # User scope (available in all projects)
   lola install lola-manager -a claude-code -s user

   # Project scope (available only in current project)
   lola install lola-manager -a claude-code -s project
   ```

3. **Verify installation:**
   ```bash
   lola mod info lola-manager
   ```

## CONFIGURATION

No additional configuration required.

## SEE ALSO

- [Lola Documentation](https://github.com/mrbrandao/lola)


## VERSION

Version: 0.1.0

## LICENSE

SPDX-License-Identifier: GPL-3.0-or-later
License: <https://spdx.org/licenses/GPL-3.0-or-later.html>
