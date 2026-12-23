{
  flake.modules.nixos.programs'helium = {
    inputs,
    pkgs,
    ...
  }: let
    inherit (pkgs.stdenv.hostPlatform) system;
  in {
    environment.systemPackages = [inputs.helium.packages.${system}.default];

    nixorcism.preserve.user.directories = [
      ".cache/net.imput.helium"
      ".config/net.imput.helium"

      # TODO: Move to a better place
      ".local/share/keyrings"
    ];
  };
}
