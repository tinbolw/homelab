# Homelab
> [!NOTE]
> WIP as I test out infrastructure-as-code and migrate my existing homelab.
## Setup
Create an API Token on the Proxmox server
```bash
pveum user add terraform@pve

pveum role add Terraform -privs "VM.PowerMgmt,VM.GuestAgent.Unrestricted,Sys.Audit,Sys.AccessNetwork,VM.Config.Cloudinit,VM.Replicate,Pool.Allocate,SDN.Audit,Realm.Allocate,SDN.Use,Mapping.Modify,VM.Config.Memory,VM.GuestAgent.FileSystemMgmt,VM.Allocate,SDN.Allocate,VM.Console,VM.Clone,VM.Backup,Datastore.AllocateTemplate,VM.Snapshot,VM.Config.Network,Sys.Modify,VM.Snapshot.Rollback,VM.Config.Disk,Datastore.Allocate,VM.Config.CPU,VM.Config.CDROM,Group.Allocate,Datastore.Audit,VM.Migrate,VM.GuestAgent.FileWrite,Mapping.Use,Datastore.AllocateSpace,Sys.Syslog,VM.Config.Options,Pool.Audit,User.Modify,VM.Config.HWType,VM.Audit,Sys.PowerMgmt,VM.GuestAgent.Audit,Mapping.Audit,VM.GuestAgent.FileRead,Permissions.Modify"

pveum aclmod / -user terraform@pve -role Terraform

pveum user token add terraform@pve provider --privsep=0
```

Copy SSH ID to Proxmox node
```bash
ssh-copy-id root@<proxmox>
```
Enable snippets on the Proxmox server
## Usage

### OpenTofu

```bash
opentofu $ tofu init # Initialize providers
opentofu $ tofu validate # Validate the configuration
opentofu $ tofu plan # Preview infrastructure changes
opentofu $ tofu apply # Apply changes and generate the Ansible inventory
```

### Ansible

```bash
ansible $ ansible-inventory --graph # Show inventory groups and hosts
ansible $ ansible all -m ping # Check connectivity to all hosts
ansible $ ansible-playbook site.yml --check # Preview configuration changes
ansible $ ansible-playbook site.yml # Apply the configuration to all hosts
```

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