#!/bin/bash
set -eu

# Source this file to populate "$@" with all local NixOS host names.
selected_host=${HOST:-}
# Validate every configuration, even when rebuilding only one host.
set --
selected_found=false
for config in nixos/hosts/*/configuration.nix; do
    [ -f "$config" ] || continue
    host=${config%/*}
    host=${host##*/}
    if [ "$host" = "$selected_host" ]; then
        selected_found=true
    fi
    case "$host" in
        *[!a-zA-Z0-9-]*) echo "Invalid hostname: $host" >&2; exit 1 ;;
    esac
    set -- "$@" "$host"
done

if [ -n "$selected_host" ] && [ "$selected_found" = false ]; then
    echo "Unknown host: $selected_host" >&2
    exit 1
fi

if [ "$#" -eq 0 ]; then
    echo "No NixOS hosts to configure"
    exit 0
fi

# Check output names without evaluating each guest's system configuration.
outputs=$(nix --extra-experimental-features 'nix-command flakes' eval --json \
    'path:./nixos#nixosConfigurations' --apply builtins.attrNames)
for host in "$@"; do
    if [ "$host" = template ]; then
        echo "nixosConfigurations.template is reserved for the image" >&2
        exit 1
    fi
    if ! printf '%s' "$outputs" | jq -e --arg host "$host" 'index($host) != null' >/dev/null; then
        echo "Missing flake output: nixosConfigurations.$host" >&2
        exit 1
    fi
done
