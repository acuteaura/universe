{...}: {
  services.cyac = {
    enable = true;
    buildGuestKernel = true;
    proxy = {
      openFirewall = true;
      domain = "outpost.internal";
      localCA = {
        enable = true;
      };
    };
    dataset = "outpost/cyac";
  };

  security.acme.acceptTerms = true;
}
