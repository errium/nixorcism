{inputs, ...}: {
  flake.modules.nixos.probably-prod = {
    imports = [
      inputs.nixos-hardware.nixosModules.lenovo-legion-16aph8
      ./_hardware.nix
    ];

    system.stateVersion = "25.11";

    nixorcism = {
      bootloader = "limine";
      preservation.enable = true;

      niri.extraConfig = ''
        output "BOE 0x0B38 0x00000003" {
            mode      "2560x1600@165.002"
            scale     1.1
            transform "normal"
        }
      '';

      theming = {
        mode = "dynamic";
        dynamic = {
          extraConfig.threshold = 15;
        };
      };
    };
  };
}
