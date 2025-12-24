---
name: create-module
description: Create new Lola modules using intelligent analysis and workflow guidance. Use when building new modules from scratch. Applies Lola and Agent Skills best practices.
allowed-tools: [Read, Write, Bash]
---

# Create Module Skill

Create production-ready Lola modules that work across Claude Code, Cursor, and Gemini CLI. Analyzes your requirements, recommends structure, and generates all files.

## When to Use

- Creating a new Lola module from scratch
- Need guidance on optimal module structure
- Want automated best practices application

## How It Works

1. **Understand**: Ask module name and description
2. **Analyze**: Script detects pattern and recommends components
3. **Plan**: Present recommendations, get confirmation
4. **Generate**: Create content (descriptions, examples, documentation)
5. **Build**: Script creates module structure, validates, reports results

Simple workflow, minimal questions, fast results.

## Module Patterns

**Simple**: Single SKILL.md with guidance and examples
- Best for: Best practices, documentation, guidelines
- Components: SKILL.md
- Tools: `[Read]`

**Reference**: SKILL.md + extensive documentation
- Best for: Comprehensive guides, detailed references
- Components: SKILL.md, REFERENCE.md
- Tools: `[Read]`

**Workflow**: Interactive multi-step process
- Best for: Step-by-step procedures, guided processes
- Components: SKILL.md, context/*.md
- Tools: `[Read, Write, Bash]`

**Automation**: Templates and scripts for generation
- Best for: Boilerplate generation, scaffolding, file creation
- Components: SKILL.md, templates/, scripts/
- Tools: `[Read, Write, Bash]`

## Examples

**Example 1: Git Best Practices**
```
User: Create a module for git workflow best practices
→ Pattern: Simple
→ Creates: SKILL.md with git guidance
→ Tools: [Read]
→ Time: 2 questions, ~1 min
```

**Example 2: Project Setup Wizard**
```
User: Guide users through project initialization step by step
→ Pattern: Workflow
→ Creates: SKILL.md + context/setup.md
→ Tools: [Read, Write, Bash]
→ Time: 2-3 questions, ~2 min
```

**Example 3: Template Generator**
```
User: Generate configuration files from templates
→ Pattern: Automation
→ Creates: SKILL.md + templates/ + scripts/
→ Tools: [Read, Write, Bash]
→ Time: 2-3 questions, ~2 min
```

## Best Practices Applied

- **Focused**: One purpose per module
- **Clear**: WHAT + WHEN + keywords in descriptions
- **Validated**: Name format, lengths, structure
- **Secure**: Appropriate tool restrictions
- **Cross-compatible**: Works across all assistants

## Usage Tips

- Provide clear, comprehensive module description
- Mention specific features or capabilities needed
- Keywords help: "guide through" → workflow, "generate" → automation
- Review recommended structure before confirming
- Module name: lowercase-with-hyphens

## Next Steps After Creation

1. **Test locally**: `cd module-name && cat skills/*/SKILL.md`
2. **Add to registry**: `lola mod add .`
3. **Install**: `lola install module-name -a claude-code`
4. **Verify**: Check `.claude/skills/` for installed files
5. **Iterate**: Customize content as needed

Clean, simple, effective.
