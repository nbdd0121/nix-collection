{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "gemini-search-mcp";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "cwest";
    repo = "gemini-search-mcp";
    rev = "v${version}";
    hash = "sha256-2oZach7dJb3FwcT53g42lNXxyC6tf1Zl3a2p5Hs9DLw=";
  };

  vendorHash = "sha256-vTSEoM1MyqeoDubDj+TYubv0IJ5FYcWdnSGtxER34/k=";

  subPackages = [ "." ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/cwest/gemini-search-mcp/internal/version.Version=v${version}"
  ];

  meta = {
    description = "MCP server exposing Google Search grounding via Gemini";
    homepage = "https://github.com/cwest/gemini-search-mcp";
    changelog = "https://github.com/cwest/gemini-search-mcp/blob/v${version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "gemini-search-mcp";
    platforms = lib.platforms.unix;
  };
}
