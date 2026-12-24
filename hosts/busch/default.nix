{ inputs, outputs, config, lib, pkgs, ... }:

{
  imports =
    [
      ./disko.nix
      ./secrets.nix
      ./zfs-pools.nix

      ../../modules/nix.nix
      ../../modules/auto-upgrade.nix
      ../../users/julius/nixos-server.nix
      ../../modules/locale.nix
      ../../modules/server-cli.nix
      ../../modules/sshd.nix
      "${inputs.secrets}/modules/opkssh.nix"

      ../../modules/intel-cpu.nix
      # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];
  # Use the GRUB 2 boot loader.
  boot = {
    loader.grub = {
      enable = true;
    };
    tmp.useTmpfs = true;
  };

  system.autoUpgrade.allowReboot = false;

  networking.hostName = "busch"; # Define your hostname.
  networking.hostId = "984a3f40";

  services = {
    netbird = {
      useRoutingFeatures = "both";
      clients.wt0 = {
        hardened = false;
        login = {
          enable = true;
          setupKeyFile = (pkgs.writeText "setupKey" ''
            A99F5508-D543-40B7-A31A-A8931B1AE246
          '').outPath;
        };
        port = 51820;
        environment = {
          NB_MANAGEMENT_URL = "https://netbird.jfreudenberger.de";
        };
      };
    };
    beszel.agent = {
      enable = true;
      environment = {
        HUB_URL = "https://beszel.jfreudenberger.de";
        DISABLE_SSH = "true";
      };
      environmentFile = config.age.secrets.beszel.path;
    };
  };
  systemd.services.${config.services.netbird.clients.wt0.service.name}.path = [ pkgs.shadow ];

  nix.settings = {
    substituters = [
      "https://cache.saumon.network/proxmox-nixos"
    ];
    trusted-public-keys = [
      "proxmox-nixos:D9RYSWpQQC/msZUWphOY2I5RLH5Dd6yQcaHIuug7dWM="
    ];
  };

  services = {
    proxmox-ve = {
      enable = true;
      ipAddress = "192.168.7.252";

      # Make vmbr0 bridge visible in Proxmox web interface
      bridges = [ "vmbr0" "vmbr1" ];
    };
    openiscsi = {
      enable = true;
      name = "busch";
    };
  };

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  hardware.ksm.enable = true; # Linux kernel Same-Page Merging, useful when having multiple VMs with same OS

  networking.useDHCP = false;

  systemd.network = {
    enable = true;

    networks."10-lan" = {
      matchConfig.Name = [ "enp0s25" ];
      networkConfig = {
        Bridge = "vmbr0";
      };
    };

    netdevs."vmbr0" = {
      netdevConfig = {
        Name = "vmbr0";
        Kind = "bridge";
      };
    };

    networks."10-lan-bridge" = {
      matchConfig.Name = "vmbr0";
      networkConfig = {
        IPv6AcceptRA = true;
        DHCP = "ipv4";
      };
      linkConfig.RequiredForOnline = "routable";
    };

    netdevs."vmbr1" = {
      netdevConfig = {
        Name = "vmbr1";
        Kind = "bridge";
      };
    };

    networks."20-vm-bridge" = {
      matchConfig.Name = "vmbr1";
      address = [ "10.10.10.1/24" ];
      networkConfig = {
        ConfigureWithoutCarrier = true;
        IPv6AcceptRA = false;
      };
      linkConfig.RequiredForOnline = "no";
    };
  };

  systemd.services.disable-tso-enp0s25 = {
    description = "Disable TSO on enp0s25";

    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-udev-settle.service" ];
    wants = [ "systemd-udev-settle.service" ];

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.ethtool}/bin/ethtool -K enp0s25 tso off";
      RemainAfterExit = true;
    };
  };

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.05"; # Did you read the comment?
}
