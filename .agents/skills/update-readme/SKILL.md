---
name: update-readme
description: Update the homelab README when asked to document repository layout, setup, or usage changes.
---

# Update the README

1. Update the "Repository Layout" section in the README according to the following constraints:
    - Add new files and folders according to the following constraints:
        - Only add files related to infrastructure definitions. Ignore obvious files such as `.gitignore` and `README.md`, and generated files such as `.terraform.lock.hcl`.
        - Limit the granularity of added items to infrastructure, not individual hosts or tasks. For example, document `ansible/group_vars`, but not `ansible/group_vars/*`.
    - Do not edit existing comments.
    - Do not add new comments.