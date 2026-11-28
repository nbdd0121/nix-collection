{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  nix-update-script,
}:
(buildHomeAssistantComponent rec {
  owner = "hasscc";
  domain = "tianqi";
  version = "0-unstable-2026-11-19";

  src = fetchFromGitHub {
    inherit owner;
    repo = "tianqi";
    rev = "38dd598acbff9f254c4e95b4655913337be6956e";
    hash = "sha256-/SO99BM/tkMZYsuv1wlUFFQ5NzPxRCdH6SPNHqzc3HQ=";
  };

  dontBuild = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--flake"
      "--version=branch"
    ];
  };

  meta = with lib; {
    homepage = "https://github.com/hasscc/tianqi";
  };
  # Re-declare version here so nix-update sees its source position in this repo rather than nixpkgs' buildHomeAssistantComponent
}).overrideAttrs
  (prev: {
    inherit (prev) version;
    __intentionallyOverridingVersion = true;
  })
