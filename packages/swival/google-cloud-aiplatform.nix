{
  lib,
  python3,
  fetchFromGitHub,
}:

# swival only needs the core Vertex AI client surface, so this packages just
# the required dependencies (no tensorflow/ray/mlflow/langchain extras). The
# closed nixpkgs PR #359718 is a useful reference, but it pinned 1.73.0 and
# setuptools; modern releases use the same setuptools build with a slightly
# larger required-dependency set (google-genai, docstring-parser).
python3.pkgs.buildPythonPackage rec {
  pname = "google-cloud-aiplatform";
  version = "1.156.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "googleapis";
    repo = "python-aiplatform";
    tag = "v${version}";
    hash = "sha256-IYd3Du08WfNl+eVZBW97qlCIpefxK28q+uUiDqFQQUQ=";
  };

  build-system = with python3.pkgs; [ setuptools ];

  # nixpkgs ships protobuf 7.x; upstream still caps at <7.0.0. The generated
  # protobuf bindings work fine against 7.x, so relax the upper bound.
  pythonRelaxDeps = [ "protobuf" ];

  dependencies =
    with python3.pkgs;
    [
      google-api-core
      google-auth
      proto-plus
      protobuf
      packaging
      google-cloud-storage
      google-cloud-bigquery
      google-cloud-resource-manager
      google-genai
      pydantic
      typing-extensions
      docstring-parser
    ]
    ++ google-api-core.optional-dependencies.grpc;

  pythonImportsCheck = [ "google.cloud.aiplatform" ];

  # Test suite pulls in the heavy optional extras (tensorflow, ray, ...) and
  # reaches out to live GCP endpoints.
  doCheck = false;

  meta = with lib; {
    description = "Vertex AI API client library";
    homepage = "https://github.com/googleapis/python-aiplatform";
    license = licenses.asl20;
    sourceProvenance = with sourceTypes; [ fromSource ];
    platforms = platforms.all;
  };
}
