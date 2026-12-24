{
  config,
  lib,
  ...
}:
let
  cfg = config.vm;
in {

  options.vm = {
    id = lib.mkOption {
      description = "VM ID in Proxmox. Used for private network IP address";
      type = lib.types.int;
    };
  };

  config = {
    networking.useDHCP = false;

    systemd.network = {
      enable = true;

      networks."10-lan" = {
        matchConfig.Name = [ "ens18" "enp*s18" ];
        networkConfig = {
          DHCP = "ipv4";
          IPv6AcceptRA = true;
        };
        linkConfig.RequiredForOnline = "routable";
      };

      networks."20-internal" = {
        matchConfig.Name = [ "ens19" "enp*s19" ];
        address = [ "10.10.10.${toString cfg.id}/24" ];
        networkConfig.IPv6AcceptRA = false;
        linkConfig.RequiredForOnline = "no";
      };
    };
  };

}
