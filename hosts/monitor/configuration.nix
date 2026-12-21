{ profiles, suites, ... }: {
  imports =
    with suites;
    core
    ++ hcloud
    ++ web
    ++ (with profiles; [
      applications.glitchtip.default
      communications.grafana-to-ntfy.default
      communications.ntfy.default
      monitoring.healthchecks.default
      monitoring.loki.default
      monitoring.rsyslogd
      monitoring.thanos.default
      observability.gatus.default
      observability.grafana
      observability.uptime-kuma
      security.auditd
      security.crowdsec.bouncers.caddy
      security.crowdsec.bouncers.firewall
      security.crowdsec.integrations.auditd
      security.crowdsec.integrations.authelia
      security.crowdsec.integrations.caddy
      security.crowdsec.server
      telemetry.prometheus-ping-exporter
      telemetry.vector.syslog
    ])
    ++ [
      ./profiles/authelia
      ./profiles/caddy.nix
      ./profiles/crowdsec/default.nix
      ./profiles/gatus.nix
      ./profiles/prometheus.nix
      ./profiles/prometheus-ping-exporter.nix
      ./profiles/grafana/default.nix
      ./profiles/healthchecks/default.nix
    ]
    ++ [
      ./disk-config.nix
      ./hardware-configuration.nix
    ];

  deployment = {
    vmType = "hcloud";
    tags = [ "@external" ];
  };

  services.loki.configuration = {
    common.ring.instance_interface_names = [ "enp1s0" ];
    ingester.lifecycler.interface_names = [ "enp1s0" ];
  };

  system.stateVersion = "24.05";
}
