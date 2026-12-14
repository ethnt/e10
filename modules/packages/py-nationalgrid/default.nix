{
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
  version = "0.6.8";

  src = fetchFromGitHub {
    owner = "virtitnerd";
    repo = "py-nationalgrid";
    tag = "v${version}";
    hash = "sha256-j3HbVI/5VOzA3fZt6qo5VETktHWPPYjxv01TwsycMWY=";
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
}
