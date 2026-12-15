{ config, lib, ... }:

with lib;

let
  cfg = config.services.caddy;
in
{
  options.services.caddy = {
    proxies = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            host = mkOption { type = types.attrs; };
            port = mkOption {
              type = types.oneOf [
                types.port
                types.str
              ];
            };
            extraReverseProxyConfig = mkOption {
              type = types.lines;
              default = "";
            };
            extraConfig = mkOption {
              type = types.lines;
              default = "";
            };
            protected = mkOption {
              type = types.bool;
              default = false;
            };
            skipTLSVerify = mkOption {
              type = types.bool;
              default = false;
            };
            crowdsec = mkOption {
              type = types.bool;
              default = true;
            };
            appsec = mkOption {
              type = types.bool;
              default = true;
            };
            acme = mkOption {
              type = types.submodule {
                options = {
                  generate = mkOption {
                    type = types.bool;
                    default = false;
                  };
                  provider = mkOption {
                    type = types.str;
                    default = null;
                  };
                  environmentFile = mkOption {
                    type = types.path;
                    default = null;
                  };
                };
              };
              default = { };
            };
          };
        }
      );
      default = { };
    };

    metricsPort = mkOption {
      type = types.nullOr types.port;
      default = null;
      description = "Port to serve Prometheus metrics on, separate from the admin API";
    };
  };

  config = mkIf cfg.enable {
    services.caddy.virtualHosts =
      mapAttrs (
        name: value:
        let
          resolvedHost =
            if config.networking.hostName == value.host.config.networking.hostName then
              "localhost"
            else
              value.host.config.networking.hostName;
          autheliaForwardAuth = ''
            @authRequired not path /manifest.json /manifest.webmanifest /browserconfig.xml /sw.js /service-worker.js
            forward_auth @authRequired localhost:9091 {
              uri /api/authz/forward-auth
              copy_headers Remote-User Remote-Groups Remote-Email Remote-Name
            }
          '';
        in
        {
          logFormat = ''
            output file ${config.services.caddy.logDir}/access-${name}.log {
              roll_size 1GiB
              roll_keep 0
              mode 777
            }
          '';
          extraConfig = ''
            ${optionalString value.crowdsec "crowdsec"}
            ${optionalString (value.crowdsec && value.appsec) "appsec"}

            ${optionalString value.protected autheliaForwardAuth}

            reverse_proxy ${resolvedHost}:${toString value.port} {
              ${value.extraReverseProxyConfig}
              ${optionalString value.skipTLSVerify ''
                transport http {
                  tls_insecure_skip_verify
                }
              ''}
            }

            ${value.extraConfig}
          '';
        }
        // lib.optionalAttrs value.acme.generate { useACMEHost = name; }
      ) cfg.proxies
      // optionalAttrs (cfg.metricsPort != null) {
        "http://:${toString cfg.metricsPort}" = {
          logFormat = "output discard";
          extraConfig = ''
            handle /metrics {
              metrics
            }

            handle {
              respond 404
            }
          '';
        };
      };

    security.acme.certs = mapAttrs (name: value: {
      domain = name;
      extraDomainNames = [ "*.${name}" ];
      dnsProvider = value.acme.provider;
      inherit (value.acme) environmentFile;
      group = "caddy";
    }) (filterAttrs (_name: value: value.acme.generate) cfg.proxies);
  };
}
