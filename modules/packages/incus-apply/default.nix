{
  lib,
  buildGo126Module,
  fetchFromGitHub,
  nix-update-script,
}:

buildGo126Module rec {
  pname = "incus-apply";
  name = "incus-apply";
  version = "0.1.2";

  src = fetchFromGitHub {
    owner = "abiosoft";
    repo = "incus-apply";
    tag = "v${version}";
    hash = "sha256-gVVMly/snIZ1ju/L45rJDPnZjSqrW/d7BXHNBihi7u8=";
  };

  vendorHash = "sha256-u+nl3P7YNl+3DJIXo7pnDKF4PkoYLaHf3B1LqF9b+V8=";

  passthru.updateScript = nix-update-script { };

  meta = with lib; {
    description = "Declarative configuration management for Incus";
    homepage = "https://github.com/abiosoft/incus-apply";
    platforms = platforms.linux;
    license = licenses.asl20;
    mainProgram = "incus-apply";
  };
}
