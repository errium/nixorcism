{inputs, ...}: {
  flake.modules.nixos.theming = {pkgs, ...}: {
    imports = [inputs.matugen.nixosModules.default];

    programs.matugen = {
      enable = true;
      package = pkgs.matugen; # to avoid compiling

      wallpaper = ./wallpaper.png;

      jsonFormat = "hex";
      type = "scheme-content";
      variant = "dark";
    };
  };
}
