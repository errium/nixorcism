{
  flake.modules.nixos.display-managers'noctalia-greeter = {
    services.displayManager.noctalia-greeter = {
      enable = true;
    };

    nixorcism.preserve.directories = ["var/lib/noctalia-greeter"];
  };
}
