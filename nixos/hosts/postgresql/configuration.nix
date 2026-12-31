{ config, lib, ... }:
{
  sops.defaultSopsFile = ./secrets.yaml;
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  networking.hostName = "postgresql";
  networking.firewall.allowedTCPPorts = [ 5432 ];

  sops.secrets.postgres_password = {
    owner = "postgres";
    restartUnits = [ "postgresql-setup.service" ];
  };

  sops.secrets.postgresql_key = {
    owner = "postgres";
    mode = "0600";
    reloadUnits = [ "postgresql.service" ];
  };

  services.postgresql = {
    enable = true;
    enableTCPIP = true;
    settings = {
      ssl = true;
      ssl_cert_file = "${./postgresql.crt}";
      ssl_key_file = config.sops.secrets.postgresql_key.path;
      ssl_min_protocol_version = "TLSv1.2";
    };
    ensureDatabases = [ "opentofu" ];
    ensureUsers = [
      {
        name = "opentofu";
        ensureDBOwnership = true;
      }
    ];
    authentication = ''
      hostssl opentofu opentofu 192.168.0.0/24 scram-sha-256
      hostssl opentofu opentofu 10.5.5.6/32 scram-sha-256
    '';
  };

  systemd.services.postgresql-setup.postStart = lib.mkAfter ''
    ${config.services.postgresql.package}/bin/psql -X -v ON_ERROR_STOP=1 <<'SQL'
    \set password `cat ${config.sops.secrets.postgres_password.path}`
    ALTER ROLE opentofu WITH PASSWORD :'password';
    SQL
  '';
}
