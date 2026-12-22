{
  flake.modules.nixos.programs'helix = {
    hm.programs.helix.settings.keys = {
      normal.space = {
        f = "file_picker";

        q = ":q";
        w = ":w";
        space = ":fmt";

        i = ":toggle lsp.display-inlay-hints";

        tab = ":buffer-next";
        S-tab = ":buffer-previous";
      };
    };
  };
}
