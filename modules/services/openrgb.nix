{
  flake.modules.nixos.services'openrgb = {pkgs, ...}: {
    services.hardware.openrgb = {
      enable = true;
      package = pkgs.openrgb-with-all-plugins;
    };

    nixorcism.preserve = {
      directories = ["var/lib/OpenRGB"];
      user.directories = [".config/OpenRGB"];
    };
  };
}
