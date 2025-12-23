---
Name: {{CONTEXT_NAME}}.context
**Description**: {{CONTEXT_DESCRIPTION}}
**Triggers**: "{{TRIGGER_PHRASES}}"
---

**Control Commands** (available at any __WAIT_USER_RESPONSE__):
- "stop" or "abort" → Abort workflow immediately
- "restart" → Restart workflow from beginning
- "continue" → Continue to next step

## Workflow

1. {{STEP_1_DESCRIPTION}}
   __WAIT_USER_RESPONSE__
   => IF response = "stop" → Exit workflow
   => IF response = "restart" → Go to step 1
   => Save response as ${{VARIABLE_NAME_1}}

2. {{STEP_2_DESCRIPTION}}
   ```bash
   {{BASH_COMMAND}}
   ```
   => Process output

3. {{STEP_3_DESCRIPTION}}
   Create file: {{FILE_PATH}}
   Populate from template: {{TEMPLATE_PATH}}

4. Validate:
   - Check {{VALIDATION_1}}
   - Verify {{VALIDATION_2}}

5. Completion message with next steps
