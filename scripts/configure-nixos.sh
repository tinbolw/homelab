#!/bin/sh
set -eu

export NIX_SSHOPTS="${NIX_SSHOPTS:+$NIX_SSHOPTS }-o StrictHostKeyChecking=accept-new"

action=$1

case "$action" in
    switch|dry-build|dry-activate) ;;
    *)
        echo "Expected ACTION=switch, dry-build or dry-activate" >&2
        exit 1
        ;;
esac

. ./scripts/nixos-hosts.sh

# Require clean plan for consistency
plan_output=$(tofu -chdir=opentofu plan -input=false -detailed-exitcode) || {
    status=$?
    printf '%s\n' "$plan_output" >&2
    if [ "$status" -eq 2 ]; then
        echo "OpenTofu has pending changes. Stopping before rebuild." >&2
    else
        echo "OpenTofu plan failed. Stopping before rebuild." >&2
    fi
    exit "$status"
}
unset plan_output

addresses=$(tofu -chdir=opentofu output -json nixos_addresses)

for host in "$@"; do
    [ -z "$selected_host" ] || [ "$host" = "$selected_host" ] || continue
    ip=$(printf '%s' "$addresses" | jq -er --arg host "$host" '.[$host]')
    target="tinbolw@$ip"

    echo "Running nixos-rebuild $action for $host on $target"
    nixos-rebuild "$action" \
        --flake "path:./nixos#$host" \
        --target-host "$target" \
        --sudo
done
