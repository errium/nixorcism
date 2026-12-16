{inputs, ...}: {
  flake.modules.nixos.core'extras = {
    config,
    lib,
    ...
  }: let
    # Utils
    inherit (lib) mkEnableOption mkIf mkOption types;
    cfg = config.nixorcism;

    mkPreserveOption = mkOption {
      type = types.listOf (types.either types.str types.attrs);
      default = [];
    };
  in {
    imports = [inputs.preservation.nixosModules.preservation];

    options.nixorcism = {
      preservation = {
        enable = mkEnableOption "preservation";

        path = mkOption {
          type = types.str;
          default = "/persistent";
          description = "Mount point of the persistent storage.";
        };
      };

      preserve = {
        # System-level
        directories = mkPreserveOption;
        files = mkPreserveOption;

        # User-level
        user.directories = mkPreserveOption;
        user.files = mkPreserveOption;
      };
    };

    config = mkIf cfg.preservation.enable {
      preservation.enable = true;

      # Defaults
      nixorcism.preserve = {
        directories = [
          "/var/lib/nixos"
          "/var/lib/systemd/coredump"
          "/var/lib/systemd/timers"
          "/var/log"
        ];

        files = [
          {
            file = "/etc/machine-id";
            inInitrd = true;
          }
        ];

        user.directories = [
          "Desktop"
          "Documents"
          "Downloads"
          "Music"
          "Pictures"
          "Projects"
          "Videos"
        ];
      };

      preservation.preserveAt.${cfg.preservation.path} = {
        commonMountOptions = ["x-gdu.hide" "x-gvfs-hide"];
        inherit (cfg.preserve) directories files;
        users.${cfg.username} = {inherit (cfg.preserve.user) directories files;};
      };

      # Misc
      systemd.suppressedSystemUnits = ["systemd-machine-id-commit.service"];
    };
  };
}
