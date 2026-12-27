{ pkgs, ... }:
{
  services.nginx = {
    enable = true;
    virtualHosts."localhost" = {
      default = true;
      root = pkgs.writeTextDir "index.html" ''
        <!doctype html>
        <title>NGINX</title>
        <h1>NGINX is running.</h1>
      '';
    };
  };

  networking.firewall.allowedTCPPorts = [ 80 ];
}
