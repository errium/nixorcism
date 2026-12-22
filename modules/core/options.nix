{
  flake.modules.nixos.core = {
    config,
    lib,
    ...
  }: let
    inherit (config.nixorcism) confDir username;
  in {
    options.nixorcism = {
      confDir = lib.mkOption {
        type = lib.types.str;
        description = "Absolute path to the config directory.";
      };

      username = lib.mkOption {
        type = lib.types.str;
        description = "Username of the primary user.";
      };
    };

    config.nixorcism = {
      username = "errium";
      confDir = "/home/${username}/nixorcism";
      preserve.user.directories = [(baseNameOf confDir)];
    };
  };
}
