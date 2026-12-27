{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  setuptools-scm,
  aiohttp,
  pyjwt,
  nix-update-script,
}:

buildPythonPackage rec {
  pname = "py-nationalgrid";
  version = "0.7.0";

  src = fetchFromGitHub {
    owner = "virtitnerd";
    repo = "py-nationalgrid";
    tag = "v${version}";
    hash = "sha256-yucn7AOqFE1bezotkXKgFl+WziVXRdLbdGeYRzH78wI=";
  };

  env.SETUPTOOLS_SCM_PRETEND_VERSION = version;

  doCheck = true;

  pyproject = true;

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    aiohttp
    pyjwt
  ];

  passthru.updateScript = nix-update-script { };

  meta = with lib; {
    description = "Python async client for the National Grid US customer API";
    homepage = "https://github.com/virtitnerd/py-nationalgrid";
    platforms = platforms.all;
    license = licenses.asl20;
  };
}
