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

  users.users.aurelia.extraGroups = [ "cyac" ];
  security.acme.acceptTerms = true;
}
