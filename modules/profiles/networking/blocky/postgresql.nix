{
  config,
  pkgs,
  profiles,
  ...
}:
{
  imports = [ profiles.databases.postgresql ];

  sops.secrets.blocky_postgres_grafana_password = {
    sopsFile = ./secrets.yml;
    format = "yaml";
    owner = "postgres";
  };

  services.postgresql = {
    # Grafana on monitor reads the query log over the tailnet
    authentication = ''
      host blocky grafana 100.64.0.0/10 scram-sha-256
    '';
    extensions =
      ps: with ps; [
        timescaledb
        timescaledb_toolkit
      ];
    settings = {
      shared_preload_libraries = [ "timescaledb" ];
      max_locks_per_transaction = 256;
    };
    initialScriptText = ''
      CREATE ROLE blocky WITH LOGIN PASSWORD 'blocky' CREATEDB;
      CREATE DATABASE blocky;
      GRANT ALL PRIVILEGES ON DATABASE blocky TO blocky
      GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO blocky;
      GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO blocky;
      \c blocky postgres
      GRANT ALL ON SCHEMA public TO blocky;

      CREATE ROLE grafana WITH LOGIN PASSWORD 'grafana' CREATEDB;
      GRANT SELECT ON DATABASE blocky TO grafana;
      GRANT USAGE ON SCHEMA public TO grafana;
      GRANT SELECT ON ALL TABLES IN SCHEMA public TO grafana;
      GRANT SELECT, USAGE ON ALL SEQUENCES IN SCHEMA public TO grafana;
    '';
  };

  services.blocky.settings.queryLog = {
    type = "timescale";
    target = "postgres://blocky:blocky@localhost:5432/blocky";
    logRetentionDays = 180;
    flushInterval = "5s";
  };

  systemd.services.blocky = {
    after = [ "postgresql.service" ];
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "1";
    };
  };

  systemd.services."blocky-grafana-db-grants" = {
    wantedBy = [ "multi-user.target" ];
    after = [ "postgresql.target" ];
    requires = [ "postgresql.target" ];
    environment.PGPORT = toString config.services.postgresql.settings.port;
    path = [ config.services.postgresql.package ];
    serviceConfig = {
      Type = "oneshot";
      User = "postgres";
    };
    script = ''
      psql -v ON_ERROR_STOP=1 blocky <<'EOF'
        \set password `cat ${config.sops.secrets.blocky_postgres_grafana_password.path}`
        DO $$ BEGIN
          IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'grafana') THEN
            CREATE ROLE grafana WITH LOGIN;
          END IF;
        END $$;
        ALTER ROLE grafana WITH PASSWORD :'password';
        GRANT CONNECT ON DATABASE blocky TO grafana;
        GRANT USAGE ON SCHEMA public TO grafana;
        GRANT SELECT ON ALL TABLES IN SCHEMA public TO grafana;
        GRANT SELECT, USAGE ON ALL SEQUENCES IN SCHEMA public TO grafana;
        ALTER DEFAULT PRIVILEGES FOR ROLE blocky IN SCHEMA public GRANT SELECT ON TABLES TO grafana;
        ALTER DEFAULT PRIVILEGES FOR ROLE blocky IN SCHEMA public GRANT SELECT, USAGE ON SEQUENCES TO grafana;
      EOF
    '';
  };

  services.postgresqlBackup.databases = [ "blocky" ];

  systemd.services."migrate-tracearr-db-timescale-extension" = {
    requiredBy = [ "tracearr.service" ];
    before = [ "tracearr.service" ];
    after = [ "postgresql.target" ];
    environment.PGPORT = toString config.services.postgresql.settings.port;
    path = [ pkgs.postgresql ];
    serviceConfig = {
      Type = "oneshot";
      User = "postgres";
    };
    script = ''
      psql tracearr -c 'ALTER EXTENSION timescaledb UPDATE;'
    '';
  };
}
