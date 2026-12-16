{config, ...}: let
  inherit (config.flake.lib.mkOs) sys;
in {
  flake.nixosConfigurations = {
    virtual-nix = sys "virtual-nix";
  };
}
