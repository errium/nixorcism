{
  flake.modules.nixos.theming = {
    inputs,
    pkgs,
    ...
  }: {
    imports = [inputs.matugen.nixosModules.default];

    programs.matugen = {
      enable = true;
      package = pkgs.matugen; # to avoid compiling

      # wallpaper

      type = "scheme-content";
      variant = "dark";
    };
  };
}
