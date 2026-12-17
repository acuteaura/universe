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
  };

  users.users.aurelia.extraGroups = [ "cyac" ];
  security.acme.acceptTerms = true;
}
