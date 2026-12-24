{
  boot = {
    supportedFilesystems = ["zfs"];
    zfs = {
      forceImportRoot = true;
      extraPools = ["busch"];
    };
    kernelParams = let
      gibibyte = 1073741824; # 2^30
    in [
      "zfs.zfs_arc_max=${toString (16 * gibibyte)}"
      "zfs.zfs_arc_min=${toString (4 * gibibyte)}"
    ];
  };

  services.zfs.autoScrub = {
    enable = true;
    pools = ["busch" ];
    interval = "Sun 00:00:00";
  };

  services.sanoid = {
    enable = true;
    interval = "hourly";
    datasets = {
      "busch" = {
        autosnap = true;
        autoprune = true;
        recursive = true;
        monthly = 12;
      };
      "busch/docker-volumes" = {
        autosnap = true;
        autoprune = true;
        recursive = true;
        hourly = 24;
        daily = 30;
        weekly = 8;
      };
      "busch/proxmox-storage" = {
        autosnap = true;
        autoprune = true;
        recursive = true;
        daily = 30;
        weekly = 8;
      };
    };
  };

  services.nfs.server = {
    enable = true;
    nproc = 32;
    exports = ''
      /mnt/busch/docker-volumes  10.10.10.0/24(rw,no_subtree_check,all_squash,anonuid=0,anongid=0,crossmnt)
    '';
  };

}
