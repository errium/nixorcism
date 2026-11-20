{config, ...}: {
  flake.modules.nixos.probably-prod = {
    imports = with config.flake.modules.nixos; [
      # modules/desktop/
      display-managers'ly
      window-managers'niri

      # modules/programs/
      programs'ayugram
      programs'cava
      # programs'codex # WARN: Borked (11.10.2026)
      programs'fastfetch
      programs'git
      programs'helium
      programs'helix
      programs'nix-utils
      programs'opencode
      programs'openrgb
      programs'shell-utils
      programs'sonora
      programs'spicetify
      programs'vesktop

      # modules/services/
      services'glance
      services'udiskie

      # modules/shell/
      prompts'starship
      shells'fish

      # modules/system/
      system'bluetooth
      system'hardening

      # modules/theming/
      theming
    ];
  };
}
