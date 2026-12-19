{
  flake.modules.nixos.virtual-nix = {
    imports = [./_hardware.nix];

    # TODO: Move to core/ (?)
    system.stateVersion = "25.11";

    nixorcism = {
      bootloader = "limine";
      preservation.enable = true;
    };
  };
}
