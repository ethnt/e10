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
        in
        {
          multiverse = inputs.nixpkgs-multiverse.lib.mkMultiverse {
            inherit system;
            config.allowUnfree = true;
          };

          inherit (nixpkgs-master)
            gatus
            handbrake
            immich
            karakeep
            netbox
            plex
            prowlarr
            radarr
            sonarr
            cleanuparr
            ;

          inherit (nixpkgs-stable) vector;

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
            prometheus-plex-exporter
            silo-server
            stable-ts-whisperless
            subgen
            tracearr
            tracearr-basemap
            tunarr
            unifi-os-server-image
            wizarr
            ;

          pythonPackagesExtensions = pkgs.pythonPackagesExtensions ++ [
            (_pyfinal: pyprev: {
              # https://github.com/NixOS/nixpkgs/issues/542586
              paho-mqtt = pyprev.paho-mqtt.overridePythonAttrs (_: {
                doCheck = false;
              });

              # GlitchTip 6.2.6 requires django-organizations ~= 2.7 for `aadd_user`
              django-organizations = pyprev.django-organizations.overridePythonAttrs (old: rec {
                version = "2.7.0";
                src = old.src.override {
                  tag = "v${version}";
                  hash = "sha256-q9E3Dc9Vg3OrQvzXvmz6L1SlY5Cm1wz4CkJAIR5/xA4=";
                };
              });

              # Requires django-async-backend 6.1.5, otherwise get an error like this:
              #   RuntimeError: An async connection can only be used by the task that created it
              django-async-backend = pyprev.django-async-backend.overridePythonAttrs (old: rec {
                version = "6.1.5";
                src = old.src.override {
                  tag = "v${version}";
                  hash = "sha256-kjR0IFQjjTS+2M+2SdzzyDLR/PQtWIU9eUYgLK9PIs8=";
                };
              });

              # Tapo cameras get stuck failing every query after a timeout in 0.11.0.1:
              #   https://github.com/home-assistant/core/issues/186172
              python-kasa = pyprev.python-kasa.overridePythonAttrs (old: rec {
                version = "0.12.0";
                src = old.src.override {
                  tag = version;
                  hash = "sha256-z984z3Rqh5wZ+Tbum+vOaJjXOL8ljX1g/HkhdlQi4rI=";
                };
              });
            })
          ];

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
