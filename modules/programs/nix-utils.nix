{inputs, ...}: {
  flake.modules.nixos.programs'nix-utils = {
    config,
    pkgs,
    ...
  }: let
    inherit (config.nixorcism) confDir;
  in {
    hm.imports = [inputs.nix-index-database.homeModules.default];

    # comma
    hm.programs.nix-index-database.comma.enable = true;
    nixorcism.preserve.user.directories = [".local/state/comma"];

    # nh
    hm.programs.nh = {
      enable = true;
      flake = confDir;

      clean = {
        enable = true;
        dates = "daily";
        extraArgs = "--keep 3";
      };
    };

    # nix-index
    hm.programs.nix-index.enable = true;

    # nix-ld
    programs.nix-ld.enable = true;

    # nix-search-tv
    hm.home.packages = [
      (pkgs.writeShellApplication {
        name = "nst";
        runtimeInputs = with pkgs; [fzf nix-search-tv];
        text = builtins.readFile "${pkgs.nix-search-tv.src}/nixpkgs.sh";
      })
    ];

    # nix-your-shell
    hm.programs.nix-your-shell = {
      enable = true;
      nix-output-monitor.enable = true;
    };
  };
}
