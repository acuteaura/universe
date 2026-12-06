{...}: {
  services.cyac = {
    enable = true;
    proxy = {
      openFirewall = true;
      domain = "perimeter.nullvoid.space";
    };
    dataset = "perimeter/cyac";
  };

  security.acme.acceptTerms = true;
}
