{
  flake.modules.nixos.virtual-nix = {inputs, ...}: {
    imports = [inputs.disko.nixosModules.disko];

    # NOTE: VM specific (& very important). It won't work without this.
    boot.zfs.devNodes = "/dev/disk/by-partlabel";

    disko.devices.disk.main = {
      device = "/dev/vda";
      type = "disk";
      content.type = "gpt";

      content.partitions.esp = {
        priority = 1;
        size = "256M";
        type = "EF00";
        content = {
          type = "filesystem";
          format = "vfat";
          mountpoint = "/boot";
          mountOptions = ["umask=0077"];
        };
      };

      content.partitions.root = {
        size = "100%";
        content = {
          type = "zfs";
          pool = "zroot";
        };
      };
    };

    disko.devices.zpool.zroot = {
      type = "zpool";

      rootFsOptions = {
        acltype = "posixacl";
        atime = "off";
        compression = "zstd";
        dnodesize = "auto";
        mountpoint = "none";
        xattr = "sa";
      };

      options = {
        ashift = "12";
        autotrim = "on";
      };

      datasets.root = {
        type = "zfs_fs";
        mountpoint = "/";
        postCreateHook = "zfs snapshot zroot/root@blank";
      };

      datasets.nix = {
        type = "zfs_fs";
        mountpoint = "/nix";
        options.atime = "off";
      };

      datasets.persistent = {
        type = "zfs_fs";
        mountpoint = "/persistent";
      };
    };
  };
}
