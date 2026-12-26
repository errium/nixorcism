{
  flake.modules.nixos.theming = {pkgs, ...}: {
    hm.gtk = {
      enable = true;
      iconTheme.name = "Adwaita";
      iconTheme.package = pkgs.adwaita-icon-theme;
    };

    hm.home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      x11.enable = true;

      name = "phinger-cursors-dark";
      package = pkgs.phinger-cursors;
      size = 22;
    };
  };
}
