#!/bin/sh
set -eu

export NIX_SSHOPTS="${NIX_SSHOPTS:+$NIX_SSHOPTS }-o StrictHostKeyChecking=accept-new"

action=$1
hosts=${HOST:-}

case "$action" in
    switch|dry-build|dry-activate) ;;
    *)
        echo "Expected ACTION=switch, dry-build or dry-activate" >&2
        exit 1
        ;;
esac

case "$hosts" in
    *[!a-zA-Z0-9-]*)
        echo "Invalid HOST" >&2
        exit 1
        ;;
esac

addresses=$(tofu -chdir=opentofu output -json nixos_addresses)

# Without HOST, configure every host in the applied inventory.
if [ -z "$hosts" ]; then
    hosts=$(printf '%s' "$addresses" | jq -r '
        keys[] |
        if test("^[a-zA-Z0-9-]+$") then .
        else error("Invalid hostname")
        end
    ')
fi

if [ -z "$hosts" ]; then
    echo "No NixOS hosts to configure"
    exit 0
fi

for host in $hosts; do
    if [ ! -f "nixos/hosts/$host/configuration.nix" ]; then
        echo "Unknown host: $host" >&2
        exit 1
    fi

    ip=$(printf '%s' "$addresses" | jq -er --arg host "$host" '
        .[$host] // error("No applied address for " + $host)
    ')
    target="tinbolw@$ip"

    echo "Running nixos-rebuild $action for $host on $target"
    nixos-rebuild "$action" \
        --flake "path:./nixos#$host" \
        --target-host "$target" \
        --sudo
done
