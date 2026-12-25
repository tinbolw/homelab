{
  networking.useDHCP = false;
  networking.useNetworkd = true;
  services.resolved.enable = true;

  # NoCloud renders the network before the cloud-init module stages.
  services.cloud-init = {
    enable = true;
    network.enable = true;
    settings = {
      datasource_list = [ "NoCloud" ];
      allow_userdata = false;
      preserve_hostname = true;
      cloud_init_modules = [ ];
      cloud_config_modules = [ ];
      cloud_final_modules = [ ];
    };
  };
}
