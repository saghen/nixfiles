{
  pkgs,
  lib,
  inputs,
  config,
  ...
}:
{
  # enable linux-firmware
  hardware.enableRedistributableFirmware = true;

  # cachyos kernel
  nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
  nix.settings = {
    extra-substituters = [ "https://cache.lantian.pub/lantian" ];
    extra-trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
  };
  powerManagement.cpuFreqGovernor = lib.mkIf (!config.machine.optimizePower) "performance";

  boot = {
    # stock kernel when optimizing for power, since the cachyos build is tuned for performance
    kernelPackages =
      if config.machine.optimizePower then
        pkgs.linuxPackages_latest
      else
        # bore outperforms eevdf in games
        pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto-zen4;

    # 1000hz keyboard polling rate
    # who knows if that actually does anything
    kernelParams = [
      "quiet"
      "usbhid.kbpoll=1"
      "split_lock_detect=off" # slight gaming speed-up potentially (unmeasured)
      "fbcon=vc:2-63" # keep the text console off tty1 so that boot messages don't get shown
    ];

    kernel.sysctl = {
      "net.ipv4.tcp_congestion_control" = lib.mkIf (!config.machine.optimizePower) "bbr";
      "vm.max_map_count" = 1048576;

      # flush writes more frequently
      "vm.dirty_bytes" = 268435456;
      "vm.dirty_background_bytes" = 67108864;

      # wake kswapd earlier (1.25% of RAM gap between watermarks, default 0.1%)
      # so allocations in game threads rarely fall into direct reclaim
      "vm.watermark_scale_factor" = 125;
    };

    # multi-gen lru, much better performance under memory pressure
    kernel.sysfs.kernel.mm.lru_gen.min_ttl_ms = 1000;

    loader = {
      efi.canTouchEfiVariables = true;
      # hidden unless a key (e.g. space) is held/spammed while booting
      timeout = 0;
      systemd-boot.enable = true;
    };

    # slightly faster boot due to smaller read, nix defaults to -10
    initrd.compressorArgs = [
      "-19"
      "-T0"
    ];

    # loading animation and LUKS password prompt
    plymouth = {
      enable = true;
      theme = "breeze";
    };
  };

  # leave plymouth's last frame on screen until niri starts
  systemd.services.plymouth-quit.serviceConfig.ExecStart = [
    ""
    "-${config.boot.plymouth.package}/bin/plymouth quit --retain-splash"
  ];
}
