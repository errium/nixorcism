{
  flake.modules.nixos.programs'ayugram = {pkgs, ...}: {
    hm.home.packages = [pkgs.ayugram-desktop];

    nixorcism.preserve.user.directories = [
      ".cache/AyuGramDesktop"
      {
        directory = ".local/share/AyuGramDesktop";
        mode = "0700";
      }
    ];
  };
}
