import json
import os
import re
import subprocess
import sys
from glob import glob
from pathlib import Path


def run(*args: str, stdin: str | None = None, capture: bool = True) -> str:
    try:
        result = subprocess.run(
            args,
            input=stdin,
            text=True,
            check=True,
            stdout=subprocess.PIPE if capture else None,
        )
    except subprocess.CalledProcessError as error:
        if error.stdout:
            print(error.stdout.rstrip("\n"), file=sys.stderr)
        raise SystemExit(error.returncode) from None
    except OSError as error:
        raise SystemExit(str(error)) from None
    return result.stdout or ""


def tofu(command: str, stdin: str | None = None) -> str:
    """
    Runs: sops exec-env --same-process opentofu/secrets.yaml tofu -chdir=opentofu `command`
    """
    return run(
        "sops",
        "exec-env",
        "--same-process",
        "opentofu/secrets.yaml",
        f"tofu -chdir=opentofu {command}",
        stdin=stdin,
    )


def get_tofu_applied_addresses() -> dict[str, str]:
    """
    Returns a dictionary of last applied OpenTofu VM hostnames mapped to their IP addresses
    """
    return json.loads(tofu("output -json nixos_addresses"))


def get_declared_nixos_hosts() -> list[str]:
    """
    Returns a list of VM hostnames that have a declared NixOS configuration.

    Throws if any VM file name is invalid, or is missing from the flake.

    Validates every host, even when HOST selects a single rebuild.
    """
    hosts = []
    for filename in sorted(glob("nixos/hosts/*/configuration.nix")):
        config = Path(filename)
        if not config.is_file():
            continue
        host = config.parent.name
        if not re.fullmatch(r"[a-zA-Z0-9-]+", host):
            raise SystemExit(f"Invalid hostname: {host}")
        hosts.append(host)

    selected = os.getenv("HOST")
    if selected and selected not in hosts:
        raise SystemExit(f"Unknown host: {selected}")
    if not hosts:
        print("No NixOS hosts to configure")
        raise SystemExit(0)

    # Evaluate only output names, without building guest configurations.
    outputs = json.loads(
        run(
            "nix",
            "--extra-experimental-features",
            "nix-command flakes",
            "eval",
            "--json",
            "path:./nixos#nixosConfigurations",
            "--apply",
            "builtins.attrNames",
        )
    )
    for host in hosts:
        if host == "template":
            raise SystemExit("nixosConfigurations.template is reserved for the image")
        if host not in outputs:
            raise SystemExit(f"Missing flake output: nixosConfigurations.{host}")
    return hosts
