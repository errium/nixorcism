{
  flake.modules.nixos.core'extras = {
    config,
    lib,
    ...
  }: {
    options.nixorcism.shellAliases = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {};
      description = "Shell aliases, per-module, merged into one big attrset.";
    };

    config = let
      inherit (config.nixorcism) confDir;
    in {
      # Global aliases
      environment.shellAliases = {
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";
        exot = "exit"; # 🤡
        la = "ls -a";
        ll = "ls -lh";
        lla = "ls -lah";
      };

      # User-only aliases
      nixorcism.shellAliases = {
        cc = "cd ~/.config";
        cf = "cd ${confDir}";
        rmf = "rm -rf";
      };

      # Integrations
      hm.home.shell = {
        enableShellIntegration = true;
        # Keep fallback Bash minimal.
        enableBashIntegration = false;
      };
    };
  };
}
