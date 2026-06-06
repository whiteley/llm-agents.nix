{
  lib,
  stdenv,
  python3,
  fetchPypi,
  go,
}:

python3.pkgs.buildPythonPackage rec {
  pname = "starlark-go";
  version = "1.0.1";
  pyproject = true;

  src = fetchPypi {
    pname = "starlark_go";
    inherit version;
    hash = "sha256-xGkRQh45WXGyv4TkmlVHWu5+JaTeSWOvv2E325FQmtw=";
  };

  # setuptools-golang is not packaged in nixpkgs; vendor it from PyPI so the
  # setuptools build backend can compile the cgo `-buildmode=c-shared`
  # extension. It only depends on setuptools, which is already present.
  setuptools-golang = python3.pkgs.buildPythonPackage rec {
    pname = "setuptools-golang";
    version = "2.9.0";
    pyproject = true;
    src = fetchPypi {
      pname = "setuptools_golang";
      inherit version;
      hash = "sha256-D2mWSI7SVLugHmeOrh/2j+IGiHhdikLw+q1DYcMWVSs=";
    };
    build-system = with python3.pkgs; [ setuptools ];
    dependencies = with python3.pkgs; [ setuptools ];
    doCheck = false;
  };

  # `go build -buildmode=c-shared` needs the module dependencies offline.
  # Vendor them into a fixed-output derivation and hand setuptools-golang a
  # GOPATH/GOFLAGS that resolves everything from the local module cache.
  goModules = stdenv.mkDerivation {
    pname = "${pname}-go-modules";
    inherit version src;
    nativeBuildInputs = [ go ];
    dontConfigure = true;
    buildPhase = ''
      export GOPATH=$TMPDIR/go
      export GOCACHE=$TMPDIR/go-cache
      export GO111MODULE=on
      go mod download
    '';
    installPhase = ''
      cp -r --reflink=auto $GOPATH/pkg/mod/cache/download $out
    '';
    outputHashMode = "recursive";
    outputHashAlgo = "sha256";
    outputHash = "sha256-E9oSwZMGSgUfqaFCOuq2VZwE9LH0dK45I74cu/xn73k=";
  };

  build-system = [
    python3.pkgs.setuptools
    python3.pkgs.setuptools-scm
    python3.pkgs.wheel
    setuptools-golang
  ];

  nativeBuildInputs = [ go ];

  preBuild = ''
    export GOPATH=$TMPDIR/go
    export GOCACHE=$TMPDIR/go-cache
    export GOFLAGS=-mod=mod
    export GOPROXY=file://${goModules}
    export GO111MODULE=on
    export SETUPTOOLS_GOLANG_GOPATH=$TMPDIR/go
  '';

  pythonImportsCheck = [ "starlark_go" ];

  meta = with lib; {
    description = "Python bindings for the Go implementation of Starlark";
    homepage = "https://github.com/caketop/python-starlark-go";
    license = licenses.asl20;
    sourceProvenance = with sourceTypes; [ fromSource ];
    platforms = platforms.unix;
  };
}
