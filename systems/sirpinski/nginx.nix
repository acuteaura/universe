{pkgs, ...}: {
  networking.firewall.allowedTCPPorts = [80 443];

  security.acme = {
    acceptTerms = true;
    defaults.email = "autonoma@emailengine.net";
  };

  services.nginx = {
    enable = true;

    serverTokens = false;

    clientMaxBodySize = "16m";
    recommendedTlsSettings = true;
    recommendedOptimisation = true;
    recommendedGzipSettings = true;

    # needed by akkoma config, but akkoma is ded
    #package = pkgs.nginxStable.override {
    #  withSlice = true;
    #};
    #

    appendHttpConfig = ''
      aio threads;
      proxy_max_temp_file_size 0;
    '';

    eventsConfig = ''
      accept_mutex off;
      worker_connections 2048;
      multi_accept on;
    '';

    virtualHosts."_" = {
      rejectSSL = true;
      default = true;
      locations."/" = {
        return = "404";
      };
    };
  };
}
