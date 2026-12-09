{
  flake.modules.nixos.programs'nautilus = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      nautilus
      sushi
    ];

    nixorcism.preserve.user.directories = [
      ".config/nautilus"
      ".local/share/nautilus"
    ];
  };
}
