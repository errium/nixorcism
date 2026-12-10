{
  flake.modules.nixos.theming = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (lib) concatStringsSep escapeShellArg mapAttrs mkOption types;

    cfg = config.nixorcism.theming;
    toml = pkgs.formats.toml {};

    # every file in templates/ gets rendered flat into $out/<name>
    templates =
      builtins.readDir ./templates
      |> mapAttrs (name: _: {
        template = name;
        target = "~/${name}";
      });

    settings =
      {
        backend = cfg.dynamic.backend;
        check_contrast = cfg.dynamic.checkContrast;
        color_space = cfg.dynamic.colorSpace;
        palette = cfg.dynamic.palette;
      }
      // cfg.dynamic.extraConfig
      // {inherit templates;};

    wallustToml = toml.generate "wallust.toml" settings;

    commands = {
      dynamic = "run ${cfg.dynamic.wallpaper} --no-cache";
      static = "theme ${escapeShellArg cfg.static.theme}";
    };

    themeFiles = pkgs.runCommandLocal "theme-files" {nativeBuildInputs = [pkgs.wallust];} ''
      export HOME=$out
      mkdir -p $out
      wallust ${commands.${cfg.mode}} \
        --config-file ${wallustToml} \
        --templates-dir ${./templates} \
        --skip-sequences --quiet
    '';

    previewFlags =
      [
        "--config-file ${wallustToml}"
        "--no-hooks"
        "--skip-templates"
        "--update-current"
      ]
      |> concatStringsSep " ";
  in {
    options.nixorcism.theming = {
      mode = mkOption {
        type = types.enum ["dynamic" "static"];
        default = "dynamic";
      };

      dynamic = {
        wallpaper = mkOption {
          type = types.path;
          default = ./wallpaper.png;
        };

        backend = mkOption {
          type = types.str;
          default = "full";
        };

        palette = mkOption {
          type = types.str;
          default = "dark16";
        };

        colorSpace = mkOption {
          type = types.str;
          default = "lchmixed";
        };

        checkContrast = mkOption {
          type = types.bool;
          default = true;
        };

        extraConfig = mkOption {
          type = toml.type;
          default = {};
        };
      };

      static.theme = mkOption {
        type = types.str;
        description = "name from `wallust theme --help`";
      };
    };

    config = {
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
  };
}
