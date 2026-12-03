{
  flake.modules.nixos.theming = {
    programs.matugen.templates = {
      # NOTE: `output_path` doesn't matter all that much here,
      # since matugen (flake) doesn't link files itself. You have to
      # do that manually via HM/Hjem, so only the path passed to it matters.

      foot = {
        input_path = ./templates/foot.ini;
        output_path = ["~/foot.ini"];
      };

      helix = {
        input_path = ./templates/helix.toml;
        output_path = ["~/helix.toml"];
      };
    };
  };
}
