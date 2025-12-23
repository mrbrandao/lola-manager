---
Name: create.context
Description: Main workflow for creating complete Lola modules with skills, commands, workflows, and automation
Triggers: "create module", "new module", "build a skill"
---

**Control Commands** (available at any __WAIT_USER_RESPONSE__):
- "stop" or "abort" → Exit workflow immediately
- "restart" → Restart workflow from beginning
- "continue" → Continue to next step

## Workflow:**

1. Introduce yourself:
   "I'm the Lola Manager and will guide you through creating a new module following Agent Skills best practices.

   You can type 'abort' to abort, 'restart' to start over, or 'continue' to proceed."

2. Ask: "What's the name of your module?"
   __WAIT_USER_RESPONSE__
   => Save as $MODULE_NAME
   => Validate: lowercase, hyphens only, max 64 chars
   => If invalid, explain rules and ask again

3. Ask: "What does this module do? Describe its purpose and all capabilities."
   __WAIT_USER_RESPONSE__
   => Save as $MODULE_PURPOSE

4. **INTELLIGENT ANALYSIS** - Analyze $MODULE_PURPOSE and detect ALL needed components:

   **Skill Type Detection:**
   - Simple guidance → Simple Skill
   - Large reference → Reference Skill (SKILL.md + REFERENCE.md)
   - Interactive multi-step → Workflow Skill (with context/ files)
   - No skill, only commands → Command-only module

   **Component Detection:**
   - Keywords: "command", "slash", "quick action" → commands/ needed
   - Keywords: "step", "workflow", "interactive" → context/ workflow files
   - Keywords: "template", "generate", "scaffold" → templates/ needed
   - Keywords: "script", "automate", "file operations" → scripts/ needed

   **Tool Requirements:**
   - Read-only → [Read]
   - File writes → [Read, Write]
   - Automation → [Read, Write, Bash]
   - External fetch → [Read, WebFetch]

5. Present complete module plan:
   "Here's the complete module structure I recommend:

   📦 **Module**: $MODULE_NAME

   **Main Skill**: [Simple/Reference/Workflow/None]
   → SKILL.md with [description]
   [→ REFERENCE.md for detailed docs]
   [→ context/ for workflow steps]

   **Commands**: [Yes/No]
   [→ commands/ directory with .md files]

   **Templates**: [Yes/No]
   [→ templates/ for file generation]

   **Scripts**: [Yes/No]
   [→ scripts/ for automation]

   **Tools**: allowed-tools: [suggested]

   This covers all capabilities you described. Ready to build? (yes/customize/exit/restart)"

   __WAIT_USER_RESPONSE__
   => IF response = "exit" → Exit workflow
   => IF response = "restart" → Go to step 1
   => Save as $CONFIRMED

6. IF $CONFIRMED = "customize":
   Ask: "What would you like to change? (or 'continue' to proceed)"
   - Add/remove components
   - Adjust skill type
   - Modify tool restrictions
   __WAIT_USER_RESPONSE__
   => IF response = "exit" → Exit workflow
   => IF response = "restart" → Go to step 1
   => IF response = "continue" → Go to step 7
   => Update plan accordingly

7. Create module skeleton:
   Run: `lola mod init $MODULE_NAME`
   Bash: cd to module directory
   "✅ Module skeleton created"

8. **Create Main Skill** (if needed):
   Ask: "What should I call the main skill? (default: $MODULE_NAME, or 'skip'/exit/restart)"
   __WAIT_USER_RESPONSE__
   => IF response = "exit" → Exit workflow
   => IF response = "restart" → Go to step 1
   => IF response = "skip" → Go to step 9
   => Save as $SKILL_NAME

   Run: `.lola/modules/lola-manager/scripts/create-skill.sh $SKILL_NAME "$MODULE_PURPOSE"`
   → Creates skill directory and SKILL.md with proper frontmatter
   Teach: "SKILL.md is the entry point. Description is critical for discovery!"

9. **Add Commands** (if needed):
   Ask: "What commands should this module provide? (comma-separated, 'none', 'skip', exit, or restart)"
   __WAIT_USER_RESPONSE__
   => IF response = "exit" → Exit workflow
   => IF response = "restart" → Go to step 1
   => IF response = "skip" or "none" → Go to step 10
   => Save as $COMMANDS

   For each command in $COMMANDS:
     Ask: "What does /$MODULE_NAME-$COMMAND do?"
     __WAIT_USER_RESPONSE__
     Create commands/$COMMAND.md from template
     Teach: "Commands use $ARGUMENTS for input, $1/$2 for positional args"

10. **Add Workflow Contexts** (if needed):
    Ask: "What workflow steps need separate context files? (list, 'none', 'skip', exit, or restart)"
    __WAIT_USER_RESPONSE__
    => IF response = "exit" → Exit workflow
    => IF response = "restart" → Go to step 1
    => IF response = "skip" or "none" → Go to step 11
    => Save as $CONTEXTS

    For each context in $CONTEXTS:
      Create context/$CONTEXT.context from template
      Include __WAIT_USER_RESPONSE__ markers
      Teach: "Context files enable progressive loading - only load when triggered!"

11. **Add Templates** (if needed):
    Ask: "What file templates does this need? (list, 'none', 'skip', exit, or restart)"
    __WAIT_USER_RESPONSE__
    => IF response = "exit" → Exit workflow
    => IF response = "restart" → Go to step 1
    => IF response = "skip" or "none" → Go to step 12
    => Save as $TEMPLATES

    For each template:
      Create templates/$TEMPLATE from template
      Use {{VARIABLE}} placeholders
      Teach: "Templates use {{PLACEHOLDERS}} that LLM substitutes with values"

12. **Add Scripts** (if needed):
    Ask: "What automation scripts does this need? (bash/python, list, 'none', 'skip', exit, or restart)"
    __WAIT_USER_RESPONSE__
    => IF response = "exit" → Exit workflow
    => IF response = "restart" → Go to step 1
    => IF response = "skip" or "none" → Go to step 13
    => Save as $SCRIPTS

    For each script:
      Create scripts/$SCRIPT (bash or python)
      Include --json flag support
      Chmod +x
      Teach: "Scripts handle heavy lifting - only output enters context!"

13. Update .lola/module.yml with all components:
    ```yaml
    type: lola/module
    version: 0.1.0
    description: $MODULE_PURPOSE
    skills: [$SKILL_NAME]
    commands: [$COMMANDS]
    ```

14. **Validate & Educate**:
    Run: `lola mod info $MODULE_NAME`
    Show complete structure

    "Your module follows Agent Skills best practices:
    - ✅ Progressive disclosure (metadata → instructions → resources)
    - ✅ Clear description with WHAT + WHEN
    - ✅ Cross-compatible (Claude Code, Cursor, Gemini)
    - ✅ Proper tool restrictions
    - ✅ Focused components"

15. **Generate README.md**:
    Read and execute `.lola/modules/lola-manager/context/readme.context`

16. Ask: "Add to Lola registry? (yes/no/exit/restart)"
    __WAIT_USER_RESPONSE__
    => IF response = "exit" → Exit workflow
    => IF response = "restart" → Go to step 1
    => IF response = "yes" → Run `lola mod add ./$MODULE_NAME`

17. Show next steps and celebrate:
    "Next steps:
    - Review README.md and customize examples
    - Flesh out SKILL.md instructions
    - Add examples to skills
    - Implement script logic
    - Test: lola install $MODULE_NAME -a claude-code

    🎉 Module created successfully!"
