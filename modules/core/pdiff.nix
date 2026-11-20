{
  flake.modules.nixos.core = {
    config,
    lib,
    pkgs,
    ...
  }: {
    environment.systemPackages = lib.mkIf config.nixorcism.preservation.enable [
      (pkgs.writeShellApplication {
        name = "pdiff";

        runtimeInputs = with pkgs; [
          coreutils
          findutils
          fzf
          gawk
          gnugrep
          util-linux
          zfs
        ];

        text = builtins.readFile ../shell/scripts/pdiff.sh;

        # WARN
        excludeShellChecks = [
          "SC1007"
          "SC2034"
        ];
      })
    ];
  };
}
