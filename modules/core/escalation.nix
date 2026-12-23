{
  flake.modules.nixos.core = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (config.nixorcism) escalation;
  in {
    options.nixorcism.escalation = lib.mkOption {
      type = lib.types.enum ["run0" "sudo"];
      default = "sudo";
      description = "Privilege escalation tool.";
    };

    config = lib.mkMerge [
      # run0
      (lib.mkIf (escalation == "run0") {
        security.run0 = {
          enable = true;
          persistentAuth.enable = true;
          persistentAuth.enableRemote = true;
          sudo-shim.enable = true;
        };

        security.polkit.settings.Polkitd.ExpirationSeconds = 900;

        # No red tint and no emoji in the prompt.
        environment.systemPackages = [
          (lib.hiPrio (pkgs.writeShellScriptBin "run0" ''
            export SYSTEMD_RUN_SHELL_PROMPT_PREFIX=
            exec ${config.systemd.package}/bin/run0 --background= "$@"
          ''))
        ];

        nixorcism.shellAliases."runo" = "run0";
      })

      # sudo
      (lib.mkIf (escalation == "sudo") {
        security.sudo = {
          enable = true;
          extraConfig = ''
            Defaults passwd_timeout=0
            Defaults timestamp_timeout=15
          '';
        };

        nixorcism.preserve.directories = ["/var/db/sudo"];
      })

      # sudo is off unless the sudo branch below turns it back on.
      {security.sudo.enable = lib.mkDefault false;}
    ];
  };
}
