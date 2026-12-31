#!/bin/bash
set -eu

. ./scripts/nixos-hosts.sh

echo "Checking declared NixOS VMs..."
declared=$(printf '%s\n' 'jsonencode(local.nixos_hosts)' | sops exec-env --same-process opentofu/secrets.yaml 'tofu -chdir=opentofu console')
addresses=$(printf '%s' "$declared" | jq -ce 'fromjson | map_values(.ip)')

for host in "$@"; do
    if ! printf '%s' "$addresses" | jq -e --arg host "$host" '.[$host] | strings | length > 0' >/dev/null; then
        echo "No VM with an IP declared in OpenTofu for $host" >&2
        exit 1
    fi
done
