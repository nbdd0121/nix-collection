{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  nix-update-script,
}:
(buildHomeAssistantComponent rec {
  owner = "hasscc";
  domain = "tianqi";
  version = "0-unstable-2026-12-30";

  src = fetchFromGitHub {
    inherit owner;
    repo = "tianqi";
    rev = "013dd0821cb1e1ff6b26ccffeec605adff279b87";
    hash = "sha256-vvzhKKyTfeUMIcJjkOzQGf/OPZakkHPLLLJLYOg4U+g=";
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
