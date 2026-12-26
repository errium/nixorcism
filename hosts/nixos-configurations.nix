{
  config,
  inputs,
  ...
}: let
  baseModules = hostName: [
    {networking.hostName = hostName;}
    config.flake.modules.nixos.${hostName}

    # core lives entirely in core/.
    config.flake.modules.nixos.core

    # core'extras is the opposite:
    # every file adds its own bits, so it's scattered across the tree.
    # Imo the cleanest way to organize and activate things.
    config.flake.modules.nixos.core'extras
  ];

  mkHost = hostName:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = {inherit inputs;};
      modules = baseModules hostName;
    };
in {
  flake.nixosConfigurations = {
    dudos-machine = mkHost "dudos-machine";
    probably-prod = mkHost "probably-prod";
    virtual-nix = mkHost "virtual-nix";
  };
}
