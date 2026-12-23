{config, ...}: {
  flake.modules.nixos.virtual-nix = {
    imports = with config.flake.modules.nixos; [
      programs'cava
      programs'codex
      programs'fastfetch
      programs'git
      programs'helium
      programs'helium
      programs'helix
      programs'nix-utils
      programs'opencode
      programs'shell-utils
      programs'spotify
      programs'vesktop
    ];
  };
}
