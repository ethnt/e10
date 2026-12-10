{
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation rec {
  pname = "grafana-postgresql-datasource";
  version = "14.0.0";

  src = fetchurl {
    name = "${pname}-${version}.zip";
    url = "https://grafana.com/api/plugins/${pname}/versions/${version}/download";
    hash = "sha256-6PfWW268noIU6qUAYA3SPtvr/vMjAiPcobrynvxHTkA=";
  };

  nativeBuildInputs = [ unzip ];

  installPhase = ''
    cp -R "." "$out"
    chmod -R a-w "$out"
    chmod u+w "$out"
  '';
}
