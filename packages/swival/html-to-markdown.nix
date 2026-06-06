{
  lib,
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
  # crates.io). The GitHub tag has the full Cargo workspace. Pull just the core
  # crate out of the GitHub source and graft it into the sdist tree so the
  # existing `path = "crates/html-to-markdown"` patch resolves offline.
  ghSrc = fetchFromGitHub {
    owner = "kreuzberg-dev";
    repo = "html-to-markdown";
    tag = "v${version}";
    hash = "sha256-zqTALIRi3/KICNoOsXdAKFp++zKt8YPBMn26KzUSDbc=";
  };
in
python3.pkgs.buildPythonPackage {
  pname = "html-to-markdown";
  inherit version;
  pyproject = true;

  src = fetchPypi {
    pname = "html_to_markdown";
    inherit version;
    hash = "sha256-8utZphSDDagn5tysCqJT0mE3Nc0QRCkyNoJ1Hs15sNo=";
  };

  postPatch = ''
    cp -r --no-preserve=mode ${ghSrc}/crates/html-to-markdown crates/html-to-markdown
  '';

  # The sdist's Cargo.lock, committed alongside this file (the sdist tarball
  # has it, but importCargoLock needs a path it can read at eval time).
  cargoDeps = rustPlatform.importCargoLock {
    lockFile = ./html-to-markdown-Cargo.lock;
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
