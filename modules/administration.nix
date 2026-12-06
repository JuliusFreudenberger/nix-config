{
  pkgs,
  lib,
  ...
}: {
  environment.systemPackages = with pkgs; [
    remmina
    gparted

    teleport_18.client
    opkssh
    nix-output-monitor
  ];

}
