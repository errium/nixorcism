{config, ...}: {
  flake.modules.nixos.virtual-nix = {
    imports = with config.flake.modules.nixos; [
      desktop-environments'xfce
      display-managers'ly

      programs'fastfetch
      programs'git
      programs'helix
      programs'nix-utils
      programs'shell-utils
      programs'starship
      programs'vesktop

      shells'fish
    ];
  };
}
