{ self, withSystem, ... }:
let
  inherit (self) inputs secrets;
  inherit (inputs) haumea;
  inherit (self.lib.utils) flattenTree;
  l = inputs.nixpkgs.lib // builtins;

  profiles = haumea.lib.load {
    src = ../modules/profiles;
    loader = haumea.lib.loaders.path;
  };

  nixosModules = l.attrValues (
    flattenTree (
      haumea.lib.load {
        src = ../modules/nixos;
        loader = haumea.lib.loaders.path;
      }
    )
  );

  commonModules =
    with inputs;
    [
      plex-exporter.nixosModules.plex-exporter
      sops-nix.nixosModules.sops
      disko.nixosModules.disko
    ]
    ++ nixosModules;

  # https://github.com/zhaofengli/colmena/issues/60#issuecomment-1047199551
  extraModules = with inputs; [
    colmena.nixosModules.assertionModule
    colmena.nixosModules.keyChownModule
    colmena.nixosModules.deploymentOptions
  ];

  suites = import ../modules/suites.nix { inherit profiles; };

  mkHost =
    hostname:
    {
      system,
      configuration ? ./${hostname}/configuration.nix,
      ...
    }:
    withSystem system (
      _:
      let
        baseConfiguration = _: { networking.hostName = hostname; };
        modules = commonModules ++ [
          baseConfiguration
          configuration
        ];
        specialArgs = {
          inherit
            inputs
            profiles
            suites
            secrets
            ;
          inherit (inputs) nixos-raspberrypi;
          flake = self;
          multiverse = inputs.nixpkgs-multiverse.multiverse.${system};
          hosts = self.nixosConfigurations;
        };
      in
      l.nixosSystem {
        inherit
          specialArgs
          modules
          system
          extraModules
          ;
      }
    );

  mkRaspberryPiHost =
    hostname:
    {
      configuration ? ./${hostname}/configuration.nix,
      ...
    }:
    let
      baseConfiguration = _: { networking.hostName = hostname; };
      raspberryPiOverrides =
        { lib, ... }:
        {
          boot.supportedFilesystems.zfs = lib.mkForce false;
        };
      modules = commonModules ++ [
        baseConfiguration
        raspberryPiOverrides
        configuration
      ];
      specialArgs = {
        inherit
          inputs
          profiles
          suites
          secrets
          ;
        flake = self;
        hosts = self.nixosConfigurations;
      };
    in
    inputs.nixos-raspberrypi.lib.nixosSystem {
      inherit
        specialArgs
        modules
        extraModules
        ;
    };

in
{
  flake.nixosConfigurations = {
    builder = mkHost "builder" { system = "x86_64-linux"; };
    controller = mkHost "controller" { system = "x86_64-linux"; };
    dill = mkHost "dill" { system = "x86_64-linux"; };
    fabricator = mkHost "fabricator" { system = "x86_64-linux"; };
    gateway = mkHost "gateway" { system = "x86_64-linux"; };
    htpc = mkHost "htpc" { system = "x86_64-linux"; };
    matrix = mkHost "matrix" { system = "x86_64-linux"; };
    monitor = mkHost "monitor" { system = "x86_64-linux"; };
    nut-homelab = mkRaspberryPiHost "nut-homelab" { };
    nut-network = mkRaspberryPiHost "nut-network" { };
    omnibus = mkHost "omnibus" { system = "x86_64-linux"; };
    whirlwind = mkHost "whirlwind" { system = "x86_64-linux"; };
  };
}
