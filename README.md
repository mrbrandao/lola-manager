# lola-manager

## NAME

**lola-manager** - Create Lola modules with intelligent pattern detection and workflow guidance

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

lola-manager helps you create production-ready Lola modules following best practices. It analyzes your module description, automatically detects the optimal structure pattern (Simple, Reference, Workflow, or Automation), and generates all necessary files through a streamlined 5-step workflow.

**Key Features:**
- Intelligent pattern detection using keyword analysis
- Automated file generation from templates
- Built-in validation for names, frontmatter, and structure
- Minimal questions (2-3 typical)
- Fast creation (~1-2 minutes)
- Cross-assistant compatibility (Claude Code, Cursor, Gemini CLI)

**Philosophy:**
Follows Unix philosophy of doing one thing well: creating NEW modules. Scripts handle file operations and validation, while AI handles conversation and content generation.

## STATUS

Beta v0.2.0 - Under active development and testing

## STRUCTURE

Organized following Lola module standards:

```
lola-manager/
├── skills/
│   └── create-module/
│       └── SKILL.md            # Main skill for module creation
├── commands/
│   └── create-module.md        # Slash command to trigger workflow
├── context/
│   ├── create.md               # 5-step creation workflow
│   └── readme.md               # README generation guidance
├── templates/
│   ├── skill-simple.md         # Template for simple skills
│   ├── skill-workflow.md       # Template for workflow skills
│   ├── command.md              # Template for commands
│   ├── context.md              # Template for workflow contexts
│   ├── agent.md                # Template for sub-agents
│   └── readme.md               # Template for module READMEs
└── scripts/
    ├── common.sh               # Shared utilities
    ├── analyze-request.sh      # Pattern detection engine
    ├── create-module.sh        # Module creation orchestrator
    ├── validate-module.sh      # Structure validation
    └── json-formatter.sh       # JSON utilities
```

## HOW IT WORKS

### Division of Labor

**AI Responsibilities:**
- Understand user intent from natural language
- Generate content (descriptions, examples, documentation)
- Present recommendations conversationally
- Guide users through workflow

**Script Responsibilities:**
- Analyze patterns via keyword detection
- Create all files and directories
- Validate inputs (names, frontmatter, structure)
- Generate JSON output for AI consumption
- Inject system data (dates, paths)

### 5-Step Workflow

1. **Understand** (AI-led): Ask module name and description
2. **Analyze** (Script-led): Detect pattern, recommend structure
3. **Generate** (AI-creative): Create descriptions and examples
4. **Build** (Script-driven): Create module files and structure
5. **Finalize** (AI-education): Show results and next steps

## MODULE PATTERNS

**Simple**: Single SKILL.md with guidance
- Use for: Best practices, documentation, guidelines
- Components: skills/name/SKILL.md
- Tools: `[Read]`

**Reference**: SKILL.md + extensive documentation
- Use for: Comprehensive guides, detailed references
- Components: skills/name/SKILL.md, REFERENCE.md
- Tools: `[Read]`

**Workflow**: Interactive multi-step process
- Use for: Step-by-step procedures, guided processes
- Components: skills/name/SKILL.md, context/*.md
- Tools: `[Read, Write, Bash]`

**Automation**: Templates and scripts for generation
- Use for: Boilerplate generation, scaffolding
- Components: skills/name/SKILL.md, templates/, scripts/
- Tools: `[Read, Write, Bash]`

## EXAMPLES

### Example 1: Create Simple Module

```
User: create module for git best practices
Claude: What's the name of your module?
User: git-workflow
Claude: What does this module do?
User: Provides git workflow best practices and commit guidelines

Claude: Based on your description, I recommend:

📦 Module: git-workflow
🎯 Pattern: simple
📝 Rationale: Description contains guidance keywords

Components:
- Skill: Yes
- Tools: [Read]

Ready to create? (yes/customize/no)

User: yes
Claude: ✓ Module created successfully!
        Location: ./git-workflow
        [Shows installation steps]
```

### Example 2: Create Workflow Module

```
User: /lola-manager.create-module
Claude: What's the name of your module?
User: project-setup
Claude: What does this module do?
User: Guide users step by step through project initialization

Claude: Based on your description, I recommend:

📦 Module: project-setup
🎯 Pattern: workflow
📝 Rationale: Detected workflow keywords (step, guide through)

Components:
- Skill: Yes
- Workflows: main-workflow.md
- Tools: [Read, Write, Bash]

Ready to create? (yes/customize/no)
```

## FILES

**skills/create-module/SKILL.md**
Main skill. Triggers on "create module" phrases. Provides workflow overview and module pattern examples.

**commands/create-module.md**
Slash command `/lola-manager.create-module [module-name]`. Triggers the creation workflow with optional module name argument.

**context/create.md**
Simplified 5-step workflow: Understand → Analyze → Generate → Build → Finalize. Each step clearly defines AI vs script responsibilities.

**templates/skill-simple.md**
Template for simple guidance skills. Placeholders: MODULE_NAME, DESCRIPTION, INSTRUCTIONS, EXAMPLES, USE_CASES, ALLOWED_TOOLS.

**templates/skill-workflow.md**
Template for workflow-based skills. Placeholders: MODULE_NAME, DESCRIPTION, TRIGGERS, WORKFLOW_FILE, INSTRUCTIONS, EXAMPLES.

**templates/command.md**
Template for slash commands. Placeholders: DESCRIPTION, ARGS_HINT, BEHAVIOR.

**templates/context.md**
Template for workflow context files. Placeholders: NAME, STEPS.

**templates/agent.md**
Template for sub-agents. Placeholders: NAME, DESCRIPTION, PURPOSE, ROLE_DESCRIPTION, GUIDELINES, TOOLS.

**scripts/common.sh**
Shared utilities: validate_module_name(), get_current_date(), json_escape(), array_to_json(), check_file(), check_dir().

**scripts/analyze-request.sh**
Pattern detection via keyword analysis. Returns JSON with recommended structure.
Usage: `analyze-request.sh --name NAME --description DESC [--json]`

**scripts/create-module.sh**
Creates complete module from plan and content JSONs. Handles directory creation, template processing, and validation.
Usage: `create-module.sh --plan PLAN.json --content CONTENT.json --output PATH [--json]`

**scripts/validate-module.sh**
Validates module structure, frontmatter, and Lola standards. Returns JSON with errors/warnings.
Usage: `validate-module.sh <module-path> [--json]`

**scripts/json-formatter.sh**
JSON utilities for other scripts. Provides format_json_output(), escape_json(), etc.

## INSTALLATION

### Prerequisites

- Lola CLI installed (see [Lola Documentation](https://github.com/mrbrandao/lola))
- Bash 4.0+ for scripts
- One or more supported AI assistants:
  - Claude Code
  - Cursor
  - Gemini CLI

### Installation Steps

1. **Add the module to your registry:**
   ```bash
   cd /path/to/lola-manager
   lola mod add .
   ```

2. **Install to your preferred assistant:**
   ```bash
   # User scope (available in all projects)
   lola install lola-manager -a claude-code

   # Project scope (current project only)
   cd /your/project
   lola install lola-manager -a claude-code
   ```

3. **Verify installation:**
   ```bash
   lola mod info lola-manager
   ```

   Check that skill is installed:
   ```bash
   ls ~/.claude/skills/create-module/SKILL.md  # User scope
   # or
   ls .claude/skills/create-module/SKILL.md    # Project scope
   ```

## USAGE

### Trigger the Workflow

**Via natural language:**
```
create module
new module
build a skill
make a lola module
```

**Via slash command:**
```
/lola-manager.create-module
/lola-manager.create-module my-module-name
```

### Tips for Best Results

- **Be descriptive**: Provide comprehensive module description
- **Use keywords**: "step by step" → workflow, "generate files" → automation
- **Mention specifics**: List features, capabilities, use cases
- **Review plan**: Check recommended structure before confirming
- **Follow naming**: Use lowercase-with-hyphens

### Module Naming Rules

- Lowercase letters and numbers only
- Hyphens for word separation
- Max 64 characters
- No reserved words (test, tmp, module, skill, command, etc.)
- Examples: `git-workflow`, `code-review`, `project-setup`

## CONFIGURATION

No configuration required. Scripts and templates work out of the box.

## BEST PRACTICES

This module itself exemplifies the best practices it teaches:

- **Focused**: Does one thing well (create modules)
- **Clear**: SKILL.md has WHAT + WHEN + keywords
- **Validated**: Scripts enforce naming and structure rules
- **Efficient**: Minimal questions, automated generation
- **Documented**: Comprehensive README and inline help
- **Cross-compatible**: Works across all Lola-supported assistants

## TROUBLESHOOTING

**Module creation fails:**
- Check that all scripts are executable: `chmod +x scripts/*.sh`
- Verify bash version: `bash --version` (need 4.0+)
- Check script output for specific errors

**Validation errors:**
- Module name must be lowercase with hyphens only
- Description max 1024 chars in frontmatter
- Skills must be in skills/name/SKILL.md structure

**Pattern detection not accurate:**
- Provide more descriptive module description
- Use clear keywords: "workflow", "template", "guide through"
- Customize the recommended plan if needed

## SEE ALSO

- [Lola Documentation](https://github.com/mrbrandao/lola)
- [Lola Marketplace](https://github.com/RedHatProductSecurity/lola-market)
- [Claude Agent Skills](https://docs.anthropic.com/claude/docs/agent-skills)

## VERSION

Version: 0.2.0 (Beta)

## LICENSE

SPDX-License-Identifier: GPL-3.0-or-later
License: <https://spdx.org/licenses/GPL-3.0-or-later.html>

## AUTHORS

- Igor Brandao

---

**Simple. Fast. Effective. The Lola way.**
