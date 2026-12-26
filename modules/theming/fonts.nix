{
  flake.modules.nixos.theming = {
    lib,
    pkgs,
    ...
  }: let
    inherit (lib) attrValues catAttrs mapAttrs unique;

    active = fontSets.adwaita;

    fontSets = {
      adwaita = {
        sansSerif = font "Adwaita Sans" pkgs.adwaita-fonts;
        serif = font "Adwaita Sans" pkgs.adwaita-fonts;
        monospace = font "AdwaitaMono Nerd Font" pkgs.nerd-fonts.adwaita-mono;
        emoji = notoEmoji;
      };

      ibm = {
        sansSerif = font "IBM Plex Sans" pkgs.ibm-plex;
        serif = font "IBM Plex Serif" pkgs.ibm-plex;
        monospace = font "Lilex Nerd Font" pkgs.nerd-fonts.lilex;
        emoji = notoEmoji;
      };

      iosevka = {
        sansSerif = font "PT Sans" pkgs.paratype-pt-sans;
        serif = font "PT Serif" pkgs.paratype-pt-serif;
        monospace = font "IosevkaTerm Nerd Font" pkgs.nerd-fonts.iosevka-term;
        emoji = notoEmoji;
      };

      iosevka-slab = {
        sansSerif = font "PT Sans" pkgs.paratype-pt-sans;
        serif = font "PT Serif" pkgs.paratype-pt-serif;
        monospace = font "IosevkaTermSlab Nerd Font" pkgs.nerd-fonts.iosevka-term-slab;
        emoji = notoEmoji;
      };

      jetbrains = {
        sansSerif = font "Inter" pkgs.inter;
        serif = font "Inter" pkgs.inter;
        monospace = font "JetBrainsMono Nerd Font" pkgs.nerd-fonts.jetbrains-mono;
        emoji = notoEmoji;
      };

      source = {
        sansSerif = font "Source Sans 3" pkgs.source-sans;
        serif = font "Source Serif 4" pkgs.source-serif;
        monospace = font "SauceCodePro Nerd Font" pkgs.nerd-fonts.sauce-code-pro;
        emoji = notoEmoji;
      };
    };

    # Misc
    font = name: package: {inherit name package;};
    notoEmoji = font "Noto Color Emoji" pkgs.noto-fonts-color-emoji;
  in {
    fonts = {
      packages = active |> attrValues |> catAttrs "package" |> unique;
      fontconfig.defaultFonts = active |> mapAttrs (_: slot: [slot.name]);
    };
  };
}
