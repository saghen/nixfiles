{ inputs, pkgs, ... }:
{
  boot.kernelModules = [ "ntsync" ];

  # controller support
  hardware.xone.enable = true;

  # gpu overclocking/undervolting: overdrive unlocks pp_od_clk_voltage (amdgpu.ppfeaturemask),
  # lact manages clocks, voltage offset, power limit and fan curves
  hardware.amdgpu.overdrive.enable = true;
  services.lact.enable = true;

  # games
  programs.steam = {
    enable = true;
    extraPackages = with pkgs; [ mangohud gamescope ];
    extraCompatPackages = [ pkgs.proton-ge-bin ];
    localNetworkGameTransfers.openFirewall = true;
    protontricks.enable = true;
  };
}
