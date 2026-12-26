{config, ...}: {
  flake.modules.nixos.probably-prod = {
    imports = with config.flake.modules.nixos; [
      # modules/desktop/
      display-managers'gdm
      window-managers'niri

      # modules/programs/
      programs'ayugram
      programs'cava
      programs'codex
      programs'fastfetch
      programs'git
      programs'helium
      programs'helix
      programs'keepassxc
      programs'nautilus
      programs'nix-utils
      programs'opencode
      programs'shell-utils
      programs'spotify
      programs'starship
      programs'vesktop

      # modules/services/
      services'glance
      services'openrgb
      services'openssh
      services'udiskie

      # modules/shell/
      shells'fish

      # modules/system/
      system'bluetooth
      system'hardening

      # TEST
      theming
    ];
  };
}
