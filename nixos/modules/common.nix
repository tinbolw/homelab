{
  imports = [
    ./users.nix
    ./ssh.nix
  ];

  services.qemuGuest.enable = true;
}
