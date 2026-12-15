{ config, lib, ... }: {
  services.redis.servers = lib.mapAttrs' (
    name: _: lib.nameValuePair "authelia-${name}" { enable = true; }
  ) config.services.authelia.instances;
}
