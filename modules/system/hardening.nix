{
  flake.modules.nixos.system'hardening = {pkgs, ...}: {
    # General
    environment.systemPackages = with pkgs; [aide];
    security.auditd.enable = true;
    security.polkit.enable = true; # TODO: Move to a separate module (?)

    # https://github.com/V4bel/dirtyfrag
    boot.blacklistedKernelModules = ["esp4" "esp6" "rxrpc"];

    # Kernel tweaks
    boot.kernel.sysctl = {
      "kernel.dmesg_restrict" = 1; # hide dmesg from unprivileged users
      "kernel.kptr_restrict" = 2; # hide kernel addresses from /proc

      "net.ipv4.tcp_syncookies" = 1; # mitigate SYN flood attacks
      "net.ipv4.conf.all.send_redirects" = 0; # don't act as a router

      "net.ipv4.conf.all.rp_filter" = 1; # drop packets with spoofed source IPs
      "net.ipv6.conf.all.rp_filter" = 1;

      "net.ipv4.conf.all.accept_redirects" = 0; # ignore ICMP redirects (MITM vector)
      "net.ipv6.conf.all.accept_redirects" = 0;
    };

    # TODO: Test, make sure DNS is strict.
    # DNS, strict DoT + DNSSEC through Quad9.
    # Breaks on networks that block 853 and on captive portals.
    services.resolved.settings.Resolve = {
      DNS = "9.9.9.9#dns.quad9.net";
      DNSOverTLS = "true";
      DNSSEC = "true";
      Domains = "~.";
    };
  };
}
