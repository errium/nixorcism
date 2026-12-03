{
  flake.modules.nixos.programs'foot = {config, ...}: {
    hj.rum.programs.foot = {
      enable = true;

      settings = {
        main = {
          dpi-aware = "no";
          font = "monospace:size=12";
          include = "~/.config/foot/matugen.ini";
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

    hj.xdg.config.files."foot/matugen.ini".source = "${config.programs.matugen.theme.files}/foot.ini";
  };
}
