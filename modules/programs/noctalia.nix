{inputs, ...}: {
  flake.modules.nixos.programs'noctalia = {
    config,
    pkgs,
    ...
  }: {
    hjem.extraModules = [inputs.noctalia.hjemModules.default];

    hj.programs.noctalia = {
      enable = true;
      package = pkgs.noctalia;
      systemd.enable = true;
    };

    hj.xdg.config.files."noctalia/palettes/wallust.json".source = "${config.system.build.themeFiles}/noctalia.json";

    nixorcism.preserve.user.directories = [
      ".cache/noctalia"
      ".config/noctalia"
      ".local/state/noctalia"
    ];
  };
}
