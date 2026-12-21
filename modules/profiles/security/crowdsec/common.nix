{ config, pkgs, ... }:
let
  nonIpPassthrough = (pkgs.formats.yaml { }).generate "non-ip-passthrough.yaml" {
    name = "custom/non-ip-passthrough";
    description = "Let non-IP alerts through s00-enrich so s01-whitelist applies to them";
    filter = "evt.Overflow.Alert.GetScope() != 'Ip'";
    onsuccess = "next_stage";
    statics = [
      {
        meta = "alert_scope";
        expression = "evt.Overflow.Alert.GetScope()";
      }
    ];
  };
in
{
  services.crowdsec = {
    enable = true;
    autoUpdateService = true;
    hub = {
      collections = [
        "crowdsecurity/linux"
        "crowdsecurity/iptables"
        "crowdsecurity/sshd"
      ];
    };
    settings = {
      config.api.client.credentials_path = config.sops.templates.crowdsec_lapi_credentials.path;

      postOverflows.s01Whitelist = [
        {
          name = "custom/network-external-ip";
          description = "Whitelist network external IP";
          whitelist = {
            reason = "Trusted IP";
            expression = [ ''evt.Overflow.Alert.Source.IP in LookupHost("home.e10.network")'' ];
          };
        }
      ];

      parsers.s02Enrich = [
        {
          name = "custom/tailnet-whitelist";
          description = "Whitelist trusted tailnet subnets";
          whitelist = {
            reason = "Trusted tailnet peer";
            cidr = [
              "100.64.0.0/10"
              "fd7a:115c:a1e0::/48"
            ];
          };
        }
      ];

      acquisitions = [
        {
          source = "journalctl";
          journalctl_filter = [ "_SYSTEMD_UNIT=sshd.service" ];
          labels.type = "syslog";
        }
        {
          source = "journalctl";
          journalctl_filter = [ "_TRANSPORT=kernel" ];
          labels.type = "syslog";
        }
      ];
    };
  };

  networking.firewall.logRefusedConnections = true;

  systemd.tmpfiles.settings."10-crowdsec"."${config.services.crowdsec.settings.config.config_paths.config_dir}/postoverflows/s00-enrich/0-nixos-non-ip-passthrough.yaml"."L+".argument =
    toString nonIpPassthrough;

  systemd.services.crowdsec.restartTriggers = [
    (builtins.toJSON config.services.crowdsec.hub)
    nonIpPassthrough
  ];
}
