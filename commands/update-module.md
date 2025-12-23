---
description: Add or update components in an existing Lola module
argument-hint: "[module-path]"
---

Locate and execute the update module workflow:

**IF** file exists at `.lola/modules/lola-manager/context/update.context`:
   => Read and execute that file

**ELIF** file exists at `~/.lola/modules/lola-manager/context/update.context`:
   => Read and execute that file

**IF** user provided module path as $1:
   => Use $1 as the module to update

Follow the workflow strictly, including all wait points and component creation steps.
