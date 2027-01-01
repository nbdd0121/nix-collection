{
  lib,
  fetchurl,
  buildDunePackage,
  logs,
  menhir,
  menhirLib,
  zarith,
  python3,
}:

buildDunePackage rec {
  pname = "herdtools7";
  version = "7.59";

  src = fetchurl {
    url = "https://github.com/herd/herdtools7/archive/refs/tags/${version}.tar.gz";
    hash = "sha256-tmA3RI26tOY0meY8pz2w52l7auvZvRB3F02IfaoUhiY=";
  };

  nativeBuildInputs = [
    menhir
    python3
  ];

  propagatedBuildInputs = [
    logs
    menhirLib
    zarith
  ];

  env = {
    DUNE_CACHE = "disabled";
  };

  preBuild = ''
    ./version-gen.sh $out
  '';

  buildPhase = ''
    runHook preBuild
    dune build -p herdtools7,aslref -j "$NIX_BUILD_CORES" herdtools7.install
    runHook postBuild
  '';

  postInstall = ''
    mkdir -p $out/share/herdtools7
    cp -r herd/libdir $out/share/herdtools7/herd
    cp -r litmus/libdir $out/share/herdtools7/litmus
    cp -r jingle/libdir $out/share/herdtools7/jingle
  '';

  passthru.updateScript = ./update.sh;

  meta = with lib; {
    homepage = "https://github.com/herd/herdtools7";
    description = "The Herd toolsuite to deal with .cat memory models";
    license = licenses.cecill-b;
  };
}
