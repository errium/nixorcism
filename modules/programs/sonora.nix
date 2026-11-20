{inputs, ...}: {
  flake.modules.nixos.programs'sonora = {pkgs, ...}: let
    inherit (pkgs.stdenv) system;
  in {
    hj.packages = [inputs.sonora.packages.${system}.default];

    nixorcism.preserve.user.directories = [
      ".cache/sonora"
      ".config/sonora"
      ".local/share/sonora"
      ".local/state/sonora"
    ];
  };
}
