# TODO: Fix hardcoding (?)
{
  flake.modules.nixos.core'extras = {
    config,
    lib,
    pkgs,
    ...
  }: let
    zfs = (config.fileSystems."/".fsType or null) == "zfs";
    rootDataset = config.fileSystems."/".device;
    rootPool =
      rootDataset
      |> lib.splitString "/"
      |> lib.head;

    latestZfsKernel = let
      zfsModule = config.boot.zfs.package.kernelModuleAttribute;
      isMainline = name: builtins.match "linux_[0-9]+_[0-9]+" name != null;
      isUsable = kernel: (builtins.tryEval kernel).success && !kernel.${zfsModule}.meta.broken;
    in
      pkgs.linuxKernel.packages
      |> lib.filterAttrs (name: kernel: isMainline name && isUsable kernel)
      |> builtins.attrValues
      |> lib.sort (a: b: lib.versionOlder a.kernel.version b.kernel.version)
      |> lib.last;
  in {
    config = lib.mkIf zfs {
      services.zfs.autoScrub = {
        enable = true;
        interval = "monthly";
      };

      # This is needed for zfs to work.
      networking.hostId = "00000000"; # call_куратор() 👾
      boot.kernelPackages = latestZfsKernel;
      boot.supportedFilesystems = ["zfs"];
      boot.zfs.forceImportRoot = true;

      # Rollback root dataset to blank snapshot on every boot.
      # WARN: only @blank is hardcoded, pool and dataset come from disko.
      boot.initrd.systemd.services.rollback = lib.mkIf config.nixorcism.preservation.enable {
        description = "ZFS rollback to @blank";
        wantedBy = ["initrd.target"];

        requires = ["zfs-import-${rootPool}.service"];
        after = ["zfs-import-${rootPool}.service"];
        before = ["sysroot.mount"];

        unitConfig.DefaultDependencies = false;
        serviceConfig.Type = "oneshot";

        path = [config.boot.zfs.package];
        script = "zfs rollback -r ${rootDataset}@blank";
      };
    };
  };
}
