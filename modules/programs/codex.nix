{
  flake.modules.nixos.programs'codex = {
    lib,
    pkgs,
    ...
  }: {
    hj.packages = [
      (pkgs.symlinkJoin {
        name = "codex";
        paths = [pkgs.codex];
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''
          wrapProgram $out/bin/codex --prefix PATH : \
          ${lib.makeBinPath [pkgs.bubblewrap]}
        '';
      })
    ];

    nixorcism.preserve.user.directories = [".codex"];
  };
}
