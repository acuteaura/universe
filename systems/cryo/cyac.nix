{...}: {
  services.cyac = {
    enable = true;
    buildGuestKernel = true;
    proxy = {
      openFirewall = true;
      domain = "cryo.internal";
      localCA = {
        enable = true;
      };
    };
    dataset = "cryo/cyac";
    edge.connect."perimeter" = {
      enable = true;
      server = "tls://tunnel.perimeter.nullvoid.space:443";
      serverName = "tunnel.perimeter.nullvoid.space";
      serverPin = "sha256/0O2W0wA9EIEWZnYHT75su1aWYpiXlPZgcojomj5x2Zo=";
      keyFile = "/var/lib/cyac-edge/edge.key";
    };
  };

  users.users.aurelia.extraGroups = [ "cyac" ];
  security.acme.acceptTerms = true;
}
