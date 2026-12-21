{
  getName,
  extraOverlays ? [],
}: {
  nixpkgs.config = {
    allowUnfree = false;
    allowUnfreePredicate = pkg:
      builtins.elem (getName pkg) [
        "claude-code"
        "discord"
        "discord-unwrapped"
        "github-copilot-cli"
        "libvgm"
        "lsfg-vk"
        "lsfg-vk-ui"
        "obsidian"
        "rose-pine-kvantum"
        "steam"
        "steam-jupiter-unwrapped"
        "steam-unwrapped"
        "steamdeck-hw-theme"
        "unrar"
        "via"
        "vital"
        "vscode"
        "reaper"
        "idea"
        "idea-with-plugins"
        "insync"
        "vivaldi"
      ];
    allowInsecurePredicate = pkg:
      builtins.elem (getName pkg) [
      ];
  };
  nixpkgs.overlays =
    import ./overlays
    ++ extraOverlays;
}
