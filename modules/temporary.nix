# NOTE:
# This is needed for testing purposes.
# Will be removed.
{
  flake.modules.nixos.core'extras = {
    config,
    lib,
    ...
  }: {
    options.nixorcism.confDir = lib.mkOption {
      type = lib.types.str;
      description = ''
        Absolute path to the config directory.
        Automatically accounts for preservation.
        Must be in /home.
      '';
      default = "/home/errium/nixorcism";
    };

    config = {
      nixorcism.preserve.user.directories = [(baseNameOf config.nixorcism.confDir)];

      # sudo
      nixorcism.preserve.directories = ["/var/db/sudo"];
      security.sudo = {
        enable = true;
        extraConfig = ''
          Defaults passwd_timeout=0
          Defaults timestamp_timeout=15
        '';
      };
    };
  };
}
