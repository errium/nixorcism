{
  flake.modules.nixos.programs'git = {
    # System-wide
    programs.git.enable = true;

    # User-specific
    hm.programs.git = {
      enable = true;

      settings = {
        # WARN: Hardcode.
        user.name = "Errium";
        user.email = "197423581+Errium@users.noreply.github.com";

        init.defaultBranch = "main";
        pull.rebase = true;
        push.autoSetupRemote = true;
      };
    };
  };
}
