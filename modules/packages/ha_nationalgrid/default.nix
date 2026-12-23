{
  lib,
  fetchFromGitHub,
  home-assistant,
  buildHomeAssistantComponent,
  nix-update-script,
}:

let
  pythonPkgs = home-assistant.python3Packages;
in
buildHomeAssistantComponent rec {
  owner = "virtitnerd";
  domain = "national_grid_us";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "virtitnerd";
    repo = "ha_nationalgrid";
    tag = "v${version}";
    hash = "sha256-3LMzoWJwDlJbYQoeker/1DNpo1ANUmsc1nlBoriGmXA=";
  };

  dependencies = with pythonPkgs; [
    colorlog
    py-nationalgrid
  ];

  passthru.updateScript = nix-update-script { };

  meta = with lib; {
    description = "Home Assistant custom integration for National Grid";
    homepage = "https://github.com/virtitnerd/ha_nationalgrid";
    platforms = platforms.all;
    license = licenses.mit;
  };
}
