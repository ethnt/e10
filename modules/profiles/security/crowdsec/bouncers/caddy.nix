{ pkgs, ... }: {
  imports = [ ../integrations/appsec.nix ];

  services.caddy = {
    package =
      (pkgs.caddy.withPlugins {
        plugins = [
          "github.com/hslatman/caddy-crowdsec-bouncer/http@v0.14.1"
          "github.com/hslatman/caddy-crowdsec-bouncer/appsec@v0.14.1"
        ];
        hash = "sha256-xjfdrWCpuQ3OlFoaJcF1HaAHAOjT9hxTb//N3e104x4=";
      }).overrideAttrs
        {
          doInstallCheck = false;
        };

    # environmentFile = config.sops.templates.crowdsec_caddy_bouncer_environment_file.path;

    globalConfig = ''
      crowdsec {
        api_url http://monitor:8010
        api_key {env.CROWDSEC_API_KEY}
        appsec_url http://127.0.0.1:7422
        appsec_max_body_bytes 1048576
        appsec_fail_open
        ticker_interval 15s
      }

      order crowdsec first
      order appsec after crowdsec
    '';
  };
}
