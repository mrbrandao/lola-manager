# Create Module Workflow

Simplified 5-step workflow for creating new Lola modules.

## Overview

This workflow follows a clear division of labor: AI handles conversation and content generation, scripts handle file operations and validation.

## Prerequisites

Ensure you're in the lola-manager module directory or have access to its scripts.

## Workflow Steps

### Step 1: Understand Requirements (AI-led)

**Goal**: Gather module name and comprehensive description

1. **Ask for module name** (if not provided in command arguments)
   - Prompt: "What's the name of your module? (use lowercase-with-hyphens)"
   - Save response as `MODULE_NAME`

2. **Validate name** using script:
   ```bash
   ./scripts/common.sh validate_module_name "$MODULE_NAME"
   ```
   - If validation fails, explain error and ask again
   - If valid, proceed

3. **Ask for module description**:
   - Prompt: "What does this module do? Describe its purpose and all capabilities in detail."
   - Encourage comprehensive answer (features, use cases, workflows)
   - Save response as `MODULE_DESCRIPTION`

### Step 2: Analyze & Plan (Script-led)

**Goal**: Use script to detect pattern and recommend structure

1. **Run analysis script**:
   ```bash
   MODULE_ROOT=$(cd "$(dirname "$0")/.." && pwd)
   PLAN_JSON=$(bash "$MODULE_ROOT/scripts/analyze-request.sh" \
     --name "$MODULE_NAME" \
     --description "$MODULE_DESCRIPTION" \
     --json)
   ```

2. **Parse JSON output** to extract:
   - `pattern`: simple|reference|workflow|automation
   - `components`: skill, commands, contexts, templates, scripts, agents
   - `allowed_tools`: array of tools
   - `rationale`: explanation

3. **Present plan to user naturally**:
   ```
   Based on your description, I recommend:

   📦 Module: {MODULE_NAME}
   🎯 Pattern: {pattern}
   📝 Rationale: {rationale}

   Components to create:
   - Skill: Yes
   {if commands} - Commands: {command list}{/if}
   {if contexts} - Workflows: {context list}{/if}
   {if templates} - Templates: {template list}{/if}
   {if scripts} - Scripts: {script list}{/if}
   {if agents} - Agents: {agent list}{/if}

   Allowed Tools: {allowed_tools}

   Ready to create this module? (yes/customize/no)
   ```

4. **Handle response**:
   - **yes**: Proceed to Step 3
   - **customize**: Ask what to change, update plan, show again
   - **no**: Exit workflow

### Step 3: Generate Content (AI-creative)

**Goal**: AI generates complete SKILL.md file content

1. **Generate complete SKILL.md content** as a single string:
   - Include frontmatter (---\nname: MODULE_NAME\ndescription: ...\nallowed-tools: ...\n---)
   - Include skill title (# MODULE_NAME Skill)
   - Add comprehensive description
   - Add "When to Use" section with bullet points
   - Add examples section with concrete use cases
   - Add any pattern-specific sections (workflows, best practices, etc.)
   - Use proper markdown formatting
   - Escape newlines as `\n` in JSON

2. **Optional: Generate README content** (can use template default):
   - Installation instructions
   - Usage examples
   - License

3. **Create content JSON file**:
   ```bash
   cat > /tmp/module-content.json <<EOF
   {
     "skill_content": "---\nname: $MODULE_NAME\ndescription: ...\n---\n\n# $MODULE_NAME Skill\n\n...",
     "readme_content": "# $MODULE_NAME\n\n..."
   }
   EOF
   ```

4. **Save plan JSON file**:
   ```bash
   echo "$PLAN_JSON" > /tmp/module-plan.json
   ```

**Note**: The LLM generates complete file content, the script just writes it. This is simpler and gives full control over structure and formatting.

### Step 4: Build Module (Script-driven)

**Goal**: Script creates all files and structure

1. **Determine output path**:
   - Ask: "Where should I create the module? (default: ./MODULE_NAME)"
   - If user provides path, use it
   - Otherwise use `./$MODULE_NAME`
   - Save as `OUTPUT_PATH`

2. **Run module creation script**:
   ```bash
   RESULT_JSON=$(bash "$MODULE_ROOT/scripts/create-module.sh" \
     --plan /tmp/module-plan.json \
     --content /tmp/module-content.json \
     --output "$OUTPUT_PATH" \
     --json)
   ```

3. **Parse result**:
   - Extract: `success`, `module_path`, `files_created`, `validation`
   - If `success` is false, show error and exit
   - If successful, proceed to Step 5

### Step 5: Finalize & Guide (AI-education)

**Goal**: Show results and guide next steps subtly

1. **Show created structure**:
   ```
   ✓ Module created successfully!

   Location: {module_path}
   Pattern: {pattern}
   Files created: {count}
   Validation: {validation status}

   Structure:
   {list files_created with tree-like formatting}
   ```

2. **Explain next steps** (brief, no lecturing):
   ```
   Next steps:

   1. Review the module:
      cd {module_name}
      cat skills/*/SKILL.md

   2. Add to Lola registry:
      lola mod add .

   3. Install to your assistant:
      lola install {module_name} -a claude-code

   4. Test it out!
   ```

3. **Subtle suggestions** (max 2):
   - If automation pattern: "Consider adding example templates in templates/"
   - If workflow pattern: "You may want to expand context/{workflow}.md with detailed steps"
   - Keep it brief and optional

4. **Clean up temp files**:
   ```bash
   rm -f /tmp/module-plan.json /tmp/module-content.json
   ```

## Error Handling

- **Script errors**: Show user-friendly message, suggest checking logs
- **Validation failures**: Explain specific issue, offer to retry
- **User cancellation**: Clean up temp files, exit gracefully

## Control Commands

At any step, user can say:
- "stop" / "cancel": Exit workflow, clean up
- "restart": Start over from Step 1
- "back": Go to previous step (if applicable)

## Notes

- Keep conversation natural and efficient
- Don't repeat information user already provided
- Scripts handle all file operations
- AI focuses on understanding intent and generating content
- Guide subtly, don't lecture
- This workflow exemplifies what it teaches
