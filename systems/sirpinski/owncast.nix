{config, ...}: let
  domain = "owncast.nullvoid.space";
  cfg = config.services.owncast;
in {
  services.owncast = {
    enable = true;
    listen = "127.0.0.1";
    port = 8085;
    rtmp-port = 1935;

    # this opens rtmp
    openFirewall = true;
  };

  services.nginx.virtualHosts.${domain} = let
    proxy = {
      proxyPass = "http://127.0.0.1:${toString cfg.port}";
      proxyWebsockets = true;
      recommendedProxySettings = true;
    };
    adminOnly = ''
      allow 100.64.0.0/10;
      allow 89.1.7.228;
      deny all;
    '';
  in {
    forceSSL = true;
    kTLS = true;
    enableACME = true;

    locations."/" = proxy;
    locations."/admin" = proxy // {extraConfig = adminOnly;};
    locations."/api/admin" =
      proxy
      // {
        extraConfig = ''
          client_max_body_size 32M;
          ${adminOnly}
        '';
      };
  };
}
