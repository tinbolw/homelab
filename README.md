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

## Usage

### Make

```bash
homelab $ make build-nixos-image                # Build NixOS QCOW2 template image
homelab $ make provision                        # build-nixos-image, and apply OpenTofu VM configuration
homelab $ make configure-nixos                  # Apply NixOS configuration to all VMs
homelab $ make configure-nixos HOST=<hostname>  # Apply NixOS configuration to specific VM
homelab $ make deploy                           # build-nixos-image, provision, and configure-nixos
```

### OpenTofu

```bash
opentofu $ tofu init                                                                           # Initialize providers
opentofu $ tofu validate                                                                       # Validate the configuration
opentofu $ tofu plan                                                                           # Preview infrastructure changes
opentofu $ tofu apply                                                                          # Apply changes
opentofu $ tofu destroy -target=proxmox_virtual_environment_vm.nixos                           # Destroy all cloned NixOS VMs
opentofu $ tofu destroy -target='proxmox_virtual_environment_vm.nixos["test-opentofu-nginx"]'  # Destroy the NGINX VM
```

## Repository layout

```text
homelab/
├── nixos/
│   ├── flake.nix
│   ├── hosts/          Host-specific configuration
│   └── modules/        Reusable configuration
│       └── common/     Global configuration
└── opentofu/
    ├── images.tofu     OS images
    ├── main.tofu       OpenTofu configuration
    ├── templates.tofu  VM templates
    ├── variables.tofu  Input variables
    └── vms.tofu        Virtual machines
```