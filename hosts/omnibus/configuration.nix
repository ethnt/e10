{
  config,
  pkgs,
  suites,
  profiles,
  ...
}:
{
  imports =
    with suites;
    core
    ++ proxmox-vm
    ++ [
      profiles.backups.restic-rest.default
      profiles.communications.postfix.default
      profiles.databases.postgresql
      profiles.hardware.nvme
      profiles.services.attic-watch-store.default
      profiles.services.atticd.default
      profiles.services.opencloud.default
      profiles.sharing.nfs-server
      profiles.sharing.samba
      profiles.telemetry.prometheus-smartctl-exporter
      profiles.telemetry.prometheus-zfs-exporter
      profiles.telemetry.smartd
      profiles.users.blockbuster
      profiles.users.ethan
      profiles.users.files
      profiles.users.nicole
      profiles.users.proxmox
    ]
    ++ [
      ./hardware-configuration.nix
      ./disk-config.nix
    ];

  boot = {
    loader.grub.devices = [ "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_drive-scsi0" ];

    extraModprobeConfig = ''
      options zfs zfs_arc_min=8589934592 # 8 GiB
      options zfs zfs_arc_max=85899345920 # 80 GiB
    '';
  };

  deployment = {
    vmType = "proxmox";
  };

  satan.address = "10.10.1.101";

  networking = {
    useDHCP = false;
    nameservers = [ "10.10.0.1" ];

    vlans.vlan10 = {
      id = 10;
      interface = "ens18";
    };

    interfaces = {
      vlan10.ipv4 = {
        routes = [
          {
            address = "0.0.0.0";
            prefixLength = 0;
            via = "10.10.0.1";
            options.src = "10.10.1.101";
            options.onlink = "";
          }
        ];
        addresses = [
          {
            address = "10.10.1.101";
            prefixLength = 16;
          }
        ];
      };
    };
  };

  services.nfs.server.exports =
    let
      blockbusterOptions = "rw,sync,no_subtree_check,insecure,crossmnt,all_squash,anonuid=${toString config.users.users.blockbuster.uid},anongid=${toString config.users.groups.blockbuster.gid}";
      filesOptions = "rw,sync,no_subtree_check,insecure,crossmnt,all_squash,anonuid=${toString config.users.users.files.uid},anongid=${toString config.users.groups.files.gid}";
    in
    ''
      ${config.disko.devices.zpool.blockbuster.datasets.root.mountpoint} 192.168.0.0/16(${blockbusterOptions}) 100.64.0.0/10(${blockbusterOptions}) 10.10.0.0/16(${blockbusterOptions})
      ${config.disko.devices.zpool.files.datasets.root.mountpoint} 192.168.0.0/16(${filesOptions}) 100.64.0.0/10(${filesOptions}) 10.10.0.0/16(${filesOptions})
    '';

  services.samba.settings = {
    proxmox = {
      path = "/data/files/proxmox";
      browseable = "no";
      "read only" = "no";
      "guest ok" = "no";
      "create mask" = "0644";
      "directory mask" = "0755";
      "force user" = config.users.users.proxmox.name;
    };

    personal = {
      path = "/data/files/personal";
      browseable = "no";
      "read only" = "no";
      "guest ok" = "no";
      "create mask" = "0644";
      "directory mask" = "0755";
      "force user" = config.users.users.ethan.name;
      "valid users" = config.users.users.ethan.name;
    };

    nicole = {
      path = "/data/files/nicole";
      browseable = "yes";
      "read only" = "no";
      "guest ok" = "no";
      "create mask" = "0644";
      "directory mask" = "0755";
      "force user" = config.users.users.nicole.name;
      "force group" = config.users.users.nicole.group;
    };
  };

  environment.systemPackages = with pkgs; [
    yt-dlp
    mbuffer
    pv
    util-linux
  ];

  services.restic.backups.files-rsync-net = {
    initialize = true;
    repository = "sftp://de2228@de2228.rsync.net/${config.networking.hostName}/files";
    extraOptions = [ "sftp.args='-i ${config.sops.secrets.rsync_net_ssh_key.path}'" ];
    passwordFile = config.sops.secrets.restic_backup_password.path;
    paths = [ "/data/files" ];
    exclude = [
      "/data/files/services/restic"
      "/data/files/backup"
      "/data/files/personal/**/Creators"
    ];
    timerConfig = {
      OnCalendar = "01:30";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
    pruneOpts = [
      "--keep-daily 1"
      "--keep-weekly 1"
      "--keep-monthly 1"
    ];
  };

  system.stateVersion = "24.05";
}
