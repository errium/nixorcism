{config, ...}: {
  flake.modules.nixos.probably-prod = {
    imports = with config.flake.modules.nixos; [
      # TEST
      theming

      # modules/desktop/
      display-managers'noctalia-greeter
      window-managers'niri

      # modules/programs/
      programs'ayugram
      programs'cava
      programs'codex
      programs'fastfetch
      programs'git
      programs'helium
      programs'helix
      programs'nautilus
      programs'nix-utils
      programs'opencode
      programs'shell-utils
      programs'spicetify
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
    ];
  };
}
