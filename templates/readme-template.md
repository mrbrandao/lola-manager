# {{MODULE_NAME}}

## NAME

**{{MODULE_NAME}}** - {{ONE_LINE_DESCRIPTION}}

## SYNOPSIS

```bash
# Install to Claude Code
lola mod add {{MODULE_SOURCE}}
lola install {{MODULE_NAME}} -a claude-code

# Install to Cursor
lola install {{MODULE_NAME}} -a cursor

# Install to Gemini CLI
lola install {{MODULE_NAME}} -a gemini
```

## DESCRIPTION

{{DETAILED_DESCRIPTION}}

### What This Module Does

{{WHAT_IT_DOES}}

### When to Use This Module

{{WHEN_TO_USE}}

### Key Features

{{FEATURE_LIST}}

## STRUCTURE

This module contains the following components:

{{STRUCTURE_DESCRIPTION}}

```
{{MODULE_NAME}}/
├── .lola/
│   └── module.yml              # Module manifest
{{SKILLS_LIST}}
{{COMMANDS_LIST}}
{{CONTEXT_LIST}}
{{TEMPLATES_LIST}}
{{SCRIPTS_LIST}}
```

## EXAMPLES

### Example 1: {{EXAMPLE_1_TITLE}}

{{EXAMPLE_1_DESCRIPTION}}

```{{EXAMPLE_1_LANGUAGE}}
{{EXAMPLE_1_CODE}}
```

### Example 2: {{EXAMPLE_2_TITLE}}

{{EXAMPLE_2_DESCRIPTION}}

```{{EXAMPLE_2_LANGUAGE}}
{{EXAMPLE_2_CODE}}
```

## FILES

### Skills

{{SKILLS_DOCUMENTATION}}

### Commands

{{COMMANDS_DOCUMENTATION}}

### Context Files

{{CONTEXT_DOCUMENTATION}}

### Templates

{{TEMPLATES_DOCUMENTATION}}

### Scripts

{{SCRIPTS_DOCUMENTATION}}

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
   lola mod add {{MODULE_SOURCE}}
   ```

2. **Install to your preferred assistant:**
   ```bash
   # User scope (available in all projects)
   lola install {{MODULE_NAME}} -a claude-code -s user

   # Project scope (available only in current project)
   lola install {{MODULE_NAME}} -a claude-code -s project
   ```

3. **Verify installation:**
   ```bash
   lola mod info {{MODULE_NAME}}
   ```

## CONFIGURATION

{{CONFIGURATION_DETAILS}}

## SEE ALSO

- [Lola Documentation](https://github.com/mrbrandao/lola)
{{RELATED_LINKS}}

## VERSION

Version: {{VERSION}}

## LICENSE

{{LICENSE_INFO}}
