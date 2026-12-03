{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.silo;

  optStr = mapNullable toString;
  optBool = mapNullable boolToString;
  optList = list: if list == null || list == [ ] then null else concatStringsSep "," list;

  jellyfinWebRoot = "/var/lib/silo/compat/jellyfin-web";

  credentials = filterAttrs (_: c: c.file != null) {
    secret-key = {
      var = "SECRET_KEY";
      file = cfg.secretKeyFile;
    };
    tmdb-api-key = {
      var = "SILO_TMDB_API_KEY";
      file = cfg.tmdbApiKeyFile;
    };
    mdblist-api-key = {
      var = "SILO_MDBLIST_API_KEY";
      file = cfg.mdblistApiKeyFile;
    };
    meilisearch-api-key = {
      var = "SILO_MEILISEARCH_API_KEY";
      file = if cfg.meilisearch.enable then cfg.meilisearch.apiKeyFile else null;
    };
    smtp-password = {
      var = "SILO_SMTP_PASSWORD";
      file = cfg.smtp.passwordFile;
    };
  };

  pluginConfigFile = pkgs.writeText "silo-deployment.json" (builtins.toJSON cfg.plugins.config);
in
{
  options.services.silo = {
    enable = mkEnableOption "Silo media server";

    package = mkPackageOption pkgs "silo-server" { };

    user = mkOption {
      type = types.str;
      default = "silo";
    };

    group = mkOption {
      type = types.str;
      default = "silo";
    };

    dataDir = mkOption {
      type = types.path;
      default = "/var/lib/silo";
    };

    port = mkOption {
      type = types.port;
      default = 8080;
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
    };

    mode = mkOption {
      type = types.enum [
        "integrated"
        "api"
        "proxy"
        "transcode"
      ];
      default = "integrated";
    };

    secretKeyFile = mkOption {
      type = types.path;
    };

    tmdbApiKeyFile = mkOption {
      type = types.nullOr types.path;
      default = null;
    };

    mdblistApiKeyFile = mkOption {
      type = types.nullOr types.path;
      default = null;
    };

    database = {
      createLocally = mkOption {
        type = types.bool;
        default = true;
      };

      name = mkOption {
        type = types.str;
        default = "silo";
      };

      user = mkOption {
        type = types.str;
        default = cfg.user;
      };

      # TODO: Support `urlFile`
      url = mkOption {
        type = types.str;
        default = "postgres://${cfg.database.user}@/${cfg.database.name}?host=/run/postgresql&sslmode=disable";
      };

      maxConnections = mkOption {
        type = types.nullOr (types.ints.between 1 10000);
        default = null;
      };
    };

    redis = {
      enable = mkOption {
        type = types.bool;
        default = false;
      };

      createLocally = mkOption {
        type = types.bool;
        default = true;
      };

      host = mkOption {
        type = types.str;
        default = "localhost";
      };

      port = mkOption {
        type = types.port;
        default = 6379;
      };

      url = mkOption {
        type = types.str;
        default = "redis://${cfg.redis.host}:${toString cfg.redis.port}";
      };
    };

    meilisearch = {
      enable = mkOption {
        type = types.bool;
        default = false;
      };

      url = mkOption {
        type = types.str;
      };

      index = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      apiKeyFile = mkOption {
        type = types.nullOr types.path;
        default = null;
      };
    };

    transcoding = {
      enable = mkOption {
        type = types.nullOr types.bool;
        default = null;
      };

      hardwareAcceleration = mkOption {
        type = types.nullOr (
          types.enum [
            "auto"
            "qsv"
            "vaapi"
            "nvenc"
            "videotoolbox"
            "none"
          ]
        );
        default = null;
      };

      hardwareDevices = mkOption {
        type = types.listOf types.str;
        default = [ ];
      };

      dir = mkOption {
        type = types.path;
        default = "${cfg.dataDir}/transcodes";
      };

      ffmpegPackage = mkPackageOption pkgs "jellyfin-ffmpeg" { };
    };

    metrics = {
      enable = mkOption {
        type = types.bool;
        default = false;
      };

      listenAddress = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      port = mkOption {
        type = types.nullOr types.port;
        default = 9091;
      };
    };

    jellyfin = {
      enable = mkOption {
        type = types.nullOr types.bool;
      };

      port = mkOption {
        type = types.port;
        default = 8096;
      };

      publicUrl = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      serverName = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      web = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Whether to provide the Jellyfin Web UI from the Nix store instead of building it at runtime";
        };

        package = mkOption {
          type = types.package;
          default = cfg.package.jellyfin-web;
        };
      };
    };

    audiobookshelf = {
      enable = mkOption {
        type = types.nullOr types.bool;
      };

      port = mkOption {
        type = types.port;
        default = 13378;
      };
    };

    smtp = {
      enable = mkOption {
        type = types.nullOr types.bool;
      };

      host = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      port = mkOption {
        type = types.nullOr types.port;
        default = null;
      };

      security = mkOption {
        type = types.nullOr (
          types.enum [
            "starttls"
            "tls"
            "none"
          ]
        );
        default = null;
      };

      user = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      passwordFile = mkOption {
        type = types.nullOr types.path;
        default = null;
      };

      fromAddress = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      fromName = mkOption {
        type = types.nullOr types.str;
        default = null;
      };
    };

    downloads = {
      dir = mkOption {
        type = types.path;
        default = "${cfg.dataDir}/downloads";
      };

      maxBytes = mkOption {
        type = types.nullOr types.ints.unsigned;
        default = null;
      };
    };

    plugins = {
      config = mkOption {
        type = types.attrs;
        default = { };
        description = "The contents of the Silo deployment document for AI providers and plugins (https://siloserver.org/docs/provision-plugins)";
      };
    };

    settings = {
      serverName = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      publicUrl = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      localUrl = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      webMediaUrl = mkOption {
        type = types.nullOr types.str;
        default = null;
      };

      lanDiscovery = mkOption {
        type = types.nullOr types.bool;
        default = null;
      };

      trustedProxies = mkOption {
        type = types.nullOr (types.listOf types.str);
        default = null;
      };

      signupEnabled = mkOption {
        type = types.nullOr types.bool;
        default = null;
      };

      log = {
        level = mkOption {
          type = types.nullOr (
            types.enum [
              "debug"
              "info"
              "warn"
              "error"
            ]
          );
          default = null;
        };

        format = mkOption {
          type = types.nullOr (
            types.enum [
              "text"
              "json"
            ]
          );
          default = null;
        };
      };

      scanner = {
        workers = mkOption {
          type = types.ints.positive;
          default = 8;
        };

        realtimeMonitoring = mkOption {
          type = types.nullOr types.bool;
          default = null;
        };
      };

      matcher = {
        workers = mkOption {
          type = types.ints.positive;
          default = 8;
        };
      };

      recommendations = {
        enable = mkOption {
          type = types.nullOr types.bool;
          default = null;
        };

        provider = mkOption {
          type = types.nullOr types.str;
          default = null;
        };

        model = mkOption {
          type = types.nullOr types.str;
          default = null;
        };
      };

      backup = {
        enable = mkOption {
          type = types.nullOr types.bool;
          default = null;
        };

        time = mkOption {
          type = types.nullOr (types.strMatching "([01][0-9]|2[0-3]):[0-5][0-9]");
          default = null;
          example = "04:00";
        };

        keep = mkOption {
          type = types.nullOr types.ints.positive;
          default = null;
          example = 7;
        };

        includeSubtitles = mkOption {
          type = types.nullOr types.bool;
          default = null;
        };

        includeIntroFingerprints = mkOption {
          type = types.nullOr types.bool;
          default = null;
        };
      };
    };
  };

  config = mkIf cfg.enable {
    users = {
      users.silo = mkIf (cfg.user == "silo") {
        inherit (cfg) group;
        isSystemUser = true;
      };

      groups = mkIf (cfg.group == "silo") { silo = { }; };
    };

    systemd.tmpfiles.settings."10-silo" = {
      ${cfg.dataDir} = {
        "d" = {
          inherit (cfg) user group;
          mode = "0750";
        };
      };

      ${cfg.transcoding.dir} = {
        "d" = {
          inherit (cfg) user group;
          mode = "0750";
        };
      };

      ${cfg.downloads.dir} = {
        "d" = {
          inherit (cfg) user group;
          mode = "0750";
        };
      };
    }
    // optionalAttrs cfg.jellyfin.web.enable {
      ${jellyfinWebRoot} = {
        "d" = {
          inherit (cfg) user group;
          mode = "0750";
        };
      };

      "${jellyfinWebRoot}/${cfg.jellyfin.web.package.version}" = {
        "L+" = {
          argument = "${cfg.jellyfin.web.package}/share/jellyfin-web";
        };
      };

      "${jellyfinWebRoot}/current" = {
        "L+" = {
          argument = cfg.jellyfin.web.package.version;
        };
      };
    };

    services.postgresql = mkIf cfg.database.createLocally {
      enable = true;
      extensions = ps: with ps; [ pgvector ];
      ensureDatabases = [ cfg.database.name ];
      ensureUsers = [
        {
          name = cfg.database.user;
          ensureDBOwnership = true;
        }
      ];
    };

    services.redis = mkIf (cfg.redis.enable && cfg.redis.createLocally) {
      servers.silo = {
        enable = true;
        bind = "localhost";
        inherit (cfg.redis) port;
      };
    };

    systemd.services.postgresql-setup.postStart = mkIf cfg.database.createLocally (mkAfter ''
      psql -d ${cfg.database.name} -tAc 'CREATE EXTENSION IF NOT EXISTS vector;'
    '');

    systemd.services.silo =
      let
        requiredServices =
          lib.optionals cfg.database.createLocally [
            "postgresql.service"
            "postgresql-setup.service"
          ]
          ++ optional (cfg.redis.enable && cfg.redis.createLocally) "redis-silo.service";
      in
      {
        enable = true;
        description = "Silo media server";
        after = [ "network-online.target" ] ++ requiredServices;
        requires = requiredServices;
        wants = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];
        path =
          (optional (
            cfg.transcoding.enable == true
            && (
              cfg.transcoding.hardwareAcceleration == "nvenc"
              || (cfg.transcoding.hardwareAcceleration == "auto" && config.hardware.nvidia.enabled == true)
            )
          ) config.hardware.nvidia.package.bin)
          ++ [ config.services.postgresql.package ];
        environment = {
          # Required settings
          MODE = cfg.mode;
          HOME = cfg.dataDir;
          PORT = toString cfg.port;
          SECRET_KEY_FILE = "%d/secret-key-file";

          # Server
          SILO_SERVER_NAME = cfg.settings.serverName;
          SILO_PUBLIC_URL = cfg.settings.publicUrl;
          SILO_LOCAL_URL = cfg.settings.localUrl;
          SILO_WEB_MEDIA_URL = cfg.settings.webMediaUrl;
          SILO_LAN_DISCOVERY = optBool cfg.settings.lanDiscovery;
          SILO_TRUSTED_PROXIES = optList cfg.settings.trustedProxies;
          SILO_SIGNUP_ENABLED = optBool cfg.settings.signupEnabled;

          # Plugins configuration
          SILO_CONFIG_FILE = pluginConfigFile;

          # Logging
          SILO_LOG_LEVEL = cfg.settings.log.level;
          SILO_LOG_FORMAT = cfg.settings.log.format;

          # Metrics
          SILO_METRICS_LISTEN =
            if cfg.metrics.enable then "${cfg.metrics.listenAddress}:${toString cfg.metrics.port}" else null;

          # PostgreSQL
          DATABASE_URL = cfg.database.url;
          SILO_DB_MAX_CONNECTIONS = optStr cfg.database.maxConnections;

          # Redis
          REDIS_URL = if cfg.redis.enable then cfg.redis.url else null;

          # Search
          SILO_SEARCH_PROVIDER = if cfg.meilisearch.enable then "meilisearch" else null;

          # Meilisearch
          SILO_MEILISEARCH_URL = if cfg.meilisearch.enable then cfg.meilisearch.url else null;
          SILO_MEILISEARCH_INDEX = if cfg.meilisearch.enable then cfg.meilisearch.index else null;

          # Jellyfin
          SILO_JELLYFIN_ENABLED = optBool cfg.jellyfin.enable;
          JF_PORT = toString cfg.jellyfin.port;
          SILO_JELLYFIN_PUBLIC_URL = cfg.jellyfin.publicUrl;
          SILO_JELLYFIN_SERVER_NAME = cfg.jellyfin.serverName;

          # Audiobookshelf
          SILO_AUDIOBOOKSHELF_ENABLED = optBool cfg.audiobookshelf.enable;
          ABS_PORT = toString cfg.audiobookshelf.port;

          # SMTP
          SILO_SMTP_ENABLED = optBool cfg.smtp.enable;
          SILO_SMTP_HOST = cfg.smtp.host;
          SILO_SMTP_PORT = optStr cfg.smtp.port;
          SILO_SMTP_SECURITY = cfg.smtp.security;
          SILO_SMTP_USER = cfg.smtp.user;
          SILO_SMTP_FROM_ADDRESS = cfg.smtp.fromAddress;
          SILO_SMTP_FROM_NAME = cfg.smtp.fromName;

          # Transcoding
          SILO_TRANSCODE_ENABLED = optBool cfg.transcoding.enable;
          SILO_HW_ACCEL = cfg.transcoding.hardwareAcceleration;
          SILO_HW_DEVICE = optList cfg.transcoding.hardwareDevices;
          SILO_TRANSCODE_DIR = cfg.transcoding.dir;
          SILO_FFMPEG_PATH = getExe' cfg.transcoding.ffmpegPackage "ffmpeg";

          # Downloads
          SILO_DOWNLOAD_ARTIFACT_DIR = cfg.downloads.dir;
          SILO_DOWNLOAD_ARTIFACT_MAX_BYTES = optStr cfg.downloads.maxBytes;

          # Libraries
          SILO_SCANNER_WORKERS = toString cfg.settings.scanner.workers;
          SILO_SCANNER_REALTIME_MONITORING = optBool cfg.settings.scanner.realtimeMonitoring;
          SILO_MATCHER_WORKERS = toString cfg.settings.matcher.workers;

          # Recommendations
          SILO_RECOMMENDATIONS_ENABLED = optBool cfg.settings.recommendations.enable;
          SILO_RECOMMENDATIONS_PROVIDER = cfg.settings.recommendations.provider;
          SILO_RECOMMENDATIONS_MODEL = cfg.settings.recommendations.model;

          # Backups
          SILO_BACKUP_ENABLED = optBool cfg.settings.backup.enable;
          SILO_BACKUP_TIME = cfg.settings.backup.time;
          SILO_BACKUP_KEEP = optStr cfg.settings.backup.keep;
          SILO_BACKUP_INCLUDE_SUBTITLES = optBool cfg.settings.backup.includeSubtitles;
          SILO_BACKUP_INCLUDE_INTRO_FINGERPRINTS = optBool cfg.settings.backup.includeIntroFingerprints;
        }
        // mapAttrs' (name: c: nameValuePair "${c.var}_FILE" "%d/${name}") credentials;
        serviceConfig = {
          Type = "simple";
          ExecStart = getExe' cfg.package "silo";
          User = cfg.user;
          Group = cfg.group;
          Restart = "on-failure";
          RestartSec = 5;
          TimeoutStopSec = 120;
          WorkingDirectory = cfg.dataDir;
          LoadCredential = mapAttrsToList (name: c: "${name}:${c.file}") credentials;
        };
      };

    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall (
      [ cfg.port ]
      ++ optional (cfg.metrics.enable == true) cfg.metrics.port
      ++ optional (cfg.jellyfin.enable != false) cfg.jellyfin.port
      ++ optional (cfg.audiobookshelf.enable != false) cfg.audiobookshelf.port
    );
  };
}
