{
  # TODO: Improve the config (someday)
  flake.modules.nixos.programs'codex = {
    lib,
    pkgs,
    ...
  }: let
    codexPackage = pkgs.symlinkJoin {
      name = "codex";
      paths = [pkgs.codex];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/codex --prefix PATH : \
        ${lib.makeBinPath [pkgs.bubblewrap]}
      '';
    };
  in {
    hm.programs.codex = {
      enable = true;
      package = codexPackage;
    };

    nixorcism.preserve.user.directories = [".codex"];
  };
}
