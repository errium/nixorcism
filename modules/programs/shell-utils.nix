{
  flake.modules.nixos.programs'shell-utils = {
    config,
    lib,
    pkgs,
    ...
  }: {
    # Small things w/o their own module
    hm.home.packages = with pkgs; [
      bat
      dysk
      fd
      ripgrep
    ];

    # Aliases
    nixorcism.shellAliases = lib.mkMerge [
      {
        ll = "eza -lh";
        lla = "eza -lah";
        lt = "eza -lhT";
        lta = "eza -lahT";
        tree = "eza -T";
      }
      (lib.mkIf config.hm.programs.git.enable {
        llg = "eza -lh --git";
        ltg = "eza -lhT --git";
      })
    ];

    # btop
    hm.programs.btop = {
      enable = true;
      settings = {
        color_theme = "TTY";
        rounded_corners = false;
        theme_background = false;
        update_ms = 200;
      };
    };

    # eza
    hm.programs.eza = {
      enable = true;
      colors = "auto";
      icons = "auto";
      extraOptions = [
        "--group-directories-first"
        "--header"
      ];
    };

    # fzf
    hm.programs.fzf.enable = true;

    # mcfly
    hm.programs.mcfly = {
      enable = true;
      fzf.enable = true;
    };

    # zoxide
    hm.programs.zoxide = {
      enable = true;
      options = ["--cmd cd"];
    };
  };
}
