{
  lib,
  stdenvNoCC,
  cacert,
  curl,
  jq,
}:
let
  version = "3.3.3";
  layerDigest = "sha256:c2f7d66589fa2ab8fd55606f7994af768cabf1bf78b1832bcda9544d51c0ac95";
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
  outputHash = "sha256-CPiZ61JfciERNtP1UsHBr+tKeaHBa3dzE7y0QvExibg=";

  passthru.updateScript = ./update.sh;

  meta = {
    description = "PMTiles vector basemap shipped in the Tracearr container image";
    homepage = "https://github.com/connorgallopo/Tracearr";
    license = lib.licenses.odbl;
    platforms = lib.platforms.all;
  };
}
