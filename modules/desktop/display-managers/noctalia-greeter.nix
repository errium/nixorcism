{
  flake.modules.nixos.display-managers'noctalia-greeter = {
    services.displayManager.noctalia-greeter = {
      enable = true;
    };
  };
}
