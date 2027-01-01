{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "gemini-search-mcp";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "cwest";
    repo = "gemini-search-mcp";
    rev = "v${version}";
    hash = "sha256-YhzpxvIRoftVjrr0RN7yIj7/W/mHnhC4nyA2qtHo6Jw=";
  };

  vendorHash = "sha256-Uv+dJlu1F7lX93ZVHQxEG/9nQ09oB4ByDZw4Zhz63og=";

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
