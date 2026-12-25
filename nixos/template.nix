{ modulesPath, ... }:
{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
    ./modules/common.nix
  ];

  # Proxmox presents the first VirtIO SCSI disk as /dev/sda.
  boot.loader.grub.device = "/dev/sda";
  boot.growPartition = true;
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
    autoResize = true;
  };

  networking.useDHCP = true;

  system.stateVersion = "26.11";
}
