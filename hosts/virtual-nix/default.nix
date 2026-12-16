# WARN: Stub.
# This file won't work.
# It's filled with random crap from other host, just for nix flake check to pass.
{
  flake.modules.nixos.virtual-nix = {
    lib,
    config,
    modulesPath,
    ...
  }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];

    boot.initrd.availableKernelModules = ["nvme" "xhci_pci" "usbhid"];
    boot.initrd.kernelModules = [];
    boot.kernelModules = ["kvm-amd"];
    boot.extraModulePackages = [];

    fileSystems."/" = {
      device = "zroot/root";
      fsType = "zfs";
    };

    fileSystems."/persistent" = {
      device = "zroot/persistent";
      fsType = "zfs";
    };

    fileSystems."/nix" = {
      device = "zroot/nix";
      fsType = "zfs";
    };

    fileSystems."/etc/ssh" = {
      device = "/persistent/etc/ssh";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/etc/passwords" = {
      device = "/persistent/etc/passwords";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/etc/NetworkManager/system-connections" = {
      device = "/persistent/etc/NetworkManager/system-connections";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.cache/AyuGramDesktop" = {
      device = "/persistent/home/errium/.cache/AyuGramDesktop";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.cache/fastfetch" = {
      device = "/persistent/home/errium/.cache/fastfetch";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.cache/fish" = {
      device = "/persistent/home/errium/.cache/fish";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.cache/net.imput.helium" = {
      device = "/persistent/home/errium/.cache/net.imput.helium";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.cache/noctalia" = {
      device = "/persistent/home/errium/.cache/noctalia";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.cache/opencode" = {
      device = "/persistent/home/errium/.cache/opencode";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.cache/spotify" = {
      device = "/persistent/home/errium/.cache/spotify";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.codex" = {
      device = "/persistent/home/errium/.codex";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.config/nautilus" = {
      device = "/persistent/home/errium/.config/nautilus";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.config/net.imput.helium" = {
      device = "/persistent/home/errium/.config/net.imput.helium";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.config/noctalia" = {
      device = "/persistent/home/errium/.config/noctalia";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.config/spotify" = {
      device = "/persistent/home/errium/.config/spotify";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.config/opencode" = {
      device = "/persistent/home/errium/.config/opencode";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.config/vesktop" = {
      device = "/persistent/home/errium/.config/vesktop";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/share/AyuGramDesktop" = {
      device = "/persistent/home/errium/.local/share/AyuGramDesktop";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/share/fish" = {
      device = "/persistent/home/errium/.local/share/fish";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/share/keyrings" = {
      device = "/persistent/home/errium/.local/share/keyrings";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/share/nautilus" = {
      device = "/persistent/home/errium/.local/share/nautilus";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/share/opencode" = {
      device = "/persistent/home/errium/.local/share/opencode";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/share/zoxide" = {
      device = "/persistent/home/errium/.local/share/zoxide";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/state/comma" = {
      device = "/persistent/home/errium/.local/state/comma";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/state/noctalia" = {
      device = "/persistent/home/errium/.local/state/noctalia";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/state/opencode" = {
      device = "/persistent/home/errium/.local/state/opencode";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.local/state/wireplumber" = {
      device = "/persistent/home/errium/.local/state/wireplumber";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/.ssh" = {
      device = "/persistent/home/errium/.ssh";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/Desktop" = {
      device = "/persistent/home/errium/Desktop";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/Documents" = {
      device = "/persistent/home/errium/Documents";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/Downloads" = {
      device = "/persistent/home/errium/Downloads";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/Music" = {
      device = "/persistent/home/errium/Music";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/Pictures" = {
      device = "/persistent/home/errium/Pictures";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/Projects" = {
      device = "/persistent/home/errium/Projects";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/Videos" = {
      device = "/persistent/home/errium/Videos";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/home/errium/nixorcism" = {
      device = "/persistent/home/errium/nixorcism";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/var/db/sudo" = {
      device = "/persistent/var/db/sudo";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/var/lib/bluetooth" = {
      device = "/persistent/var/lib/bluetooth";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/var/lib/nixos" = {
      device = "/persistent/var/lib/nixos";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/var/lib/systemd/coredump" = {
      device = "/persistent/var/lib/systemd/coredump";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/var/lib/systemd/timers" = {
      device = "/persistent/var/lib/systemd/timers";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/var/log" = {
      device = "/persistent/var/log";
      fsType = "none";
      options = ["bind"];
    };

    fileSystems."/boot" = {
      device = "/dev/disk/by-uuid/1DCC-C36E";
      fsType = "vfat";
      options = ["fmask=0077" "dmask=0077"];
    };

    swapDevices = [
      {device = "/dev/disk/by-uuid/eacf383e-0b36-4715-b4fa-97dd4d5c2636";}
    ];

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    networking.hostId = "00000000";
    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    boot.loader.grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      useOSProber = true;
    };
  };
}
