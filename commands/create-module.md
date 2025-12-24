---
description: Create a new Lola module with intelligent workflow guidance
argument-hint: "[module-name]"
---

# Create Module Command

Create a new Lola module following best practices and intelligent pattern detection.

## Workflow

Follow the 5-step workflow defined in `./context/create.md`:

1. **Understand**: Collect module name and comprehensive description
   - If $1 is provided, use it as MODULE_NAME
   - Otherwise, ask user for module name
   - Validate name format
   - Ask for detailed description

2. **Analyze**: Run analysis script to detect pattern
   - Execute: `./scripts/analyze-request.sh --name NAME --description DESC --json`
   - Parse JSON output
   - Present recommended structure
   - Get user confirmation

3. **Generate**: Create content using AI
   - Generate skill description (WHAT + WHEN)
   - Create usage examples
   - Define use cases
   - Save to JSON files

4. **Build**: Run creation script
   - Execute: `./scripts/create-module.sh --plan PLAN --content CONTENT --output PATH`
   - Script creates all files and directories
   - Validates structure
   - Returns results

5. **Finalize**: Show results and next steps
   - Display created structure
   - Provide installation commands
   - Offer subtle suggestions
   - Clean up temporary files

## Usage Examples

**With module name**:
```
/lola-manager.create-module git-workflow
```

**Without module name** (will prompt):
```
/lola-manager.create-module
```

**With description as arguments**:
```
/lola-manager.create-module my-module provides git best practices and workflow guidance
```

## Notes

- Keep conversation natural and efficient
- Scripts handle file operations
- AI focuses on content generation
- 2-3 questions typical
- ~1-2 minutes to complete
