{
  lib,
  fetchFromGitLab,
  rustPlatform,
  python3,
  nix-update-script,
}:
rustPlatform.buildRustPackage {
  pname = "coccinelle4rust";
  version = "0-unstable-2026-12-15";

  src = fetchFromGitLab {
    domain = "gitlab.inria.fr";
    owner = "coccinelle";
    repo = "coccinelleforrust";
    rev = "6b30081c8b5e733a7714affc412c7b522ac181ff";
    hash = "sha256-DlTcrVSkhFTVAxZUgIo4T48VXwK7ol9nmoqEPKnKx0o=";
  };

  cargoHash = "sha256-fKbv1oau0UBGD1/n9TWCARhGKhvd3s2wliIS4fxZO6E=";

  nativeBuildInputs = [ python3 ];

  doCheck = false;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--flake"
      "--version=branch"
    ];
  };

  meta = with lib; {
    description = "Semantic patching tool for Rust";
    homepage = "https://gitlab.inria.fr/coccinelle/coccinelleforrust";
    license = with licenses; [ gpl2 ];
    mainProgram = "cfr";
  };
}
