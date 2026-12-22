{config, ...}: {
  flake.modules.nixos.virtual-nix = {
    imports = with config.flake.modules.nixos; [
      programs'cava
      programs'codex
      programs'fastfetch
      programs'git
      programs'helix
      programs'nix-utils
      programs'opencode
      programs'shell-utils
    ];
  };
}
