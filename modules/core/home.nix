# TODO: Figure out username thing.
{
  flake.modules.nixos.core = {lib, ...}: {
    imports = [(lib.mkAliasOptionModule ["hm"] ["home-manager" "users" "errium"])];

    home-manager = {
      backupFileExtension = "bak";
      useGlobalPkgs = true;
      useUserPackages = true;
    };

    hm.home = {
      username = "errium";
      homeDirectory = "/home/errium";
      stateVersion = "25.11";
    };
  };
}
