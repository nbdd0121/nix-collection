{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
}:
(buildHomeAssistantComponent rec {
  owner = "pnbruckner";
  domain = "illuminance";
  version = "5.8.1";

  src = fetchFromGitHub {
    inherit owner;
    repo = "ha-${domain}";
    rev = version;
    hash = "sha256-3wXoz9yzdhWJo5Un5SdUdk/hYssvaqdGAAuW6+QGbZk=";
  };

  dontBuild = true;

  # Override default non-flake nix-update-script inherited from buildPythonPackage
  passthru.updateScript = null;

  meta = with lib; {
    description = "Home Assistant Illuminance Sensor";
    homepage = "https://github.com/pnbruckner/ha-illuminance";
    license = licenses.unlicense;
  };
  # Re-declare version here so nix-update sees its source position in this repo rather than nixpkgs' buildHomeAssistantComponent
}).overrideAttrs
  (prev: {
    inherit (prev) version;
    __intentionallyOverridingVersion = true;
  })
