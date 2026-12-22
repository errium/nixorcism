{
  # ZRAM rules!! I want it on all my machines.
  flake.modules.nixos.core'extras = {
    zramSwap = {
      enable = true;
      algorithm = "lz4";
      memoryPercent = 100;
      priority = 100;
    };
  };
}
