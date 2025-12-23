**Name**: readme.context
**Description**: Generates comprehensive README.md following man page format
**Triggers**: Called from create.context or update.context

**Control Commands** (available at any __WAIT_USER_RESPONSE__):
- "exit" or "abort" → Exit workflow immediately
- "restart" → Restart workflow from beginning
- "continue" → Continue to next step

**Workflow Steps:**

1. Announce: "Generating comprehensive README.md following man page format..."

2. Analyze module structure:
   ```bash
   tree -L 2 -I '__pycache__|*.pyc|.git'
   ```

3. Generate README.md:
   ```bash
   .lola/modules/lola-manager/scripts/generate-readme.sh .
   ```

4. Teach: "README follows man page format (NAME, SYNOPSIS, DESCRIPTION, STRUCTURE, EXAMPLES, FILES, INSTALLATION). This provides consistent, professional documentation helping users understand what the module does, how to install it, and how to use it."
