{ config, lib, ... }: {
  imports = [
    ./postgresql.nix
    ./redis.nix
  ];

  sops.secrets =
    let
      secretConfig = {
        sopsFile = ./secrets.json;
        owner = config.services.authelia.instances.${config.networking.hostName}.user;
      };
    in
    {
      authelia_smtp2go_username = secretConfig;
      authelia_smtp2go_password = secretConfig;
    };

  environment.systemPackages = [
    config.services.authelia.instances.${config.networking.hostName}.package
  ];

  services.authelia.instances.${config.networking.hostName} = {
    enable = true;
    settings = {
      log.level = lib.mkDefault "info";

      server = {
        address = "tcp://127.0.0.1:9091";
        endpoints.authz.forward-auth = {
          implementation = "ForwardAuth";
          authn_strategies = [
            {
              name = "HeaderAuthorization";
              schemes = [
                "Basic"
                "Bearer"
              ];
            }
            { name = "CookieSession"; }
          ];
        };
      };

      default_2fa_method = "webauthn";

      webauthn = {
        disable = false;
        display_name = "Two-Factor Authentication (2FA)";
        attestation_conveyance_preference = "indirect";
        timeout = "30s";
        selection_criteria.user_verification = "preferred";
      };

      access_control = {
        default_policy = "deny";

        networks = [
          {
            name = "internal";
            networks = [
              "10.0.0.0/8"
              "172.16.0.0/12"
              "192.168.0.0/18"
              "100.64.0.0/10"
            ];
          }
        ];
      };

      storage.postgres = {
        address = "unix:///run/postgresql";
        database = "authelia-${config.networking.hostName}";
        username = "authelia-${config.networking.hostName}";
        # Doesn't actually use this
        password = "authelia-${config.networking.hostName}";
      };

      session = {
        inactivity = "1h";
        expiration = "1d";
        remember_me = "2M";
        redis.host = config.services.redis.servers."authelia-${config.networking.hostName}".unixSocket;
      };

      notifier.smtp = {
        address = "smtp://mail.smtp2go.com:2525";
        username = "e10_smtp";
        sender = "auth@e10.camp";
        startup_check_address = "ethan@turkeltaub.me";
      };

      telemetry = {
        metrics = {
          enabled = true;
          address = "tcp://0.0.0.0:9959";
        };
      };
    };

    environmentVariables = {
      AUTHELIA_NOTIFIER_SMTP_PASSWORD_FILE = config.sops.secrets.authelia_smtp2go_password.path;
    };
  };

  systemd.services."authelia-${config.networking.hostName}" =
    let
      deps = [
        "postgresql.service"
        "redis-authelia-${config.networking.hostName}.service"
      ];
    in
    {
      requires = deps;
      after = deps;
      serviceConfig.SupplementaryGroups = [
        config.services.redis.servers."authelia-${config.networking.hostName}".group
      ];
    };
}
