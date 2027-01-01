---
name: update-docs
description: Update the homelab documentation when asked to document repository layout, setup, or usage changes.
---

# Update README.md

1. For the README, only make the changes below, and nothing more.
2. Update the "Repository Layout" section in the README according to the following constraints:
    - Add new files and folders according to the following constraints:
        - Only add files related to infrastructure definitions. Ignore obvious files such as `.gitignore` and `README.md`, and generated files such as `.terraform.lock.hcl`.
        - Limit the granularity of added items to infrastructure, not individual hosts or tasks. For example, document `nixos/hosts`, but not `nixos/hosts/*`.
    - Do not edit existing comments.
    - Do not add new comments.
3. Add any missing make targets to the "Make" section in the README according to the following constraints:
    - Do not edit existing comments.
    - Do not add new comments.

# Update NETWORK.md

1. For NETWORK.md, only make the changes below, and nothing more.
2. Update the homelab table to reflect currently defined VM hosts' hostnames and the last three digits of their IP addresses.