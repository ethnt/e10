{
  perSystem = { pkgs, ... }: {
    packages = {
      decluttarr = pkgs.callPackage ./decluttarr { };
      dupearr = pkgs.callPackage ./dupearr { };
      faster-whisper-medium = pkgs.callPackage ./faster-whisper-medium { };
      fileflows = pkgs.callPackage ./fileflows { };
      glitchtip-cli = pkgs.callPackage ./glitchtip-cli { };
      grafana-postgresql-plugin = pkgs.callPackage ./grafana-postgresql-plugin { };
      incus-apply = pkgs.callPackage ./incus-apply { };
      mazanoke = pkgs.callPackage ./mazanoke { };
      profilarr = pkgs.callPackage ./profilarr { };
      profilarr-parser = pkgs.callPackage ./profilarr-parser { };
      subgen = pkgs.callPackage ./subgen { };
      silo-server = pkgs.callPackage ./silo-server { };
      tracearr = pkgs.callPackage ./tracearr { };
      tracearr-basemap = pkgs.callPackage ./tracearr-basemap { };
      tunarr = pkgs.callPackage ./tunarr { };
      unifi-os-server-image = pkgs.callPackage ./unifi-os-server-image { };
      wizarr = pkgs.callPackage ./wizarr { };
    };
  };
}
