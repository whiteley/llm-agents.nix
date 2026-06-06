{
  lib,
  python3,
  fetchPypi,
}:

python3.pkgs.buildPythonPackage rec {
  pname = "fast-cipher";
  version = "0.2.2";
  pyproject = true;

  src = fetchPypi {
    pname = "fast_cipher";
    inherit version;
    hash = "sha256-Pw5Wv7UMYuWq/1tbls4KDrlujWn76cLaIwdtrWgs+Yw=";
  };

  build-system = with python3.pkgs; [
    setuptools
  ];

  pythonImportsCheck = [ "fast_cipher" ];

  meta = with lib; {
    description = "Fast pure-Python cipher utilities used by swival";
    homepage = "https://pypi.org/project/fast-cipher/";
    license = licenses.mit;
    sourceProvenance = with sourceTypes; [ fromSource ];
    platforms = platforms.all;
  };
}
