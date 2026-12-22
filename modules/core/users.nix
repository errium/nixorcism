{
  flake.modules.nixos.core = {config, ...}: let
    inherit (config.nixorcism) preservation username;

    passwordRoot =
      if preservation.enable
      then "/persistent/etc/passwords"
      else "/etc/passwords";
  in {
    users.users = {
      # main user
      ${username} = {
        isNormalUser = true;
        description = username;
        hashedPasswordFile = "${passwordRoot}/${username}";
        extraGroups = ["dialout" "networkmanager" "render" "video" "wheel"];
      };

      # root
      root.hashedPasswordFile = "${passwordRoot}/root";
    };

    # Keep password hashes across impermanent root resets.
    nixorcism.preserve.directories = ["/etc/passwords"];
  };
}
