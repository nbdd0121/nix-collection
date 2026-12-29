{
  lib,
  stdenvNoCC,
  fetchurl,
  nodejs,
  makeWrapper,
}:
stdenvNoCC.mkDerivation rec {
  pname = "brave-search-mcp";
  version = "3.0.1";

  src = fetchurl {
    url = "https://registry.npmjs.org/${pname}/-/${pname}-${version}.tgz";
    hash = "sha512-MGqsvDs7AUgeAAiRxwrKSlYfcmLYug457yI3GmdFdwU/R4LOdZ27UvH5YrqzNZ6AkD7pIV0Dk4BUvRJpTdoOqQ==";
  };

  sourceRoot = "package";

  nativeBuildInputs = [
    makeWrapper
    nodejs
  ];

  installPhase = ''
    runHook preInstall

    dest="$out/lib/node_modules/${pname}"
    mkdir -p "$dest"
    cp -R . "$dest/"

    makeWrapper ${lib.getExe nodejs} "$out/bin/${pname}" \
      --add-flags "$dest/dist/index.js"

    runHook postInstall
  '';

  meta = {
    description = "An MCP Server implementation that integrates the Brave Search API";
    homepage = "https://github.com/mikechao/brave-search-mcp";
    license = lib.licenses.gpl3Only;
    mainProgram = pname;
    platforms = lib.platforms.unix;
  };
}
