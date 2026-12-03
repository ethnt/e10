{ buildGo127Module
, fetchFromGitHub
, stdenvNoCC
, fetchPnpmDeps
, pnpm_10
, nodejs_24
, pnpmConfigHook
, makeBinaryWrapper
, pkg-config
, vips
, lib
, git
, bash
, jellyfin-ffmpeg
, jellyfin-web
, fetchNpmDeps
}:

buildGo127Module rec {
  pname = "silo-server";
  name = pname;
  version = "0-unstable-2026-12-02";

  src = fetchFromGitHub {
    owner = "Silo-Server";
    repo = pname;
    rev = "0de8db672620993a281700dc6f4f37cb2a848a5b";
    hash = "sha256-nbjR0L2dPJq8WwQO5PoO9Um1gc5X/h8Uqcy5qBkwRMk=";
  };

  web = stdenvNoCC.mkDerivation (webAttrs: {
    pname = "${pname}-web";
    inherit version src;

    pnpmRoot = "web";
    pnpmDeps = fetchPnpmDeps {
      inherit (webAttrs) pname version src;
      pnpm = pnpm_10;
      fetcherVersion = 4;
      sourceRoot = "${src.name}/web";
      hash = "sha256-7RzdnE+KkjvobYiB4FEahBA1I1jgy359mvrRBsd8tYY=";
    };

    nativeBuildInputs = [
      nodejs_24
      pnpm_10
      pnpmConfigHook
    ];

    postPatch = ''
      substituteInPlace web/package.json \
        --replace-fail '"build": "node scripts/typecheck.mjs && vite build",' \
          '"build": "tsc -b && vite build",'
    '';

    buildPhase = ''
      runHook preBuild
      pnpm --dir web run build
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      cp -R web/dist $out
      runHook postInstall
    '';
  });

  vendorHash = "sha256-S8crY8fSEWmSneGUVP9QudG931DSjL3MZLKwkQULDYY=";

  subPackages = [ "cmd/silo" ];

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    vips
  ];

  preBuild = ''
    rm -rf web/dist
    cp -R ${web} web/dist
    chmod -R u+w web/dist
  '';

  overrideModAttrs = {
    preBuild = "";
  };

  ldflags = [
    "-s"
    "-w"
    "-X github.com/Silo-Server/silo-server/internal/buildinfo.revisionOverride=${src.rev}"
    "-X github.com/Silo-Server/silo-server/internal/buildinfo.dirtyOverride=false"
  ];

  doCheck = false;

  postInstall = ''
    wrapProgram "$out/bin/silo" \
      --prefix PATH : ${
        lib.makeBinPath [
          jellyfin-ffmpeg
          vips.bin
          git
          nodejs_24
          bash
        ]
      }
  '';

  passthru.jellyfin-web =
    let
      metadata = {
        component = "jellyfin-web";
        source_url = "https://github.com/jellyfin/jellyfin-web.git";
        version = "12.1";
        tag = "v${metadata.version}";
        commit_sha = "fae41f33eb7cd636a9ef68984adb82bb247a6e1b";
        checksum = "";
        build_command = "nix";
        installed_at = "1970-01-01T00:00:00Z";
        modified = true;
        patches = [ "silo-seek-reanchor-v1" ];
        license = "GPL-2.0";
      };
    in
    jellyfin-web.overrideAttrs (final: prev: {
      pname = "silo-jellyfin-web";
      inherit (metadata) version;

      src = fetchFromGitHub {
        owner = "jellyfin";
        repo = "jellyfin-web";
        inherit (metadata) tag;
        hash = "sha256-WR62ZkhLVn0+cbY0FEDvKcmCGb78tIiK2wIc5Y6rUn8=";
      };

      npmDeps = fetchNpmDeps {
        name = "silo-jellyfin-web-${metadata.version}-npm-deps";
        inherit (final) src;
        hash = "sha256-xsDGITy7W/CTER/c3qa3aD0L297s5OflePPgfRIV+Y8=";
      };

      patches = (prev.patches or [ ]) ++ [ ./jellyfin-web-seek-reanchor.patch ];

      postInstall = (prev.postInstall or "") + ''
        dir=$out/share/jellyfin-web
        cp LICENSE $dir/LICENSE
        cat > $dir/SILO-JELLYFIN-WEB.json <<'EOF'
        ${builtins.toJSON metadata}
        EOF
        cat > $dir/SILO-JELLYFIN-WEB-SOURCE.txt <<'EOF'
        Jellyfin Web compatibility component

        Source: ${metadata.source_url}
        Tag: ${metadata.tag}
        Commit: ${metadata.commit_sha}
        License: ${metadata.license}
        Build: ${metadata.build_command}
        Modified: true
        Patches: ${lib.concatStringsSep ", " metadata.patches}
        EOF
      '';
    });

  meta.mainProgram = "silo";
}
