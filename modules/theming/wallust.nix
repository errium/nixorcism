{
  flake.modules.nixos.theming = {
    lib,
    pkgs,
    ...
  }: let
    wallpaper = ./wallpaper.png;

    settings = {
      backend = "full";
      check_contrast = true;
      color_space = "lchmixed";
      fallback_generator = "interpolate";
      palette = "dark16";
      threshold = 15;

      templates =
        builtins.readDir ./templates
        |> lib.mapAttrs (name: _: {
          template = name;
          target = "~/${name}";
        });
    };

    wallustToml = (pkgs.formats.toml {}).generate "wallust.toml" settings;

    themeFiles = pkgs.runCommandLocal "theme-files" {nativeBuildInputs = [pkgs.wallust];} ''
      export HOME=$out
      mkdir -p $out
      wallust run ${wallpaper} \
        --config-file ${wallustToml} \
        --templates-dir ${./templates} \
        --skip-sequences --no-cache --quiet
    '';

    previewFlags =
      [
        "--config-file ${wallustToml}"
        "--no-hooks"
        "--skip-templates"
        "--update-current"
      ]
      |> lib.concatStringsSep " ";
  in {
    system.build.themeFiles = themeFiles;

    hj.packages = [
      (pkgs.symlinkJoin {
        name = "wallust";
        paths = [pkgs.wallust];
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''wrapProgram $out/bin/wallust --add-flags "${previewFlags}"'';
      })
    ];
  };
}
