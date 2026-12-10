{
  lib,
  stdenvNoCC,
  cacert,
  curl,
  jq,
}:
let
  version = "3.3.0";
  layerDigest = "sha256:413f5ef074f64e36933a398f25e332560a418d09a2980203c79ea2053e2e0e96";
in
stdenvNoCC.mkDerivation {
  pname = "tracearr-basemap";
  inherit version;

  dontUnpack = true;

  nativeBuildInputs = [
    curl
    jq
  ];

  impureEnvVars = lib.fetchers.proxyImpureEnvVars;

  buildCommand = ''
    curlOpts=(--silent --show-error --fail --location
      --cacert "${cacert}/etc/ssl/certs/ca-bundle.crt")

    token=$(curl "''${curlOpts[@]}" \
      "https://ghcr.io/token?scope=repository:connorgallopo%2Ftracearr:pull&service=ghcr.io" \
      | jq -r .token)

    curl "''${curlOpts[@]}" -H "Authorization: Bearer $token" \
      "https://ghcr.io/v2/connorgallopo/tracearr/blobs/${layerDigest}" \
      | gzip -d | tar -xO app/data/basemap.pmtiles > $out
  '';

  outputHashMode = "flat";
  outputHashAlgo = "sha256";
  outputHash = "sha256-X4ThWH6xDiOwsj8oQQC5jwMeZ3mlTJ4f7vkDwC/p928=";

  passthru.updateScript = ./update.sh;

  meta = {
    description = "PMTiles vector basemap shipped in the Tracearr container image";
    homepage = "https://github.com/connorgallopo/Tracearr";
    license = lib.licenses.odbl;
    platforms = lib.platforms.all;
  };
}
