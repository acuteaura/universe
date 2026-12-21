{
  pkgs,
  constants,
  ...
}: {
  environment.systemPackages = with pkgs; [
    helium
    firefox
    chromium
  ];

  environment.etc."brave/policies/managed/brave.json".text =
    builtins.toJSON constants.browserPolicy.brave;

  environment.etc."opt/edge/policies/managed/edge.json".text =
    builtins.toJSON constants.browserPolicy.edge;

  environment.etc."opt/chrome/policies/managed/chrome.json".text =
    builtins.toJSON constants.browserPolicy.chrome;
}
