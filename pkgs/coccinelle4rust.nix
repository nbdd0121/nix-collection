{
  lib,
  fetchFromGitLab,
  rustPlatform,
  python3,
  nix-update-script,
}:
rustPlatform.buildRustPackage {
  pname = "coccinelle4rust";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitLab {
    domain = "gitlab.inria.fr";
    owner = "coccinelle";
    repo = "coccinelleforrust";
    rev = "fdcfd4ede9a5ce389257f425294f75cd536164b4";
    hash = "sha256-3Mq8u4ATUN2+5XW2FJC0/PCUjXgSKcdZx35ycvtzrAQ=";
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
