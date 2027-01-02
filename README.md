# Homelab
Homelab infrastructure as code

> [!NOTE]
> WIP as I test out IaC and migrate my existing homelab.
## Setup
Create an API Token on the Proxmox server for OpenTofu
```bash
pveum user add terraform@pve

pveum role add Terraform -privs "\
    Datastore.Allocate,\
    Datastore.AllocateSpace,\
    Datastore.AllocateTemplate,\
    SDN.Use,\
    VM.Allocate,\
    VM.Audit,\
    VM.Clone,\
    VM.Config.CDROM,\
    VM.Config.CPU,\
    VM.Config.Cloudinit,\
    VM.Config.Disk,\
    VM.Config.HWType,\
    VM.Config.Memory,\
    VM.Config.Network,\
    VM.Config.Options,\
    VM.GuestAgent.Audit,\
    VM.PowerMgmt"

pveum aclmod / -user terraform@pve -role Terraform

pveum user token add terraform@pve provider --privsep=0
```
Generate an `age` key for the dev container, and for at least one backup host.
```bash
devcontainer $ age-keygen -o ~/.config/sops/age/keys.txt
```

From a trusted host, add new `age` keys to `TRUSTED_AGE_KEYS` in [`generate-sops-yaml.py`](scripts/generate-sops-yaml.py#L6), and any new host SSH keys to [`users.nix`](nixos/modules/common/users.nix). Run `make generate-sops-yaml` to regenerate `.sops.yaml`.

## Usage

### Make

```bash
homelab $ make build-nixos-image                # Build NixOS QCOW2 template image
homelab $ make check-declared-nixos-hosts       # Verify each NixOS host has an IP declared in OpenTofu
homelab $ make provision                        # Apply OpenTofu VM configuration
homelab $ make check-managed-nixos-hosts        # Verify each NixOS VM exists in OpenTofu state
homelab $ make generate-sops-yaml               # Regenerate .sops.yaml from user and host keys
homelab $ make update-keys                      # Run 'sops updatekeys' on all 'secrets.yaml' in the repository
homelab $ make configure-nixos                  # Apply NixOS configuration to all VMs
homelab $ make configure-nixos HOST=<hostname>  # Apply NixOS configuration to a specific VM
homelab $ make deploy                           # Build the image, check declarations, provision VMs, regenerate .sops.yaml, and configure NixOS
```

### OpenTofu

```bash
opentofu $ sops exec-env secrets.yaml 'tofu init'                                                                            # Initialize providers
opentofu $ sops exec-env secrets.yaml 'tofu validate'                                                                        # Validate the configuration
opentofu $ sops exec-env secrets.yaml 'tofu plan'                                                                            # Preview infrastructure changes
opentofu $ sops exec-env secrets.yaml 'tofu apply'                                                                           # Apply changes
opentofu $ sops exec-env secrets.yaml 'tofu destroy -target=proxmox_virtual_environment_vm.nixos'                            # Destroy all cloned NixOS VMs
opentofu $ sops exec-env secrets.yaml "tofu destroy -target='proxmox_virtual_environment_vm.nixos[\"test-opentofu-nginx\"]'" # Destroy the NGINX VM
```
### Secrets
> [!IMPORTANT]
> Add `age` keys to `TRUSTED_AGE_KEYS` in [`generate-sops-yaml.py`](scripts/generate-sops-yaml.py#L6). Manual edits to `.sops.yaml` are overwritten when it is regenerated.
```bash
homelab $ make generate-sops-yaml               # Regenerate .sops.yaml from user and host keys
homelab $ sops updatekeys path/to/secrets.yaml  # Update secrets after VM or key changes
```

## Repository layout

```text
homelab/
├── nixos/
│   ├── flake.nix
│   ├── hosts/          Host-specific configuration
│   └── modules/        Reusable configuration
│       ├── common/     Global configuration
│       └── programs/
├── opentofu/
│   ├── images.tofu     OS images
│   ├── main.tofu       OpenTofu configuration
│   ├── secrets.yaml
│   ├── templates.tofu  VM templates
│   ├── variables.tofu  Input variables
│   └── vms.tofu        Virtual machines
└── scripts/            Helper scripts
```
