{ inputs, ... }: {
  imports = [ inputs.flake-parts.flakeModules.easyOverlay ];

  perSystem =
    {
      system,
      self',
      pkgs,
      ...
    }:
    {
      overlayAttrs =
        let
          nixpkgs-master = import inputs.nixpkgs-master {
            inherit system;

            config = {
              allowUnfree = true;
              permittedInsecurePackages = [
                "dotnet-sdk-6.0.428"
                "aspnetcore-runtime-6.0.36"
                "pnpm-9.15.9"
              ];
            };
          };

          nixpkgs-stable = import inputs.nixpkgs-stable {
            inherit system;

            config = {
              allowUnfree = true;
            };
          };

          pythonExtension = pyfinal: pyprev: {
            py-nationalgrid = pyfinal.callPackage ../packages/py-nationalgrid { };

            # https://github.com/NixOS/nixpkgs/issues/542586
            paho-mqtt = pyprev.paho-mqtt.overridePythonAttrs (_: {
              doCheck = false;
            });
          };
        in
        {
          multiverse = inputs.nixpkgs-multiverse.lib.mkMultiverse {
            inherit system;
            config.allowUnfree = true;
          };

          # Not inherited, since `nixpkgs-master` doesn't see `pythonPackagesExtensions`
          home-assistant = nixpkgs-master.home-assistant.override {
            packageOverrides = pythonExtension;
          };

          inherit (nixpkgs-master)
            gatus
            immich
            karakeep
            netbox
            plex
            prowlarr
            radarr
            sonarr
            ;

          inherit (nixpkgs-stable) vector;

          # https://github.com/NixOS/nixpkgs/pull/567739
          dcgm = pkgs.dcgm.overrideAttrs { doCheck = false; };

          inherit (self'.packages)
            decluttarr
            dupearr
            faster-whisper-medium
            fileflows
            glitchtip-cli
            grafana-postgresql-plugin
            incus-apply
            mazanoke
            profilarr
            profilarr-parser
            silo-server
            subgen
            tracearr
            tracearr-basemap
            tunarr
            unifi-os-server-image
            wizarr
            ;

          home-assistant-custom-components = pkgs.home-assistant-custom-components // {
            inherit (self'.packages) ha_nationalgrid;
          };

          pythonPackagesExtensions = pkgs.pythonPackagesExtensions ++ [ pythonExtension ];

          # https://github.com/yt-dlp/yt-dlp/pull/16682
          yt-dlp = pkgs.yt-dlp.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [
              (pkgs.fetchpatch {
                url = "https://github.com/yt-dlp/yt-dlp/compare/c8695f52a91f0d2aabbba7b7200c1099bfa9a3e5...0eb35b37b52103539c52cf3ba38cdb6d6d7cdbd8.patch";
                hash = "sha256-iB4C8aE1qgpopAbtUeakR1RBVTRrrQhQekWOoJOc5x0=";
              })
            ];
          });
        };
    };
}
