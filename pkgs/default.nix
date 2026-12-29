{ pkgs }:
{
  inherit (pkgs.callPackage ./mongodb-bin { }) mongodb-bin-7_0;
  herdtools7 = pkgs.ocamlPackages.callPackage ./herdtools7 { };
  coccinelle4rust = pkgs.callPackage ./coccinelle4rust.nix { };
  breaktimer = pkgs.callPackage ./breaktimer.nix { };
  brow6el = pkgs.callPackage ./brow6el { };
  kernel-kup = pkgs.perlPackages.callPackage ./kernel-kup { };
  audio-share = pkgs.callPackage ./audio-share.nix { };
  chip-tool = pkgs.callPackage ./chip-tool { };
  cargo-unmaintained = pkgs.callPackage ./cargo-unmaintained.nix { };
  hass-espsomfy-rts = pkgs.callPackage ./hass-espsomfy-rts.nix { };
  hass-tabbed-card = pkgs.callPackage ./hass-tabbed-card.nix { };
  hass-illuminance = pkgs.callPackage ./hass-illuminance.nix { };
  hass-layout-card = pkgs.callPackage ./hass-layout-card.nix { };
  hass-tianqi = pkgs.callPackage ./hass-tianqi.nix { };
  ipt2socks = pkgs.callPackage ./ipt2socks.nix { };
  mullvad-upgrade-tunnel = pkgs.callPackage ./mullvad-upgrade-tunnel.nix { };
  gemini-search-mcp = pkgs.callPackage ./gemini-search-mcp.nix { };
  brave-search-mcp = pkgs.callPackage ./brave-search-mcp { };
}
