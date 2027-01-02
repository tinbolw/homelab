import os
import sys

from utils import get_declared_nixos_hosts, get_tofu_applied_addresses, run, tofu


def _ensure_opentofu_clean() -> None:
    """
    Throws if there are pending OpenTofu changes, or if `tofu plan` failed.
    """
    try:
        tofu("plan -input=false -detailed-exitcode")
    except SystemExit as error:
        reason = (
            "OpenTofu has pending changes"
            if error.code == 2
            else "OpenTofu plan failed"
        )
        print(f"{reason}. Stopping before rebuild.", file=sys.stderr)
        raise


def main() -> None:
    """
    Configures an OpenTofu VM with the corresponding NixOS VM configuration.

    Set `HOST=<hostname>` as an environment variable to target a specific host, or target all hosts
    by not setting that variable.

    Throws if there are pending OpenTofu changes, `tofu plan` failed, or if an invalid `HOST` is
    provided.
    """
    if len(sys.argv) < 2 or sys.argv[1] not in ("switch", "dry-build", "dry-activate"):
        raise SystemExit("Expected ACTION=switch, dry-build or dry-activate")
    action = sys.argv[1]
    options = os.getenv("NIX_SSHOPTS", "")
    os.environ["NIX_SSHOPTS"] = f"{options} -o StrictHostKeyChecking=accept-new".strip()

    declared_nixos_hosts = get_declared_nixos_hosts()
    _ensure_opentofu_clean()
    selected = os.getenv("HOST")
    if selected:
        declared_nixos_hosts = [selected]

    tofu_applied_addresses = get_tofu_applied_addresses()
    for host in declared_nixos_hosts:
        ip = tofu_applied_addresses.get(host)
        if not isinstance(ip, str) or not ip.strip():
            raise SystemExit(f"Missing or blank applied address for {host}")

    for host in declared_nixos_hosts:
        target = f"tinbolw@{tofu_applied_addresses[host]}"
        print(f"Running nixos-rebuild {action} for {host} on {target}", flush=True)
        run(
            "nixos-rebuild",
            action,
            "--flake",
            f"path:./nixos#{host}",
            "--target-host",
            target,
            "--sudo",
            capture=False,
        )


if __name__ == "__main__":
    main()
