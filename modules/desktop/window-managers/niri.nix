{config, ...}: let
  modules = config.flake.modules.nixos;
in {
  flake.modules.nixos.window-managers'niri = {
    config,
    impure,
    lib,
    pkgs,
    ...
  }: {
    imports = with modules; [
      programs'foot
      programs'nautilus
      programs'noctalia
    ];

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

      environment.systemPackages = [pkgs.xwayland-satellite];

      hm.xdg.configFile = {
        "niri/appearance.kdl".source = impure "niri/appearance.kdl";
        "niri/binds.kdl".source = impure "niri/binds.kdl";
        "niri/config.kdl".source = impure "niri/config.kdl";
        "niri/input.kdl".source = impure "niri/input.kdl";
        "niri/misc.kdl".source = impure "niri/misc.kdl";
        "niri/rules.kdl".source = impure "niri/rules.kdl";
        "niri/extra.kdl".text = config.nixorcism.niri.extraConfig;
      };

      # WARN: Possible conflict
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

      nixorcism.graphical = true;
    };
  };
}
