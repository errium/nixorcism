{inputs, ...}: {
  flake.modules.nixos.core = {
    config,
    lib,
    ...
  }: let
    inherit (config.nixorcism) username;
  in {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      (lib.mkAliasOptionModule ["hm"] ["home-manager" "users" username])
    ];

    home-manager = {
      backupFileExtension = "bak";
      useGlobalPkgs = true;
      useUserPackages = true;
    };

    hm.home = {
      username = username;
      homeDirectory = "/home/${username}";
      stateVersion = "25.11";
    };
  };
}
