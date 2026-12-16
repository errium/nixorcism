# TODO: do something about `system`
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

  sys = hostName:
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = baseModules hostName;
    };

  iso = hostName:
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules =
        ["${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"]
        ++ baseModules hostName;
    };
in {
  flake.lib.mkOs = {
    inherit sys iso;
  };
}
