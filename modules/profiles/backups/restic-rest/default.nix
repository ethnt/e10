{ config, pkgs, ... }: {
  sops.secrets = {
    restic_rest_httpasswd_file = {
      sopsFile = ./secrets.yml;
      format = "yaml";
      owner = "restic";
    };

    restic_rest_prune_password = {
      sopsFile = ../restic/secrets.yml;
      format = "yaml";
      key = "restic_backup_password";
      owner = "restic";
    };
  };

  systemd.tmpfiles.settings."10-restic-rest" = {
    ${config.services.restic.server.dataDir} = {
      "d" = {
        user = "restic";
        group = "restic";
        mode = "0700";
      };
    };
  };

  services.restic.server = {
    enable = true;
    dataDir = "/data/files/services/restic";
    htpasswd-file = config.sops.secrets.restic_rest_httpasswd_file.path;
    appendOnly = true;
    prometheus = true;
  };

  # Clients can't delete from an append-only server, so old snapshots are pruned here instead
  systemd.services.restic-rest-prune = {
    description = "Prune Restic repositories on the REST server";
    startAt = "*-*-* 06:00:00";
    after = [ "restic-rest-server.service" ];
    path = [ pkgs.restic ];
    environment = {
      RESTIC_PASSWORD_FILE = config.sops.secrets.restic_rest_prune_password.path;
      RESTIC_CACHE_DIR = "/var/cache/restic-rest-prune";
    };
    unitConfig.OnFailure = "restic-notify-failure@%n.service";
    serviceConfig = {
      Type = "oneshot";
      User = "restic";
      Group = "restic";
      CacheDirectory = "restic-rest-prune";
    };
    script = ''
      status=0
      for repository in ${config.services.restic.server.dataDir}/*/system; do
        restic --repo "$repository" forget --prune \
          --keep-daily 3 \
          --keep-weekly 2 \
          --keep-monthly 2 \
          || status=1
      done
      exit $status
    '';
  };
}
