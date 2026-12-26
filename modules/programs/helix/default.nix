{
  # TODO: Rewrite & update entire helix config.
  flake.modules.nixos.programs'helix = {pkgs, ...}: {
    hm.programs.helix = {
      enable = true;
      defaultEditor = true;

      settings.editor = {
        # Behavior
        auto-format = true;
        auto-save = true;

        # Look
        bufferline = "always";
        color-modes = true;
        cursorline = true;
        end-of-line-diagnostics = "hint";
        line-number = "relative";
        rulers = [120];
        scrolloff = 15;

        gutters.line-numbers.min-width = 2;

        cursor-shape = {
          normal = "block";
          insert = "bar";
          select = "underline";
        };

        indent-guides = {
          character = "·";
          render = true;
          skip-levels = 1;
        };

        lsp = {
          display-inlay-hints = true;
          display-messages = true;
        };

        soft-wrap = {
          enable = true;
          wrap-indicator = "↩ ";
        };

        statusline = {
          separator = "|";
          left = ["mode" "spacer" "spinner"];
          center = ["file-modification-indicator" "file-name" "read-only-indicator"];
          right = ["diagnostics" "file-encoding" "position" "separator" "total-line-numbers"];
        };

        statusline.mode = {
          normal = "normal";
          insert = "insert";
          select = "select";
        };
      };
    };

    # I want helix to be available system-wide.
    environment.systemPackages = with pkgs; [helix];
  };

  flake.modules.nixos.theming = {config, ...}: {
    hm.xdg.configFile."helix/themes/matugen.toml".source = "${config.programs.matugen.theme.files}/.config/helix/themes/matugen.toml";
    hm.programs.helix.settings.theme = "matugen";
  };
}
