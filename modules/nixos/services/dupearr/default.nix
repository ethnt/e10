{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.dupearr;
in
{
  options.services.dupearr = {
    enable = mkEnableOption "dupearr";

    package = mkOption {
      type = types.package;
      default = pkgs.dupearr;
    };

    dataDir = mkOption {
      type = types.path;
      default = "/var/lib/dupearr";
    };

    user = mkOption {
      type = types.str;
      default = "dupearr";
    };

    group = mkOption {
      type = types.str;
      default = "dupearr";
    };

    server = {
      bindAddress = mkOption {
        type = types.str;
        default = "127.0.0.1";
      };

      port = mkOption {
        type = types.port;
        default = 3873;
      };

      urlBase = mkOption {
        type = types.nullOr types.str;
        default = null;
      };
    };

    auth = {
      apiKeyFile = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      method = mkOption {
        type = types.enum [
          "Forms"
          "External"
          "None"
        ];
        default = "Forms";
      };

      trustedProxies = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      allowedHosts = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      required = mkOption {
        type = types.bool;
        default = true;
      };
    };

    log = {
      level = mkOption {
        type = types.enum [
          "trace"
          "debug"
          "info"
          "warn"
          "error"
        ];
        default = "info";
      };

      sizeLimit = mkOption {
        type = types.int;
        default = 1;
      };
    };

    app = {
      instanceName = mkOption {
        type = types.str;
        default = "Dupearr";
      };
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
    };
  };

  config = mkIf cfg.enable {
    systemd.tmpfiles.settings."10-dupearr" = {
      ${cfg.dataDir} = {
        "d" = {
          inherit (cfg) user group;
          mode = "0777";
        };
      };
    };

    users = {
      users.dupearr = mkIf (cfg.user == "dupearr") {
        inherit (cfg) group;
        isSystemUser = true;
      };

      groups = mkIf (cfg.group == "dupearr") { dupearr = { }; };
    };

    systemd.services.dupearr = {
      enable = true;
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      environment = {
        DUPEARR__SERVER__BINDADDRESS = cfg.server.bindAddress;
        DUPEARR__SERVER__PORT = toString cfg.server.port;
        DUPEARR__SERVER__URLBASE = cfg.server.urlBase;
        DUPEARR__AUTH__METHOD = cfg.auth.method;
        DUPEARR__AUTH__REQUIRED = if cfg.auth.required then "Enabled" else "DisabledForLocalAddresses";
        DUPEARR__AUTH__TRUSTEDPROXIES = cfg.auth.trustedProxies;
        DUPEARR__AUTH__ALLOWEDHOSTS = cfg.auth.allowedHosts;
        DUPEARR__LOG__LEVEL = cfg.log.level;
        DUPEARR__LOG__SIZELIMIT = toString cfg.log.sizeLimit;
        DUPEARR__APP__INSTANCENAME = cfg.app.instanceName;
      };
      serviceConfig = {
        ExecStart = lib.getExe (
          pkgs.writeShellApplication {
            name = "dupearr-exec-start";
            text =
              let
                apiKey = lib.optionalString (cfg.auth.apiKeyFile != null) ''
                  export DUPEARR__AUTH__APIKEY

                  DUPEARR__AUTH__APIKEY=$(cat ${cfg.auth.apiKeyFile})
                '';
              in
              ''
                ${apiKey}

                ${lib.getExe cfg.package} --nobrowser --data=${cfg.dataDir}
              '';
          }
        );
        User = cfg.user;
        Group = cfg.group;
        Restart = "on-failure";
      };
    };

    networking.firewall.allowedTCPPorts = optional cfg.openFirewall cfg.server.port;
  };
}
