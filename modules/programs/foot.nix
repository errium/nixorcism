{
  flake.modules.nixos.programs'foot = {
    hm.programs.foot = {
      enable = true;
      server.enable = true;

      settings = {
        main = {
          dpi-aware = "no";
          font = "monospace:size=12";
          initial-color-theme = "dark";
          pad = "4x4 center-when-maximized-and-fullscreen";
        };

        cursor = {
          blink = "yes";
          blink-rate = 1000;
          style = "beam";
        };

        mouse.hide-when-typing = "yes";
      };
    };
  };

  flake.modules.nixos.theming = {config, ...}: {
    hm.xdg.configFile."foot/matugen.ini".source = "${config.programs.matugen.theme.files}/.config/foot/matugen.ini";
    hm.programs.foot.settings.main.include = "~/.config/foot/matugen.ini";
  };
}
