{
  users.users.tinbolw = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFdIRJmisyXDytJJARK5svrb7J/fpf/eCMYG7pg2Y+mY tinbolw@theearth"
    ];
  };

  security.sudo.wheelNeedsPassword = false;

  nix.settings.trusted-users = [
    "root"
    "tinbolw"
  ];
}
