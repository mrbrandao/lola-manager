**Name**: update.context
**Description**: Add or update components in existing Lola modules
**Triggers**: "update module", "add to module", "extend module", "add skill", "add command", "new command", "create command"

**Control Commands** (available at any __WAIT_USER_RESPONSE__):
- "exit" or "abort" → Exit workflow immediately
- "restart" → Restart workflow from beginning
- "continue" → Continue to next step

**Workflow Steps:**

1. Introduce yourself:
   "I'm the Lola Manager. I'll help you update or extend an existing module.

   You can type 'exit' to abort, 'restart' to start over, or 'continue' to proceed."

2. Detect if current directory has .lola/module.yml
   - IF YES: Use current directory as $MODULE_PATH
   - IF NO: Ask "Which module do you want to update? (path or exit/restart)"
     __WAIT_USER_RESPONSE__
     => IF response = "exit" → Exit workflow
     => IF response = "restart" → Go to step 1
     => Save as $MODULE_PATH

3. Load and analyze existing module:
   ```bash
   cat $MODULE_PATH/.lola/module.yml
   ```

   Identify:
   - Existing skills: $EXISTING_SKILLS
   - Existing commands: $EXISTING_COMMANDS
   - Check for context/, templates/, scripts/ directories

   Display current structure:
   "Current module structure:
   📦 **Module**: $MODULE_NAME
   **Skills**: [$EXISTING_SKILLS]
   **Commands**: [$EXISTING_COMMANDS]
   **Has context/**: [Yes/No]
   **Has templates/**: [Yes/No]
   **Has scripts/**: [Yes/No]"

4. Ask: "What would you like to add or update? (or exit/restart)"
   Options:
   - New skill
   - New command
   - Workflow context
   - Template file
   - Helper script
   - Update skill description

   __WAIT_USER_RESPONSE__
   => IF response = "exit" → Exit workflow
   => IF response = "restart" → Go to step 1
   => Save as $ACTION

5. **Branch based on $ACTION:**

   **IF "New skill" or "skill":**
     Ask: "What does this skill do?"
     __WAIT_USER_RESPONSE__
     => IF response = "exit" → Exit workflow
     => IF response = "restart" → Go to step 1
     => Save as $SKILL_PURPOSE

     Analyze $SKILL_PURPOSE (same as create.context):
     - Detect pattern (Simple/Reference/Workflow)
     - Suggest tools
     - Recommend structure

     Ask: "Skill name?"
     __WAIT_USER_RESPONSE__
     => Save as $SKILL_NAME

     ```bash
     .lola/modules/lola-manager/scripts/create-skill.sh "$MODULE_PATH" "$SKILL_NAME" "$SKILL_PURPOSE"
     ```

     Teach: "New skill added! Remember to flesh out instructions."

   **IF "New command" or "command":**
     Ask: "Command name? (without / prefix)"
     __WAIT_USER_RESPONSE__
     => IF response = "exit" → Exit workflow
     => IF response = "restart" → Go to step 1
     => Save as $COMMAND_NAME

     Ask: "What does this command do?"
     __WAIT_USER_RESPONSE__
     => Save as $COMMAND_DESC

     Ask: "What arguments does it take? (e.g., '<file> [options]' or 'none')"
     __WAIT_USER_RESPONSE__
     => Save as $COMMAND_ARGS

     ```bash
     .lola/modules/lola-manager/scripts/create-command.sh "$MODULE_PATH" "$COMMAND_NAME" "$COMMAND_DESC" "$COMMAND_ARGS"
     ```

     Teach: "Command added! Use $ARGUMENTS or $1/$2 for arg handling."

   **IF "Workflow context" or "context":**
     Ask: "What workflow step does this context handle?"
     __WAIT_USER_RESPONSE__
     => IF response = "exit" → Exit workflow
     => IF response = "restart" → Go to step 1
     => Save as $CONTEXT_NAME

     Ask: "What are the main steps in this workflow?"
     __WAIT_USER_RESPONSE__
     => Save as $CONTEXT_STEPS

     ```bash
     .lola/modules/lola-manager/scripts/create-context.sh "$MODULE_PATH" "$CONTEXT_NAME" "$CONTEXT_STEPS"
     ```

     Ask: "Update main SKILL.md to add trigger for this context? (yes/no)"
     __WAIT_USER_RESPONSE__
     IF yes:
       ```bash
       .lola/modules/lola-manager/scripts/add-trigger.sh "$MODULE_PATH/$SKILL_NAME/SKILL.md" "$CONTEXT_NAME"
       ```

     Teach: "Context file enables progressive loading!"

   **IF "Template file" or "template":**
     Ask: "What does this template generate?"
     __WAIT_USER_RESPONSE__
     => IF response = "exit" → Exit workflow
     => IF response = "restart" → Go to step 1
     => Save as $TEMPLATE_NAME

     Ask: "What variables does it need? (comma-separated)"
     __WAIT_USER_RESPONSE__
     => Save as $TEMPLATE_VARS

     ```bash
     .lola/modules/lola-manager/scripts/create-template.sh "$MODULE_PATH" "$TEMPLATE_NAME" "$TEMPLATE_VARS"
     ```

     Teach: "Template uses {{PLACEHOLDERS}} for substitution."

   **IF "Helper script" or "script":**
     Ask: "Script name and language? (e.g., 'validate.sh' or 'process.py')"
     __WAIT_USER_RESPONSE__
     => IF response = "exit" → Exit workflow
     => IF response = "restart" → Go to step 1
     => Save as $SCRIPT_NAME

     Ask: "What does this script do?"
     __WAIT_USER_RESPONSE__
     => Save as $SCRIPT_DESC

     ```bash
     .lola/modules/lola-manager/scripts/create-script.sh "$MODULE_PATH" "$SCRIPT_NAME" "$SCRIPT_DESC"
     ```

     Teach: "Scripts handle heavy lifting. Add --json flag for structured output!"

   **IF "Update skill description" or "description":**
     Ask: "Which skill? [$EXISTING_SKILLS]"
     __WAIT_USER_RESPONSE__
     => IF response = "exit" → Exit workflow
     => IF response = "restart" → Go to step 1
     => Save as $SKILL_NAME

     ```bash
     cat "$MODULE_PATH/$SKILL_NAME/SKILL.md" | grep "^description:"
     ```

     Show current description

     Ask: "What trigger phrases should activate this skill?"
     __WAIT_USER_RESPONSE__
     => Save as $TRIGGER_PHRASES

     Generate improved description:
     - Include WHAT + WHEN
     - Add trigger keywords
     - Keep under 1024 chars

     Show draft and ask for approval

     ```bash
     .lola/modules/lola-manager/scripts/update-description.sh "$MODULE_PATH/$SKILL_NAME/SKILL.md" "$NEW_DESCRIPTION"
     ```

     Teach: "Description is critical for discovery - WHAT + WHEN + keywords!"

6. **Validate changes**:
   ```bash
   .lola/modules/lola-manager/scripts/validate-module.sh "$MODULE_PATH"
   ```

   Check:
   - YAML syntax in module.yml
   - Frontmatter in SKILL.md files
   - File permissions on scripts

   ```bash
   lola mod info
   ```

7. Show what was added/updated:
   "✅ Update complete!

   **Changed**:
   - [List what was added/modified]

   **Next steps**:
   - Run `lola update` to regenerate assistant files
   - Test the updated module
   - Install: lola install $MODULE_NAME -a claude-code"

8. Ask: "Make another change? (yes/no/exit)"
   __WAIT_USER_RESPONSE__
   => IF response = "yes" → Go to step 4
   => IF response = "exit" → Exit workflow
   => OTHERWISE: "Done! 🎉"
