{ config, lib, ... }:
{
  services.crowdsec = {
    hub.collections = [ "crowdsecurity/auditd" ];

    settings = {
      postOverflows.s01Whitelist = [
        {
          name = "custom/auditd-nix-wrappers";
          description = "Whitelist wrapped binaries in the Nix store";
          whitelist = {
            reason = "Nix wrapped binaries";
            expression = [
              ''evt.Overflow.Alert.GetScenario() == 'crowdsecurity/auditd-sus-exec' && all(evt.Overflow.Alert.Events, {.GetMeta('exe') matches '^/nix/store/[^/]+/bin/\\.[^/]+-wrapped_*$'})''
            ];
          };
        }
      ];

      acquisitions = [
        {
          filenames = [ "/var/log/audit/audit.log" ];
          labels.type = "auditd";
        }
      ];
    };
  };

  security.auditd.settings.log_group = config.services.crowdsec.group;

  systemd.services.auditd.serviceConfig.LogsDirectoryMode = lib.mkForce "0750";
}
