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
          file
          findutils
          fzf
          gawk
          gnugrep
          util-linux
          zfs
        ];

        text = builtins.readFile ../shell/scripts/pdiff.sh;
      })
    ];
  };
}
