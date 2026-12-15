{
  services.caddy = {
    enable = true;
    globalConfig = ''
      admin localhost:2019

      debug

      metrics {
        per_host
      }

      servers {
        trusted_proxies static private_ranges 100.64.0.0/10
      }
    '';
    email = "admin@e10.camp";
    metricsPort = 2021;
  };

  networking.firewall = {
    allowedTCPPorts = [
      80
      443
    ];
    allowedUDPPorts = [
      80
      443
    ];
  };
}
