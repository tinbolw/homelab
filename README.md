# Homelab
> [!NOTE]
> WIP as I test out infrastructure-as-code and migrate my existing homelab.
## Repository layout

```text
homelab/
├── ansible/
│   ├── group_vars/           Group-specific variables
│   ├── host_vars/            Host-specific variables
│   ├── roles/                Reusable configuration
└── opentofu/
    ├── ansible.tofu          Ansible OpenTofu configuration
    ├── images.tofu           OS images
    ├── main.tofu             OpenTofu and provider configuration
    ├── templates.tofu        VM templates
    ├── variables.tofu        Input variables
    └── vms.tofu              Virtual machines
```
<!-- TODO Add frequently used commands, and proxmox setup instructions (adding terraform user, enabling snippets, etc) -->