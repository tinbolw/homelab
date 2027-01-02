import json

from utils import get_declared_nixos_hosts, tofu


def main() -> None:
    """
    Throws if any declared NixOS VM configuration does not have a corresponding VM declaration in
    OpenTofu.

    Does not check the other direction, namely if any OpenTofu VM declaration does not have a
    corresponding NixOS VM configuration.
    """
    declared_nixos_hosts = get_declared_nixos_hosts()
    print(
        "Checking declared NixOS VM configurations against declared OpenTofu VMs...",
        flush=True,
    )
    declared_opentofu_hosts = tofu("console", stdin="jsonencode(local.nixos_hosts)\n")
    # The console returns the JSON document as a quoted string.
    inventory = json.loads(json.loads(declared_opentofu_hosts))
    for host in declared_nixos_hosts:
        ip = inventory.get(host, {}).get("ip")
        if not isinstance(ip, str) or not ip.strip():
            raise SystemExit(f"No VM with an IP declared in OpenTofu for {host}")


if __name__ == "__main__":
    main()
