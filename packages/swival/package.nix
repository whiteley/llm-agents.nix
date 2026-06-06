{
  lib,
  python3,
  callPackage,
  fetchFromGitHub,
  versionCheckHook,
  versionCheckHomeHook,
}:

let
  # swival depends on several Python packages not yet in nixpkgs. Each is built
  # from source in its own file (see CONTRIBUTING precedent: mistral-vibe,
  # goose-cli).
  fast-cipher = callPackage ./fast-cipher.nix { };
  html-to-markdown = callPackage ./html-to-markdown.nix { };
  starlark-go = callPackage ./starlark-go.nix { };
  google-cloud-aiplatform = callPackage ./google-cloud-aiplatform.nix { };
in
python3.pkgs.buildPythonApplication rec {
  pname = "swival";
  version = "1.0.29";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "swival";
    repo = "swival";
    tag = version;
    hash = "sha256-Zs9YGteNyIFM+UvRfLLwkeZce4rVNpNGu3ncq+CZ41o=";
  };

  build-system = with python3.pkgs; [
    hatchling
  ];

  dependencies =
    (with python3.pkgs; [
      litellm
      tiktoken
      rich
      prompt-toolkit
      mcp
      rank-bm25
      httpx
      starlette
      uvicorn
      boto3
    ])
    ++ [
      html-to-markdown
      fast-cipher
      starlark-go
      google-cloud-aiplatform
    ];

  # swival pins conservative lower bounds; nixpkgs trails a few of them by a
  # patch/minor. The APIs swival uses are present in the nixpkgs versions, and
  # the versionCheckHook below exercises the runtime to confirm.
  pythonRelaxDeps = [
    "boto3"
    "litellm"
    "mcp"
    "rich"
    "starlette"
    "tiktoken"
    "uvicorn"
  ];

  pythonImportsCheck = [ "swival" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
    versionCheckHomeHook
  ];
  versionCheckProgramArg = [ "--version" ];

  passthru.category = "AI Coding Agents";

  meta = with lib; {
    description = "Small, powerful, open-source CLI coding agent that works with open models";
    homepage = "https://swival.dev/";
    changelog = "https://github.com/swival/swival/blob/${version}/ChangeLog.md";
    license = licenses.mit;
    sourceProvenance = with sourceTypes; [ fromSource ];
    platforms = platforms.unix;
    mainProgram = "swival";
  };
}
