{
  flake.modules.nixos.core = {
    config,
    lib,
    ...
  }: let
    buildVmPass = "nixos";
  in {
    # nix
    nix.settings = {
      auto-optimise-store = true;
      experimental-features = ["flakes" "nix-command" "pipe-operators"];
      trusted-users = ["root" "@wheel"];
    };

    nix.gc = {
      automatic = !config.programs.nh.clean.enable; # TODO: Revisit
      dates = "daily";
      options = "--delete-older-than 2d";
    };

    nix.optimise = {
      automatic = true;
      dates = "daily";
      persistent = true;
    };

    # nixpkgs
    nixpkgs.config.allowUnfree = true;
    environment.variables.NIXPKGS_ALLOW_UNFREE = 1;

    # misc
    documentation.nixos.enable = false;

    # build-vm
    virtualisation.vmVariant = {
      users.users.root = {
        hashedPasswordFile = lib.mkForce null;
        password = lib.mkForce buildVmPass;
      };

      users.users.${config.nixorcism.username} = {
        hashedPasswordFile = lib.mkForce null;
        password = lib.mkForce buildVmPass;
      };
    };

    # build-vm-with-bootloader
    virtualisation.vmVariantWithBootLoader = {
      users.users.root = {
        hashedPasswordFile = lib.mkForce null;
        password = lib.mkForce buildVmPass;
      };

      users.users.${config.nixorcism.username} = {
        hashedPasswordFile = lib.mkForce null;
        password = lib.mkForce buildVmPass;
      };
    };
  };
}
