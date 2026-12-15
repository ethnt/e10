{ config, ... }: {
  services.redis.servers.blocky.enable = true;

  services.blocky.settings.redis = {
    address = config.services.redis.servers.blocky.unixSocket;
  };

  systemd.services.blocky = {
    after = [ "redis-blocky.service" ];
    serviceConfig.SupplementaryGroups = [ config.services.redis.servers.blocky.group ];
  };

  services.prometheus.exporters.redis = {
    enable = true;
    extraFlags = [ "--redis.addr=unix://${config.services.redis.servers.blocky.unixSocket}" ];
  };

  systemd.services.prometheus-redis-exporter.serviceConfig.SupplementaryGroups = [
    config.services.redis.servers.blocky.group
  ];
}
