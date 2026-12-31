#!/bin/bash
set -eu

. ./scripts/nixos-hosts.sh

echo "Checking managed VMs in OpenTofu state..."
resources=$(sops exec-env --same-process opentofu/secrets.yaml 'tofu -chdir=opentofu state list')
for host in "$@"; do
    resource="proxmox_virtual_environment_vm.nixos[\"$host\"]"
    if ! printf '%s\n' "$resources" | grep -Fxq "$resource"; then
        echo "VM missing from OpenTofu state: $host" >&2
        exit 1
    fi
done
