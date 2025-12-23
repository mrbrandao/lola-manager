---
name: {{SKILL_NAME}}
description: {{SKILL_DESCRIPTION}}
{{ALLOWED_TOOLS}}
---

# {{SKILL_TITLE}}

Interactive workflow skill for {{PURPOSE}}.

## Triggers

Monitor user messages for these phrases and load the appropriate context:

- "{{TRIGGER_PHRASE_1}}" => Load `.lola/modules/{{MODULE_NAME}}/context/{{CONTEXT_FILE_1}}.context`
- "{{TRIGGER_PHRASE_2}}" => Load `.lola/modules/{{MODULE_NAME}}/context/{{CONTEXT_FILE_2}}.context`

## Workflow Execution Rules

1. Load and execute the appropriate .context file
2. Follow step-by-step instructions strictly
3. Wait for user confirmation at `__WAIT_USER_RESPONSE__` markers
4. Execute bash commands as instructed
5. Use templates from `.lola/modules/{{MODULE_NAME}}/templates/` when generating files
6. Maintain workflow state using variables ($VAR_NAME)

## Available Workflows

- **{{WORKFLOW_1}}**: {{WORKFLOW_DESCRIPTION_1}}
- **{{WORKFLOW_2}}**: {{WORKFLOW_DESCRIPTION_2}}
