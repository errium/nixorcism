{
  flake.modules.nixos.shells'fish = {
    config,
    pkgs,
    ...
  }: {
    programs.fish = {
      enable = true;
      shellInit = ''set -U fish_greeting ""'';
    };

    hm.programs.fish = {
      enable = true;

      preferAbbrs = true;
      shellAbbrs = config.nixorcism.shellAliases;

      plugins = [
        {
          name = "bang-bang";
          src = pkgs.fishPlugins.bang-bang.src;
        }
        {
          name = "done";
          src = pkgs.fishPlugins.done.src;
        }
      ];
    };

    hm.home.packages = with pkgs; [
      # needed for done
      jq
      libnotify
    ];

    nixorcism.preserve.user.directories = [
      ".cache/fish"
      ".local/share/fish"
    ];

    users.defaultUserShell = pkgs.fish;
  };
}
