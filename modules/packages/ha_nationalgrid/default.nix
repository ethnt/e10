{
  fetchFromGitHub,
  home-assistant,
  buildHomeAssistantComponent,
}:

let
  pythonPkgs = home-assistant.python3Packages;
in
buildHomeAssistantComponent rec {
  owner = "virtitnerd";
  domain = "national_grid_us";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "virtitnerd";
    repo = "ha_nationalgrid";
    tag = "v${version}";
    hash = "sha256-sVCO8PcZO1qAb039d0Qy1dWE7SD13AKXxqIHAdqHswA=";
  };

  dependencies = with pythonPkgs; [
    colorlog
    py-nationalgrid
  ];
}
