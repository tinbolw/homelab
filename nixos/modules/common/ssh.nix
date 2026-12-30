{ config, pkgs, ... }:
{
  services.openssh = {
    enable = true;
    hostKeys = [
      {
        type = "ed25519";
        path = "/etc/ssh/ssh_host_ed25519_key";
      }
      {
        type = "rsa";
        bits = 4096;
        path = "/etc/ssh/ssh_host_rsa_key";
      }
      {
        type = "ecdsa";
        bits = 521;
        path = "/etc/ssh/ssh_host_ecdsa_key";
      }
    ];
    sftpFlags = [
      "-f"
      "AUTHPRIV"
      "-l"
      "INFO"
    ];
    settings = {
      ModuliFile = toString (
        pkgs.runCommand "ssh-moduli" { } ''
          awk '$5 >= 3071' ${config.services.openssh.package}/etc/ssh/moduli > "$out"
          test -s "$out"
        ''
      );
      AuthenticationMethods = "publickey";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      LogLevel = "VERBOSE";
    };
  };
}
