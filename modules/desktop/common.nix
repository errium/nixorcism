{
  flake.modules.nixos.core'extras = {
    config,
    lib,
    pkgs,
    ...
  }: {
    options.nixorcism.graphical =
      lib.mkEnableOption "stuff for graphical session";

    config = lib.mkIf config.nixorcism.graphical {
      # Fonts
      fonts.packages = with pkgs; [
        corefonts
        dejavu_fonts
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        unifont
        nerd-fonts.symbols-only
      ];

      fonts.enableDefaultPackages = true;

      # Sound
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        wireplumber.enable = true;
      };

      security.rtkit.enable = true;

      nixorcism.preserve.user.directories = [".local/state/wireplumber"];

      # xkb
      services.xserver = {
        xkb.layout = "us,ru";
        xkb.options = "grp:alt_shift_toggle";
        autoRepeatDelay = 300;
        autoRepeatInterval = 35;
      };

      # Misc
      environment.variables.NIXOS_OZONE_WL = "1";
      services.gvfs.enable = true;
    };
  };
}
