{
  lib,
  stdenvNoCC,
  python3,
  fetchPypi,
  fetchFromGitHub,
  rustPlatform,
  cargo,
  rustc,
  maturin,
}:

let
  version = "3.5.7";

  # The PyPI sdist carries the assembled Python package, the maturin config and
  # the complete Cargo.lock, but omits the core `html-to-markdown-rs` crate
  # (it's referenced via a `[patch.crates-io]` path and isn't published to
  # crates.io). The GitHub tag has the full Cargo workspace. We graft the core
  # crate from GitHub into the sdist tree to produce a self-contained source
  # that both maturin and fetchCargoVendor can resolve offline.
  ghSrc = fetchFromGitHub {
    owner = "kreuzberg-dev";
    repo = "html-to-markdown";
    tag = "v${version}";
    hash = "sha256-zqTALIRi3/KICNoOsXdAKFp++zKt8YPBMn26KzUSDbc=";
  };

  sdist = fetchPypi {
    pname = "html_to_markdown";
    inherit version;
    hash = "sha256-8utZphSDDagn5tysCqJT0mE3Nc0QRCkyNoJ1Hs15sNo=";
  };

  # Self-contained source: sdist + the missing core crate. Used as `src` below
  # and handed to fetchCargoVendor so the lockfile lives in-tree (no committed
  # Cargo.lock) and the workspace's path patch resolves.
  src = stdenvNoCC.mkDerivation {
    pname = "html-to-markdown-source";
    inherit version;
    srcs = [ sdist ];
    sourceRoot = "html_to_markdown-${version}";
    dontConfigure = true;
    dontBuild = true;
    installPhase = ''
      cp -r --no-preserve=mode ${ghSrc}/crates/html-to-markdown crates/html-to-markdown
      cp -r . $out
    '';
  };
in
python3.pkgs.buildPythonPackage {
  pname = "html-to-markdown";
  inherit version src;
  pyproject = true;

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit src;
    name = "html-to-markdown-${version}";
    hash = "sha256-B+B1pRdv2YtWI/lUBQmk3ohJwmLjno5C+zr7vKVMUos=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    cargo
    rustc
    maturin
  ];

  pythonImportsCheck = [ "html_to_markdown" ];

  meta = with lib; {
    description = "High-performance HTML to Markdown converter (Rust-backed)";
    homepage = "https://github.com/kreuzberg-dev/html-to-markdown";
    license = licenses.mit;
    sourceProvenance = with sourceTypes; [ fromSource ];
    platforms = platforms.all;
  };
}
