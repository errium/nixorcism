{
  flake.modules.nixos.services'openssh = {
    services.openssh.enable = true;

    nixorcism.preserve = {
      directories = ["/etc/ssh"];
      user.directories = [".ssh"];
    };
  };
}
