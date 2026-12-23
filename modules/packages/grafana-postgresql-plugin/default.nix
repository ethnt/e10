{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation rec {
  pname = "grafana-postgresql-datasource";
  version = "14.1.0";

  src = fetchurl {
    name = "${pname}-${version}.zip";
    url = "https://grafana.com/api/plugins/${pname}/versions/${version}/download";
    hash = "sha256-YT/S6qbyZYVRSWTJHF6ofCkdBD0br8eAfWDAPtMSPXU=";
  };

  nativeBuildInputs = [ unzip ];

  installPhase = ''
    cp -R "." "$out"
    chmod -R a-w "$out"
    chmod u+w "$out"
  '';

  meta = with lib; {
    description = "PostgreSQL data source plugin that allows you to query and visualize data from a PostgreSQL compatible database.";
    homepage = "https://grafana.com/grafana/plugins/grafana-postgresql-datasource";
    platforms = platforms.all;
    license = licenses.gpl3Only;
  };
}
