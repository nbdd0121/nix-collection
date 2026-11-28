# Base on https://github.com/Sped0n/chip-host-tools.nix/blob/main/packages/chip-host-tools/base.nix
# Modified to just support latest version.
{
  lib,
  stdenv,
  fetchgit,
  fetchFromGitHub,
  zap-chip,
  gn,
  ninja,
  pkg-config,
  python3,
  glib,
  ccache,
  ccacheWrapper,
  dbus,
  avahi,
  libevent,
  openssl,
  readline,
}:
let
  version = "1.6.1.0";

  src = fetchFromGitHub {
    owner = "project-chip";
    repo = "connectedhomeip";
    rev = "v1.6.1.0";
    hash = "sha256-R7NjfWTAHTVWLTkhs089AAU5WQse4XqtDt+NTDO56bU=";
  };

  openthreadSrc = fetchFromGitHub {
    owner = "openthread";
    repo = "openthread";
    rev = "8bb5b30b2bd7c3e17101cfe9837d4ddf486502c3";
    hash = "sha256-Cf9gSLwygE13jkXvY+IE4QHE7rOoRpse+5Xkfa7az4U=";
  };

  fetchedSubmoduleSources = [
    {
      path = "third_party/nlassert/repo";
      url = "https://github.com/nestlabs/nlassert.git";
      rev = "c5892c5ae43830f939ed660ff8ac5f1b91d336d3";
      hash = "sha256-CT15ld/VuyBHz3du+npBnmBDHuFM11fFjusDgvTAS3k=";
    }
    {
      path = "third_party/nlio/repo";
      url = "https://github.com/nestlabs/nlio.git";
      rev = "0e725502c2b17bb0a0c22ddd4bcaee9090c8fb5c";
      hash = "sha256-LGvIhFB5iLYPDrj4J2hYBZ7Erxxq7mi7dg/8VrKDo1E=";
    }
    {
      path = "third_party/pigweed/repo";
      url = "https://github.com/google/pigweed.git";
      rev = "8bc35d07baf8000f8db57674a23c5e06f7516d79";
      hash = "sha256-MgS6iinARHSJhzsLJ7pDxeANo16sRHiUz0UoO+4cTm4=";
    }
    {
      path = "third_party/perfetto/repo";
      url = "https://github.com/google/perfetto.git";
      rev = "c1bbc165292877349b219a12498c1e768015a9e8";
      hash = "sha256-JuE3JBKAKxbxEgAA3u6w6jVtSCkzXT7yOIFeRAZIWbw=";
    }
    {
      path = "third_party/lwip/repo";
      url = "https://github.com/lwip-tcpip/lwip.git";
      rev = "3d896ba0a37ff3ce73270ca5e230707fe47f60e3";
      hash = "sha256-UDz+ptI/ssKb2HwmM3aE1XWtYcaGF/JmnVqnpa9CI38=";
    }
    {
      path = "third_party/libwebsockets/repo";
      url = "https://github.com/warmcat/libwebsockets";
      rev = "98fcfb5a3e24db7d7bfde2855e64d69a19382433";
      hash = "sha256-VY5caFHEJY06Vb4abDKmfcL12lRkmk0auxb/4ZZwqqc=";
    }
    {
      path = "third_party/editline/repo";
      url = "https://github.com/troglobit/editline.git";
      rev = "79c39d2756d02db6887b4669c45cce0eae05f9c8";
      hash = "sha256-elREUDoHseXQzq0vXw6scz+FbyIgrt8BOrL1Qk5wOfE=";
    }
    {
      path = "third_party/nanopb/repo";
      url = "https://github.com/nanopb/nanopb.git";
      rev = "98bf4db69897b53434f3d0ba72e0a3ab1a902824";
      hash = "sha256-zXhUEajCZ24VA/S0pSFewz096s8rmhKARSWbSC5TdAg=";
    }
    {
      path = "third_party/jsoncpp/repo";
      url = "https://github.com/open-source-parsers/jsoncpp.git";
      rev = "8519b8381f3c741ad1421f88237b1deda0b11412";
      hash = "sha256-5cH9G4/TVCM5HX6QSk3P4m5+cwuK4x8hP9FohBcmjik=";
    }
    {
      path = "third_party/ot-commissioner/repo";
      url = "https://github.com/openthread/ot-commissioner.git";
      rev = "8922c6a5e8f5206cfb0c8f1b0b89b76abb6c5e10";
      hash = "sha256-zawgvGSywZezS1ZIVUrIwP6zEMsC8lWLGJsDhXxvWhs=";
      fetchSubmodules = true;
    }
    {
      path = "third_party/uriparser/repo";
      url = "https://github.com/uriparser/uriparser.git";
      rev = "04d8b8df5e0c6bf6c06e472540c015943a613bd2";
      hash = "sha256-k4hRy4kfsaxUNIITPNxzqVgl+AwiR1NpKcE9DtAbwxc=";
    }
  ];

  skippedSubmodulePaths = [ ];

  pythonEnv = python3.withPackages (
    ps: with ps; [
      click
      coloredlogs
      jinja2
      lark
      lxml
      ps."python-path"
    ]
  );

  ccCompiler = "${ccacheWrapper}/bin/cc";
  cxxCompiler = "${ccacheWrapper}/bin/c++";
  gnTargetCpu =
    {
      aarch64 = "arm64";
      x86_64 = "x64";
      i686 = "x86";
      armv7l = "arm";
    }
    .${stdenv.hostPlatform.parsed.cpu.name}
      or (throw "Unsupported GN target_cpu for ${stdenv.hostPlatform.system}");

  gnArgs = [
    "chip_build_tools=true"
    ''chip_mdns="platform"''
    ''chip_crypto="openssl"''
    "chip_inet_config_enable_ipv4=false"
    "symbol_level=0"
    "is_debug=false"
    ''custom_toolchain="//build/toolchain/custom"''
    ''target_cc="${ccCompiler}"''
    ''target_cxx="${cxxCompiler}"''
    ''target_ar="${stdenv.cc.bintools}/bin/ar"''
    ''target_cpu="${gnTargetCpu}"''
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ ''mac_deployment_target="darwin"'' ];

  submoduleSources =
    map (
      { path, ... }@source:
      {
        inherit path;
        src = fetchgit (removeAttrs source [ "path" ]);
      }
    ) fetchedSubmoduleSources
    ++ [
      {
        path = "third_party/openthread/repo";
        src = openthreadSrc;
      }
    ];

  linkedSubmoduleSources = builtins.filter (
    source: !(builtins.elem source.path skippedSubmodulePaths)
  ) submoduleSources;

  linkSubmodules = lib.concatMapStringsSep "\n" (
    { path, src }:
    ''
      rmdir "${path}"
      mkdir -p "$(dirname "${path}")"
      ln -s ${src} "${path}"
    ''
  ) submoduleSources;
in
stdenv.mkDerivation {
  pname = "chip-host-tool";

  inherit version src;

  strictDeps = true;
  enableParallelBuilding = true;
  hardeningDisable = lib.optionals stdenv.hostPlatform.isDarwin [ "stackclashprotection" ];

  nativeBuildInputs = [
    ccache
    gn
    ninja
    pkg-config
    zap-chip
    pythonEnv
    glib
  ];

  buildInputs = [
    glib
    libevent
    openssl
    readline
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    avahi
    dbus
  ];

  doInstallCheck = true;

  postPatch = ''
    ${linkSubmodules}

    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      python -c '
      from pathlib import Path

      path = Path("examples/chip-tool/BUILD.gn")
      old = """if (chip_device_platform == \"darwin\" || chip_crypto == \"boringssl\") {"""
      new = """if (chip_crypto == \"boringssl\") {"""
      content = path.read_text()
      if old not in content:
          raise SystemExit("failed to locate chip-tool boringssl dependency condition")
      path.write_text(content.replace(old, new, 1))
      '
    ''}

    cat > build_overrides/pigweed_environment.gni <<'EOF'
    # Generated for Nix builds.
    # The full Pigweed bootstrap flow downloads external tools and is intentionally skipped here.
    EOF
  '';

  configurePhase = ''
    runHook preConfigure

    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"

    export CC="${ccCompiler}"
    export CXX="${cxxCompiler}"

    build_dir="$PWD/out/host"
    mkdir -p "$build_dir"

    gn gen \
      --check \
      --fail-on-unused-args \
      --script-executable="${pythonEnv}/bin/python" \
      "$build_dir" \
      --args='${lib.concatStringsSep " " gnArgs}'

    runHook postConfigure
  '';

  buildPhase = ''
    ninjaFlagsArray+=(
      -C "$PWD/out/host"
      chip-tool
      chip-cert
    )
    ninjaBuildPhase
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 out/host/chip-tool "$out/bin/chip-tool"
    install -Dm755 out/host/chip-cert "$out/bin/chip-cert"

    runHook postInstall
  '';

  installCheckPhase = ''
    runHook preInstallCheck

    set -o pipefail

    payload_parse_output="$TMPDIR/chip-tool-payload-parse.txt"
    "$out/bin/chip-tool" payload parse-setup-payload 34970112332 2>&1 | tee "$payload_parse_output"
    grep -q "Passcode:.*20202021" "$payload_parse_output"

    "$out/bin/chip-cert" help

    runHook postInstallCheck
  '';

  passthru.updateScript = ./update.sh;

  meta = with lib; {
    description = "Matter host tools from Project CHIP";
    homepage = "https://github.com/project-chip/connectedhomeip";
    license = licenses.asl20;
    mainProgram = "chip-tool";
    platforms = platforms.unix;
  };
}
