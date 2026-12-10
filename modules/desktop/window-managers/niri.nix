{config, ...}: let
  modules = config.flake.modules.nixos;
in {
  flake.modules.nixos.window-managers'niri = {
    config,
    lib,
    pkgs,
    ...
  }: {
    imports =
      [../_common.nix]
      ++ (with modules; [
        programs'foot
        programs'noctalia
      ]);

    options.nixorcism.niri.extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Additional lines included in the niri config.";
    };

    config = {
      programs.niri = {
        enable = true;
        useNautilus = true;
      };

      hj.xdg.config.files = {
        "niri/appearance.kdl".source = config.impureDir + "/niri/appearance.kdl";
        "niri/binds.kdl".source = config.impureDir + "/niri/binds.kdl";
        "niri/config.kdl".source = config.impureDir + "/niri/config.kdl";
        "niri/input.kdl".source = config.impureDir + "/niri/input.kdl";
        "niri/misc.kdl".source = config.impureDir + "/niri/misc.kdl";
        "niri/rules.kdl".source = config.impureDir + "/niri/rules.kdl";
        "niri/wallust.kdl".source = "${config.system.build.themeFiles}/niri.kdl";
        "niri/extra.kdl".text = config.nixorcism.niri.extraConfig;
      };

      xdg.portal = {
        enable = true;
        wlr.enable = true;
        extraPortals = with pkgs; [
          xdg-desktop-portal
          xdg-desktop-portal-gnome
          xdg-desktop-portal-gtk
        ];

        config.common = {
          default = ["gtk" "gnome"];
          "org.freedesktop.impl.portal.RemoteDesktop" = "gnome";
          "org.freedesktop.impl.portal.ScreenCast" = "gnome";
          "org.freedesktop.impl.portal.Screenshot" = "gnome";
        };

        config.niri.default = lib.mkForce ["gnome" "gtk" "wlr"];
      };

      environment.systemPackages = with pkgs; [xwayland-satellite];
    };
  };
}
