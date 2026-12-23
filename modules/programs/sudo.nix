{
  flake.modules.nixos.core'extras = {
    # TODO: sudo-rs maybe?
    security.sudo = {
      enable = true;

      extraConfig = ''
        Defaults passwd_timeout=0
        Defaults timestamp_timeout=15
      '';
    };

    nixorcism.preserve.directories = ["/var/db/sudo"];

    # === Shhh, that's a secret 🤫 ===
    # security.run0 = {
    #   enable = true;
    #   sudo-shim.enable = true;
    #   persistentAuth.enable = true;
    # };
    # security.polkit.settings.Polkitd.ExpirationSeconds = "900";
  };
}
