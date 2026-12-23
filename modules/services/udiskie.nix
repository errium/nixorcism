{
  flake.modules.nixos.services'udiskie = {
    services.udisks2.enable = true;

    hm.services.udiskie = {
      enable = true;
      automount = true;
      notify = true;
      tray = "auto";
    };
  };
}
