{ config, ... }: {
  services.crowdsec = {
    hub.collections = [ "LePresidente/authelia" ];
    settings.acquisitions = [
      {
        source = "journalctl";
        journalctl_filter = [ "_SYSTEMD_UNIT=authelia-${config.networking.hostName}.service" ];
        labels.type = "syslog";
      }
    ];
  };
}
