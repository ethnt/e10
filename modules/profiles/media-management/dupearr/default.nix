{ config, ... }: {
  sops.secrets = {
    dupearr_api_key = {
      sopsFile = ./secrets.json;
      owner = config.services.dupearr.user;
    };
  };

  services.dupearr = {
    enable = true;
    openFirewall = true;
    server.bindAddress = "0.0.0.0";
    auth.apiKeyFile = config.sops.secrets.dupearr_api_key.path;
  };
}
