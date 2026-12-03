{
  lib,
  stdenv,
  fetchFromGitHub,
  deno,
  cacert,
  makeWrapper,
  autoPatchelfHook,
  sqlite,
  gitMinimal,
  gnutar,
  gzip,
}:

let
  version = "2.3.1";

  src = fetchFromGitHub {
    owner = "Dictionarry-Hub";
    repo = "Profilarr";
    tag = "v${version}";
    hash = "sha256-b+76GvuNIFIrf+Sts+uFERtCtqW/vORbS9X2YF4Uhkg=";
  };

  denoDeps = stdenv.mkDerivation {
    pname = "profilarr-deno-deps";
    inherit version src;

    nativeBuildInputs = [
      deno
      cacert
      sqlite
    ];

    SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";
    DENO_SQLITE_PATH = "${sqlite.out}/lib/libsqlite3${stdenv.hostPlatform.extensions.sharedLibrary}";

    buildPhase = ''
      runHook preBuild

      export HOME=$TMPDIR
      export DENO_DIR=$TMPDIR/deno-dir
      export DENO_NO_UPDATE_CHECK=1

      deno install --node-modules-dir --allow-scripts=npm:esbuild

      APP_BASE_PATH=./dist/build deno run -A npm:vite build

      deno cache dist/build/mod.ts

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -r node_modules $out/node_modules
      cp -r $DENO_DIR $out/deno-dir
      # Deno >= 2.9 symlinks node_compat_bin/node to its own binary
      rm -rf $out/deno-dir/node_compat_bin

      runHook postInstall
    '';

    dontFixup = true;

    outputHashMode = "recursive";
    outputHash =
      {
        x86_64-linux = "sha256-FfXIV7X1a5KFpHp5efeuuZBJSC6bpUse6//45CNIECk=";
        aarch64-linux = "sha256-DwEkBqZy+oDv/UywWpypHxV2CAScJ5eNf6yEZLEjGbA=";
      }
      .${stdenv.hostPlatform.system}
        or (throw "profilarr: unsupported system ${stdenv.hostPlatform.system}");
  };
in
stdenv.mkDerivation {
  pname = "profilarr";
  inherit version src;

  nativeBuildInputs = [
    deno
    makeWrapper
    autoPatchelfHook
    cacert
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    sqlite
  ];

  autoPatchelfIgnoreMissingDeps = [
    "libc.musl-x86_64.so.1"
    "libc.musl-aarch64.so.1"
  ];

  DENO_SQLITE_PATH = "${sqlite.out}/lib/libsqlite3${stdenv.hostPlatform.extensions.sharedLibrary}";

  postPatch = ''
    substituteInPlace svelte.config.js \
      --replace-fail "usage: 'deno-compile'," "usage: 'deno',"
  '';

  configurePhase = ''
    runHook preConfigure

    cp -r ${denoDeps}/node_modules .
    chmod -R u+w node_modules

    export DENO_DIR=$TMPDIR/deno-dir
    cp -r ${denoDeps}/deno-dir $DENO_DIR
    chmod -R u+w $DENO_DIR

    export DENO_NO_UPDATE_CHECK=1
    export HOME=$TMPDIR

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    APP_BASE_PATH=./dist/build deno run -A --cached-only npm:vite build

    deno cache dist/build/mod.ts

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/profilarr $out/bin $out/share
    cp -r node_modules dist src static deno.jsonc deno.lock \
      tsconfig.json svelte.config.js vite.config.ts $out/lib/profilarr/

    rm -rf $DENO_DIR/npm $DENO_DIR/v8_code_cache_v2*
    cp -r $DENO_DIR $out/share/deno-dir

    makeWrapper ${lib.getExe deno} $out/bin/profilarr \
      --run "cd $out/lib/profilarr" \
      --add-flags "run -A --cached-only --frozen --node-modules-dir=manual dist/build/mod.ts" \
      --prefix PATH : ${
        lib.makeBinPath [
          gitMinimal
          gnutar
          gzip
        ]
      } \
      --set-default DENO_DIR "$out/share/deno-dir" \
      --set-default DENO_NO_UPDATE_CHECK 1 \
      --set-default DENO_SQLITE_PATH "$DENO_SQLITE_PATH" \
      --set-default SSL_CERT_FILE "${cacert}/etc/ssl/certs/ca-bundle.crt"

    runHook postInstall
  '';

  meta = {
    description = "Configuration management for Radarr and Sonarr";
    homepage = "https://github.com/Dictionarry-Hub/Profilarr";
    license = lib.licenses.agpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "profilarr";
  };
}
