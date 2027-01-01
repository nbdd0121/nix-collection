{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
}:
(buildHomeAssistantComponent rec {
  owner = "sibartlett";
  domain = "solar_illuminance";
  version = "6.1.0";

  src = fetchFromGitHub {
    inherit owner;
    repo = "ha-solar-illuminance";
    tag = "v${version}";
    hash = "sha256-ZKQTEI9lrds8i+m7e6AaAZJo66XH4To39vFH/lbv9tA=";
  };

  dontBuild = true;

  # Override default non-flake nix-update-script inherited from buildPythonPackage
  passthru.updateScript = null;

  meta = with lib; {
    description = "Estimate outdoor illuminance from the sun's elevation and local weather";
    homepage = "https://github.com/sibartlett/ha-solar-illuminance";
    license = licenses.asl20;
  };
  # Re-declare version here so nix-update sees its source position in this repo rather than nixpkgs' buildHomeAssistantComponent
}).overrideAttrs
  (prev: {
    inherit (prev) version;
    __intentionallyOverridingVersion = true;
  })
