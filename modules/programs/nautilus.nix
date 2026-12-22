{
  flake.modules.nixos.programs'nautilus = {pkgs, ...}: {
    hm.home.packages = with pkgs; [
      nautilus
      sushi
    ];

    nixorcism.preserve.user.directories = [
      ".config/nautilus"
      ".local/share/nautilus"
    ];
  };
}
