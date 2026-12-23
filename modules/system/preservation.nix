{
  flake.modules.nixos.core'extras = {
    config,
    inputs,
    lib,
    pkgs,
    ...
  }: let
    # Utils
    inherit (config.nixorcism) preservation preserve username;
    inherit (lib) mkDefault mkEnableOption mkIf mkOption types;

    mkPreserveOption = mkOption {
      type = types.listOf (types.either types.str types.attrs);
      default = [];
    };
  in {
    imports = [inputs.preservation.nixosModules.preservation];

    # TODO: Rename options (??)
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

    config = mkIf preservation.enable {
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

      preservation.preserveAt.${preservation.path} = {
        commonMountOptions = ["x-gdu.hide" "x-gvfs-hide"];
        inherit (preserve) directories files;
        users.${username} = {inherit (preserve.user) directories files;};
      };

      # pdiff
      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "pdiff";

          # TODO: Revisit this list
          runtimeInputs = with pkgs; [
            coreutils
            file
            findutils
            fzf
            gawk
            gnugrep
            util-linux
            zfs
          ];

          text = builtins.readFile ../../scripts/pdiff.sh;
        })
      ];

      # Misc
      fileSystems."/persistent".neededForBoot = mkDefault true;
      systemd.suppressedSystemUnits = ["systemd-machine-id-commit.service"];
    };
  };
}
