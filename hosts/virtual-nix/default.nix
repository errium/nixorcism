{config, ...}: {
  flake.modules.nixos.virtual-nix = {
    imports = with config.flake.modules.nixos; [
      display-managers'noctalia-greeter
      window-managers'niri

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
