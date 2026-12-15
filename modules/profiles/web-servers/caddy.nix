{
  services.caddy = {
    enable = true;
    globalConfig = ''
      admin :2019 {
        origins 127.0.0.1 http://:2019 100.64.0.0/10
      }

      debug

      metrics {
        per_host
      }

      servers {
        trusted_proxies static private_ranges 100.64.0.0/10
      }
    '';
    email = "admin@e10.camp";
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
