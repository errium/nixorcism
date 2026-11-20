{
  flake.modules.nixos.programs'ayugram = {pkgs, ...}: {
    hj.packages = with pkgs; [ayugram-desktop];

    nixorcism.preserve.user.directories = [
      ".cache/AyuGramDesktop"
      {
        directory = ".local/share/AyuGramDesktop";
        mode = "0700";
      }
    ];
  };
}
