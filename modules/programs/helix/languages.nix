{
  flake.modules.nixos.programs'helix = {pkgs, ...}: {
    hm.programs.helix.languages = {
      language = [
        {
          name = "bash";
          formatter.command = "${pkgs.shfmt}/bin/shfmt";
        }
        {
          name = "markdown";
          formatter.command = "${pkgs.prettier}/bin/prettier";
          formatter.args = ["--parser" "markdown"];
        }
        {
          name = "nix";
          formatter.command = "${pkgs.alejandra}/bin/alejandra";
        }
        {
          name = "yaml";
          formatter.command = "${pkgs.prettier}/bin/prettier";
          formatter.args = ["--parser" "yaml"];
        }
      ];

      language-server = {
        # Bash
        bash-language-server.command = "${pkgs.bash-language-server}/bin/bash-language-server";

        # Markdown
        marksman.command = "${pkgs.marksman}/bin/marksman";

        # Nix
        nil.command = "${pkgs.nil}/bin/nil";
        nixd.command = "${pkgs.nixd}/bin/nixd";
      };
    };
  };
}
