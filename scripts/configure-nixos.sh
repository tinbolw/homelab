#!/bin/bash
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
plan_output=$(sops exec-env --same-process opentofu/secrets.yaml 'tofu -chdir=opentofu plan -input=false -detailed-exitcode') || {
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

if [ -n "$selected_host" ]; then
    set -- "$selected_host"
fi

# Validate the entire selection against one applied inventory before rebuilding.
addresses=$(sops exec-env --same-process opentofu/secrets.yaml 'tofu -chdir=opentofu output -json nixos_addresses')
for host in "$@"; do
    if ! printf '%s' "$addresses" | jq -e --arg host "$host" '.[$host] | strings | test("\\S")' >/dev/null; then
        echo "Missing or blank applied address for $host" >&2
        exit 1
    fi
done

for host in "$@"; do
    ip=$(printf '%s' "$addresses" | jq -er --arg host "$host" '.[$host]')
    target="tinbolw@$ip"

    echo "Running nixos-rebuild $action for $host on $target"
    nixos-rebuild "$action" \
        --flake "path:./nixos#$host" \
        --target-host "$target" \
        --sudo
done
