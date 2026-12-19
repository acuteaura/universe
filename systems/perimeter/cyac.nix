{...}: {
  services.cyac = {
    enable = true;
    proxy = {
      openFirewall = true;
      domain = "perimeter.nullvoid.space";
    };
    dataset = "perimeter/cyac";
    defaultRuntime = "runc";

    edge.serve = {
      enable = true;
      tunnelName = "tunnel.perimeter.nullvoid.space";
      keyFile = "/var/lib/cyac-edge/edge.key";
      peers = {
        cryo = "sha256/ooUNZuKLJDzOhxWiXfu54KB5K7AjEREMCfMQIhBuBWw=";
      };
    };
  };

  security.acme.acceptTerms = true;
}
