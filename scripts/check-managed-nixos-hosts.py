from utils import get_declared_nixos_hosts, tofu


def main() -> None:
    """
    Throws if any declared NixOS VM configuration does not have a corresponding VM in OpenTofu
    state.

    Does not check the other direction, namely if any VM in OpenTofu state does not have a
    corresponding NixOS VM configuration.
    """
    declared_nixos_hosts = get_declared_nixos_hosts()
    print(
        "Checking declared NixOS VM configurations against currently managed OpenTofu VMs...",
        flush=True,
    )
    resources = set(tofu("state list").splitlines())
    for host in declared_nixos_hosts:
        if f'proxmox_virtual_environment_vm.nixos["{host}"]' not in resources:
            raise SystemExit(f"VM missing from OpenTofu state: {host}")


if __name__ == "__main__":
    main()
