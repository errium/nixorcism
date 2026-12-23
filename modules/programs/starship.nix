{
  flake.modules.nixos.programs'starship = {lib, ...}: {
    hm.programs.starship = {
      enable = true;
      enableTransience = true;

      presets = ["nerd-font-symbols"];

      settings = {
        # General
        add_newline = true;
        continuation_prompt = "[·](dimmed)";

        format = lib.concatStrings [
          # Left
          ''[\$](bold purple)''
          "$directory"
          "$git_branch"
          "$git_status"
          "$git_state"

          # Right
          "$fill"
          "$nix_shell"
          "$cmd_duration"
          "$time"

          # 2nd line
          "$line_break"
          "$character"
        ];

        # Modules
        directory = {
          format = " [·](dimmed) [$path]($style)[$read_only]($read_only_style) ";
          style = "bold cyan";
          read_only = " 󰌾";
          truncation_length = 1;
          truncation_symbol = "…/";
        };

        git_branch = {
          format = "[·](dimmed) [$branch(:$remote_branch)]($style) ";
          style = "bold purple";
          symbol = " ";
        };

        git_status = {
          format = "([$all_status$ahead_behind]($style) )";
          style = "bold red";
          deleted = "x";
        };

        git_state = {
          format = "[·](dimmed) [$state( $progress_current/$progress_total)]($style)";
          style = "bold yellow";
          am = "am";
          am_or_rebase = "am/rebase";
          bisect = "bisecting";
          cherry_pick = "cherry-picking";
          merge = "merging";
          rebase = "rebasing";
          revert = "reverting";
        };

        fill = {
          style = "bright-black dimmed";
          symbol = "─";
        };

        nix_shell = {
          format = " [$symbol]($style) [·](dimmed)";
          symbol = "󱄅";
        };

        cmd_duration = {
          format = " [$duration]($style) [·](dimmed)";
          min_time = 5000;
          style = "bold white dimmed";
        };

        time = {
          disabled = false;
          format = " [$time]($style)";
          style = "bold white dimmed";
          time_format = "%R";
        };

        character = {
          error_symbol = ''[[└](bright-black dimmed) ✖](bold red)'';
          success_symbol = ''[[└](bright-black dimmed) ❯](bold green)'';
        };
      };
    };
  };
}
