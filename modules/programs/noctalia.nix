{
  flake.modules.nixos.programs'noctalia = {
    hm.programs.noctalia = {
      enable = true;
      systemd.enable = true;
    };

    nixorcism.preserve.user.directories = [
      ".cache/noctalia"
      ".config/noctalia"
      ".local/state/noctalia"
    ];
  };
}
