{inputs, ...}: {
  flake.modules.nixos.probably-prod = {
    imports = [
      inputs.nixos-hardware.nixosModules.lenovo-legion-16aph8
      ./_hardware.nix
    ];

    nixorcism = {
      bootloader = "systemd-boot";
      elevation = "run0";
      preservation.enable = true;

      niri.extraConfig = ''
        output "BOE 0x0B38 0x00000003" {
            mode      "2560x1600@165.002"
            scale     1.10
            transform "normal"
        }
      '';
    };

    system.stateVersion = "25.11";
  };
}
