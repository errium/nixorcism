{
  flake.modules.nixos.virtual-nix = {
    imports = [./_hardware.nix];

    nixorcism = {
      bootloader = "limine";
      preservation.enable = true;
    };

    system.stateVersion = "25.11";
  };
}
