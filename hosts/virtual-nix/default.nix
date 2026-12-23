{config, ...}: {
  flake.modules.nixos.virtual-nix = {
    imports = with config.flake.modules.nixos; [
      programs'fastfetch
      programs'git
      programs'helix
      programs'nix-utils
      programs'shell-utils
      programs'starship

      shells'fish
    ];
  };
}
