{ config, pkgs, ... }: {
  sops = {
    secrets = {
      glitchtip_secret_key = {
        sopsFile = ./secrets.json;
      };

      glitchtip_smtp_address = {
        sopsFile = ./secrets.json;
      };
    };

    templates = {
      "glitchtip/environment_file" = {
        content = ''
          SECRET_KEY=${config.sops.placeholder.glitchtip_secret_key}
          EMAIL_URL=${config.sops.placeholder.glitchtip_smtp_address}
          DEFAULT_FROM_EMAIL="errors@e10.camp"
        '';
        owner = config.services.glitchtip.user;
      };
    };
  };

  environment.systemPackages = [ pkgs.glitchtip-cli ];

  services.glitchtip = {
    enable = true;
    settings = {
      GLITCHTIP_DOMAIN = "https://errors.e10.camp";
      CSRF_TRUSTED_ORIGINS = "https://errors.e10.camp";
    };
    environmentFiles = [ config.sops.templates."glitchtip/environment_file".path ];
  };
}
