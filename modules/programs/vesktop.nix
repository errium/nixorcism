{
  flake.modules.nixos.programs'vesktop = {impure, ...}: {
    hm.programs.vesktop.enable = true;

    hm.xdg.configFile = {
      "vesktop/settings.json".source = impure "vesktop/vesktop-settings.json";
      "vesktop/settings/settings.json".source = impure "vesktop/vencord-settings.json";
    };

    nixorcism.preserve.user.directories = [".config/vesktop"];
  };
}
