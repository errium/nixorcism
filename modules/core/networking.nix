{
  flake.modules.nixos.core = {
    networking = {
      firewall.enable = true;
      nftables.enable = true; # Firewall backend

      networkmanager = {
        enable = true;
        dns = "systemd-resolved";
      };
    };

    # NM hands its DNS to resolved, so it has to exist on every host.
    # Upstreams, DoT and DNSSEC are policy, see system'hardening.
    services.resolved.enable = true;

    nixorcism.preserve.directories = ["/etc/NetworkManager/system-connections"];
  };
}
