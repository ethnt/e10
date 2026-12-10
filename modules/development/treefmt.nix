{ inputs, ... }: {
  imports = [ inputs.treefmt.flakeModule ];

  perSystem =
    {
      config,
      pkgs,
      ...
    }:
    let
      settings = {
        projectRootFile = "flake.nix";
        programs = {
          actionlint.enable = true;
          beautysh.enable = true;
          deadnix.enable = true;
          nixfmt.enable = true;
          prettier.enable = true;
          statix.enable = true;
          terraform.enable = true;
          zizmor.enable = true;
        };
        settings.formatter = {
          prettier.excludes = [
            ".github/workflows/*.yml"
            "secrets.json"
            "**/secrets.json"
            "**/secrets.yml"
          ];
        };
      };
    in
    {
      treefmt = {
        config = settings;
      };

      formatter = inputs.treefmt.lib.mkWrapper pkgs settings;

      devShells.treefmt = pkgs.mkShell {
        nativeBuildInputs = [
          config.treefmt.build.wrapper
        ]
        ++ (builtins.attrValues config.treefmt.build.programs);
      };
    };
}
