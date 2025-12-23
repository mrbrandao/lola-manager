---
description: Create a new Lola module with intelligent workflow guidance
argument-hint: "[module-name]"
---

Locate and execute the create module workflow:

**IF** file exists at `.lola/modules/lola-manager/context/create.md`:
   => Read and execute

**ELIF** file exists at `~/.lola/modules/lola-manager/context/create.md`:
   => Read and execute

**IF** user provided module name as $1:
   => Use $1 when workflow asks for module name

Follow the workflow strictly, including all wait points and validation steps.
