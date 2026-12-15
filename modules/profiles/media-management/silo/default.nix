{ config, ... }: {
  sops.secrets = {
    silo_secret_key = {
      sopsFile = ./secrets.json;
      owner = config.services.silo.user;
    };

    silo_tmdb_api_key = {
      sopsFile = ./secrets.json;
      owner = config.services.silo.user;
    };

    silo_smtp_password = {
      sopsFile = ./secrets.json;
      owner = config.services.silo.user;
    };

    silo_meilisearch_api_key = {
      sopsFile = ./secrets.json;
      owner = config.services.silo.user;
    };
  };

  services.silo = {
    enable = true;
    openFirewall = true;

    secretKeyFile = config.sops.secrets.silo_secret_key.path;
    tmdbApiKeyFile = config.sops.secrets.silo_tmdb_api_key.path;

    port = 8520;

    redis = {
      enable = true;
      port = 6099;
    };

    jellyfin = {
      enable = true;
      publicUrl = "https://jellyfin.silo.e10.video";
      serverName = "E10";
      web.enable = true;
    };

    meilisearch = {
      enable = true;
      url = "http://localhost:7700";
      apiKeyFile = config.sops.secrets.silo_meilisearch_api_key.path;
    };

    transcoding = {
      enable = true;
      hardwareAcceleration = "nvenc";
    };

    smtp = {
      enable = true;
      host = "mail.smtp2go.com";
      port = 2525;
      security = "starttls";
      user = "e10_smtp";
      passwordFile = config.sops.secrets.silo_smtp_password.path;
      fromAddress = "admin@e10.video";
      fromName = "E10";
    };

    plugins.config = {
      apiVersion = 1;
      ai_providers = {
        ollama = {
          type = "ollama";
          name = "Ollama";
          base_url = "http://whirlwind:11434";
        };
      };
      plugins = { };
    };

    metrics = {
      enable = true;
      listenAddress = "0.0.0.0";
      port = 9091;
    };

    settings = {
      serverName = "E10";
      publicUrl = "https://silo.e10.video";
      signupEnabled = false;
      trustedProxies = [
        "10.0.0.0/8"
        "172.16.0.0/12"
        "192.168.0.0/16"
        "127.0.0.0/8"
        "::1/128"
        "10.10.0.0/24"
        "100.64.0.0/10"
      ];

      recommendations = {
        enable = true;
        provider = "ollama";
        model = "nomic-embed-text";
      };
    };
  };
}
