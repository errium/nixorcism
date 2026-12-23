{
  flake.modules.nixos.core = {
    config,
    inputs,
    lib,
    ...
  }: let
    inherit (config.nixorcism) username confDir;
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
      stateVersion = "25.11"; # TODO: Update
    };

    # Live symlink into the repo instead of the store.
    _module.args.impure = path:
      config.home-manager.users.${username}.lib.file.mkOutOfStoreSymlink
      "${confDir}/impure/${path}";
  };
}
