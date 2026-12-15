let
  # Toggle for turning all endpoints off for maintenance
  maintenance = false;
in
{ lib, ... }: {
  services.gatus = {
    settings = {
      ui = {
        title = "E10 - Status";
        description = "Status of E10 services";
        header = "E10";
        logo = "https://e10.land/favicon.ico";
        default-sort-by = "group";
      };
      alerting.ntfy = {
        topic = "status-alerts";
        url = "https://ntfy.e10.camp/";
        token = "$NTFY_TOKEN";
      };
      endpoints =
        let
          mkEndpoint =
            {
              name,
              url,
              group,
              interval ? "60s",
              conditions ? [ "[STATUS] == 200" ],
              protected ? false,
              extraConfig ? { },
            }:
            (
              {
                inherit
                  name
                  url
                  group
                  interval
                  conditions
                  ;
                enabled = !maintenance;
                alerts = [
                  {
                    enabled = true;
                    type = "ntfy";
                    description = "healthcheck failed";
                    send-on-resolved = true;
                  }
                ];
              }
              // extraConfig
              // lib.optionalAttrs protected {
                headers = {
                  Authorization = "Basic $AUTHELIA_BASIC_AUTH";
                };
              }
            );
          gateway = [
            (mkEndpoint {
              name = "Caddy";
              url = "http://gateway:2021/metrics";
              group = "Gateway";
            })
            (mkEndpoint {
              name = "Authelia";
              url = "https://auth.e10.camp";
              group = "Gateway";
            })
            (mkEndpoint {
              name = "LLDAP";
              url = "https://ldap.e10.camp";
              group = "Gateway";
            })
            (mkEndpoint {
              name = "Prometheus Node Exporter";
              url = "http://gateway:9100";
              group = "Gateway";
            })
          ];
          omnibus = [
            (mkEndpoint {
              name = "Prometheus Node Exporter";
              url = "http://omnibus:9100";
              group = "Omnibus";
            })
            (mkEndpoint {
              name = "Prometheus SMART Exporter";
              url = "http://omnibus:9633";
              group = "Omnibus";
            })
            (mkEndpoint {
              name = "Prometheus ZFS Exporter";
              url = "http://omnibus:9134";
              group = "Omnibus";
            })
            (mkEndpoint {
              name = "NFS";
              url = "tcp://omnibus:111";
              group = "Omnibus";
              conditions = [ "[CONNECTED] == true" ];
            })
            (mkEndpoint {
              name = "Samba";
              url = "tcp://omnibus:445";
              group = "Omnibus";
              conditions = [ "[CONNECTED] == true" ];
            })
            (mkEndpoint {
              name = "Attic";
              url = "https://cache.e10.camp";
              group = "Omnibus";
            })
          ];
          htpc = [
            (mkEndpoint {
              name = "Plex";
              url = "https://e10.video/web/index.html";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Sonarr";
              url = "https://sonarr.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Radarr";
              url = "https://radarr.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Prowlarr";
              url = "https://prowlarr.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Profilarr";
              url = "https://profilarr.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Tautulli";
              url = "https://tautulli.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Tracearr";
              url = "https://tracearr.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Tunarr";
              url = "https://tunarr.e10.camp";
              group = "HTPC";
              protected = true;
            })
            (mkEndpoint {
              name = "Bazarr";
              url = "https://bazarr.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "SABnzbd";
              url = "https://sabnzbd.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Seerr";
              url = "https://requests.e10.video";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Prometheus DCGM Exporter";
              url = "http://htpc:9400";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Prometheus Plex Exporter";
              url = "http://htpc:9000/metrics";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Prometheus Node Exporter";
              url = "http://htpc:9100";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Wizarr";
              url = "https://setup.e10.video";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Multi Scrobbler";
              url = "https://multi-scrobbler.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Koito";
              url = "https://koito.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Audiobookshelf";
              url = "https://audiobookshelf.e10.camp";
              group = "HTPC";
            })
            (mkEndpoint {
              name = "Dupearr";
              url = "http://htpc:3873";
              group = "HTPC";
            })
          ];
          whirlwind = [
            (mkEndpoint {
              name = "FileFlows";
              url = "https://fileflows.e10.camp";
              group = "Whirlwind";
              protected = true;
            })
            (mkEndpoint {
              name = "Frigate";
              url = "http://whirlwind:5000/api/stats";
              group = "Whirlwind";
              conditions = [
                "[STATUS] == 200"
                "[BODY].cameras.kitchen.camera_fps >= 0"
                "[BODY].cameras.kitchen.detection_fps >= 0"
              ];
            })
            (mkEndpoint {
              name = "Prometheus DCGM Exporter";
              url = "http://whirlwind:9400";
              group = "Whirlwind";
            })
            (mkEndpoint {
              name = "Prometheus Node Exporter";
              url = "http://whirlwind:9100";
              group = "Whirlwind";
            })
            (mkEndpoint {
              name = "Subgen";
              url = "http://whirlwind:9444";
              group = "Whirlwind";
            })
          ];
          matrix = [
            (mkEndpoint {
              name = "e10.land";
              url = "https://e10.land";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "Prometheus Node Exporter";
              url = "http://matrix:9100";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "Netbox";
              url = "https://netbox.e10.camp";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "Immich";
              url = "https://immich.e10.camp";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "CUPS";
              url = "http://matrix:631";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "Mazanoke";
              url = "https://mazanoke.e10.camp";
              group = "Matrix";
              protected = true;
            })
            (mkEndpoint {
              name = "Miniflux";
              url = "https://feeds.e10.camp";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "Paperless";
              url = "https://paperless.e10.camp";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "BentoPDF";
              url = "https://pdf.e10.camp";
              group = "Matrix";
              protected = true;
            })
            (mkEndpoint {
              name = "Caddy";
              url = "http://matrix:2021/metrics";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "Change Detection";
              url = "https://change-detection.e10.camp";
              group = "Matrix";
              protected = true;
            })
            (mkEndpoint {
              name = "Bichon";
              url = "https://bichon.e10.camp";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "Karakeep";
              url = "https://karakeep.e10.camp";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "Umami";
              url = "https://analytics.e10.camp";
              group = "Matrix";
            })
            (mkEndpoint {
              name = "Dawarich";
              url = "https://dawarich.e10.camp";
              group = "Matrix";
            })
          ];
          builder = [
            (mkEndpoint {
              name = "nix-serve";
              url = "https://cache.builder.e10.camp";
              group = "Builder";
              conditions = [ "[STATUS] == 404" ];
            })
            (mkEndpoint {
              name = "Prometheus Node Exporter";
              url = "http://builder:9100";
              group = "Builder";
            })
          ];
          controller = [
            (mkEndpoint {
              name = "Blocky (DNS)";
              url = "controller";
              group = "Controller";
              interval = "30s";
              conditions = [
                "[CONNECTED] == true"
                "[RESPONSE_TIME] < 100"
              ];
              extraConfig = {
                dns = {
                  query-name = "healthcheck.blocky";
                  query-type = "A";
                };
              };
            })
            (mkEndpoint {
              name = "Blocky (API)";
              url = "http://controller:4022/api/blocking/status";
              group = "Controller";
              interval = "30s";
              conditions = [
                "[STATUS] == 200"
                "[BODY].enabled == true"
              ];
            })
            (mkEndpoint {
              name = "Home Assistant";
              url = "https://hass.e10.camp";
              group = "Controller";
            })
            (mkEndpoint {
              name = "UniFi Controller";
              url = "https://controller:11443";
              group = "Controller";
              extraConfig.client.insecure = true;
            })
            (mkEndpoint {
              name = "Speedtest Tracker";
              url = "https://speedtest-tracker.e10.camp";
              group = "Controller";
            })
            (mkEndpoint {
              name = "Prometheus Node Exporter";
              url = "http://controller:9100";
              group = "Controller";
            })
            (mkEndpoint {
              name = "Prometheus Smokeping Exporter";
              url = "http://controller:9374";
              group = "Controller";
            })
            (mkEndpoint {
              name = "Prometheus Ping Exporter";
              url = "http://controller:9427";
              group = "Controller";
            })
            (mkEndpoint {
              name = "Prometheus Unpoller Exporter";
              url = "http://controller:9130";
              group = "Controller";
            })
          ];
          monitor = [
            (mkEndpoint {
              name = "Authelia";
              url = "https://auth.monitor.e10.camp";
              group = "Monitor";
            })
            (mkEndpoint {
              name = "Caddy";
              url = "http://monitor:2021/metrics";
              group = "Monitor";
            })
            (mkEndpoint {
              name = "Grafana";
              url = "https://grafana.e10.camp";
              group = "Monitor";
            })
            (mkEndpoint {
              name = "GlitchTip";
              url = "https://errors.e10.camp";
              group = "Monitor";
            })
            (mkEndpoint {
              name = "Loki";
              url = "tcp://monitor:3100";
              group = "Monitor";
              conditions = [ "[CONNECTED] == true" ];
            })
            (mkEndpoint {
              name = "Prometheus";
              url = "tcp://monitor:9090";
              group = "Monitor";
              conditions = [ "[CONNECTED] == true" ];
            })
            (mkEndpoint {
              name = "rsyslogd";
              url = "tcp://monitor:514";
              group = "Monitor";
              conditions = [ "[CONNECTED] == true" ];
            })
            (mkEndpoint {
              name = "Prometheus Node Exporter";
              url = "http://monitor:9100";
              group = "Monitor";
            })
            (mkEndpoint {
              name = "Prometheus Ping Exporter";
              url = "http://monitor:9427";
              group = "Monitor";
            })
            (mkEndpoint {
              name = "CrowdSec (LAPI)";
              url = "http://monitor:8010/v1/heartbeat";
              group = "Monitor";
              conditions = [ "[STATUS] == 401" ];
            })
          ];
          pikvm = [
            (mkEndpoint {
              name = "PiKVM";
              url = "https://pikvm";
              group = "PiKVM";
              extraConfig.client.insecure = true;
            })
          ];
          elderflower-kvm = [
            (mkEndpoint {
              name = "JetKVM";
              url = "http://elderflower-kvm";
              group = "Elderflower (KVM)";
              extraConfig.client.insecure = true;
            })
          ];
          fabricator = [
            (mkEndpoint {
              name = "Prometheus Node Exporter";
              url = "http://fabricator:9100";
              group = "Fabricator";
            })
          ];
          nut-network = [
            (mkEndpoint {
              name = "Network UPS Tools";
              url = "tcp://nut-network:3493";
              group = "NUT (Network)";
              conditions = [ "[CONNECTED] == true" ];
            })
            (mkEndpoint {
              name = "Prometheus NUT Exporter";
              url = "http://nut-network:9199";
              group = "NUT (Network)";
            })
          ];
          nut-homelab = [
            (mkEndpoint {
              name = "Prometheus NUT Exporter";
              url = "http://nut-homelab:9199";
              group = "NUT (Homelab)";
            })
            (mkEndpoint {
              name = "Network UPS Tools";
              url = "tcp://nut-homelab:3493";
              group = "NUT (Homelab)";
              conditions = [ "[CONNECTED] == true" ];
            })
          ];
        in
        gateway
        ++ omnibus
        ++ htpc
        ++ matrix
        ++ builder
        ++ controller
        ++ monitor
        ++ pikvm
        ++ elderflower-kvm
        ++ fabricator
        ++ nut-network
        ++ nut-homelab
        ++ whirlwind;
    };
  };
}
