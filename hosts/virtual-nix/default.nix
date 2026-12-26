{config, ...}: {
  flake.modules.nixos.virtual-nix = {
    imports = with config.flake.modules.nixos; [
      display-managers'ly
      programs'fastfetch
      programs'git
      programs'helix
      programs'nix-utils
      programs'shell-utils
      programs'starship
      shells'fish
      theming
      window-managers'niri
    ];
  };
}
