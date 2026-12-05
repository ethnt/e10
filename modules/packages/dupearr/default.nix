{
  buildGo127Module,
  fetchFromGitHub,
  nodejs,
  fetchNpmDeps,
  npmHooks,
  nix-update-script,
  lib,
}:

buildGo127Module rec {
  pname = "dupearr";
  name = pname;
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "sl0wz3r";
    repo = pname;
    tag = "v${version}";
    hash = "sha256-Cr5yzEsxG2DlmarNOTLlRTkAi/FSwWpsmQSU4xrVgjE=";
  };

  vendorHash = "sha256-VHI1etTDK8C7/P4XDpwRKTD/k1POOMdRDyv9XNzZE4Y=";

  npmDeps = fetchNpmDeps {
    name = "${pname}-${version}-npm-deps";
    inherit src;
    sourceRoot = "${src.name}/web";
    hash = "sha256-wvZeT01I6s45d2sTXR+ye02aCWk01ZqcB/GlehnWMS0=";
  };

  overrideModAttrs = oldAttrs: {
    nativeBuildInputs = lib.remove npmHooks.npmConfigHook oldAttrs.nativeBuildInputs;
    preBuild = null;
  };

  npmRoot = "web";

  nativeBuildInputs = [
    nodejs
    npmHooks.npmConfigHook
  ];

  preBuild = ''
    npm --prefix web run build
  '';

  passthru.updateScript = nix-update-script { };

  meta.mainProgram = "dupearr";
}
