{
  lib,
  rustPlatform,
  fetchFromGitLab,
  pkg-config,
  zstd,
  nix-update-script,
  aws-lc,
  symlinkJoin,
}:

rustPlatform.buildRustPackage rec {
  pname = "glitchtip-cli";
  version = "1.1.0";

  src = fetchFromGitLab {
    owner = "glitchtip";
    repo = pname;
    rev = "v${version}";
    sha256 = "sha256-XsYrBvR8L2D9QQO6x8LLa9g0rXMlfZwpcoHtYx0pWq0=";
  };

  cargoHash = "sha256-v4JRiggYTMvleOOuIZV+DRCdpHVRQryEujwAGwoGIQA=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ zstd ];

  env = {
    AWS_LC_SYS_SYSTEM_DIR = symlinkJoin {
      name = "aws-lc-prefix";
      paths = [
        (lib.getDev aws-lc)
        (lib.getLib aws-lc)
      ];
    };
  };

  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = with lib; {
    description = "Command-line tool for interacting with GlitchTip";
    homepage = "https://gitlab.com/glitchtip/glitchtip-cli";
    platforms = lib.platforms.all;
    license = licenses.mit;
    mainProgram = "glitchtip-cli";
  };
}
