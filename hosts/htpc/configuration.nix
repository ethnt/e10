{
  suites,
  profiles,
  pkgs,
  secrets,
  ...
}:
{
  imports =
    with suites;
    core
    ++ proxmox-vm
    ++ [
      profiles.filesystems.blockbuster
      profiles.filesystems.files.personal
      profiles.hardware.nvidia
      profiles.services.meilisearch.default
      profiles.media-management.audiobookshelf
      profiles.media-management.bazarr.default
      profiles.media-management.decluttarr.default
      profiles.media-management.dupearr.default
      profiles.media-management.koito
      profiles.media-management.multi-scrobbler.default
      profiles.media-management.plex
      profiles.media-management.profilarr.default
      profiles.media-management.prowlarr.default
      profiles.media-management.radarr.default
      profiles.media-management.sabnzbd.default
      profiles.media-management.seerr
      profiles.media-management.silo.default
      profiles.media-management.sonarr.default
      profiles.media-management.tautulli
      profiles.media-management.tracearr.default
      profiles.media-management.tunarr
      profiles.media-management.wizarr
      profiles.services.attic-watch-store.default
      profiles.sharing.nfs-client
      profiles.telemetry.prometheus-bazarr-exporter
      profiles.telemetry.prometheus-dcgm-exporter
      profiles.telemetry.prometheus-plex-exporter.default
      profiles.telemetry.prometheus-prowlarr-exporter
      profiles.telemetry.prometheus-radarr-exporter
      profiles.telemetry.prometheus-sabnzbd-exporter
      profiles.telemetry.prometheus-sonarr-exporter
      profiles.virtualisation.podman
    ]
    ++ [
      ./hardware-configuration.nix
      ./disk-config.nix
    ]
    ++ [ secrets.hosts.htpc.configuration ];

  deployment = {
    vmType = "proxmox";
  };

  satan.address = "10.10.2.101";

  boot.kernel.sysctl."kernel.sysrq" = 502;

  networking = {
    useDHCP = false;
    nameservers = [ "10.10.0.1" ];

    vlans.vlan10 = {
      id = 10;
      interface = "enp6s18";
    };

    interfaces = {
      vlan10.ipv4 = {
        routes = [
          {
            address = "0.0.0.0";
            prefixLength = 0;
            via = "10.10.0.1";
            options.src = "10.10.2.101";
            options.onlink = "";
          }
        ];
        addresses = [
          {
            address = "10.10.2.101";
            prefixLength = 16;
          }
        ];
      };
    };
  };

  environment.systemPackages = with pkgs; [ mediainfo ];

  services.restic.backups = {
    system-omnibus.exclude = [
      "/var/lib/sabnzbd/downloads"
      "/var/lib/plex/transcodes"
      "/var/lib/fileflows/Temp"
    ];

    system-rsync-net.exclude = [
      "/var/lib/sabnzbd/downloads"
      "/var/lib/plex/transcodes"
      "/var/lib/fileflows/Temp"
    ];
  };

  system.stateVersion = "24.05";
}
