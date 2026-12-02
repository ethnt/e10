{ config, ... }: {
  sops.secrets = {
    meilisearch_master_key = {
      sopsFile = ./secrets.json;
      mode = "0750";
    };
  };

  services.meilisearch = {
    enable = true;
    listenAddress = "0.0.0.0";
    masterKeyFile = config.sops.secrets.meilisearch_master_key.path;
  };

  networking.firewall.allowedTCPPorts = [ config.services.meilisearch.listenPort ];
}
