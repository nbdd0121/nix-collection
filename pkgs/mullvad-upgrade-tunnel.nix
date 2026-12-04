{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "mullvad-upgrade-tunnel";
  version = "1.0.6";

  src = fetchFromGitHub {
    owner = "mullvad";
    repo = "wgephemeralpeer";
    rev = "v${version}";
    hash = "sha256-Dut6XnWWjtrmuuCxqwdLN4rnicXp1+MgZLkmmnCaZUc=";
  };

  vendorHash = null;

  subPackages = [ "cmd/mullvad-upgrade-tunnel" ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.VERSION=v${version}"
  ];

  meta = {
    description = "Utility for establishing post-quantum-secure WireGuard tunnels with Mullvad";
    homepage = "https://github.com/mullvad/wgephemeralpeer";
    changelog = "https://github.com/mullvad/wgephemeralpeer/blob/v${version}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    mainProgram = "mullvad-upgrade-tunnel";
    platforms = lib.platforms.unix;
  };
}
