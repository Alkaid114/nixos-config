{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

let
  version = "0.1.0-beta.6";

  sources = {
    x86_64-linux = {
      url = "https://github.com/daeuniverse/honk/releases/download/v${version}/honk-core-v${version}-x86_64-unknown-linux-gnu-full.tar.gz";
      hash = "sha256-fVIIDhizrRctmkGk6jioT/CfOkjNfa/50IcsbYe6TKc=";
    };
  };

  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "honk: unsupported platform ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "honk-core";
  inherit version;

  src = fetchurl { inherit (source) url hash; };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  sourceRoot = ".";

  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 honk-core*/honk-core $out/bin/honk-core
    runHook postInstall
  '';

  meta = {
    description = "eBPF transparent proxy engine with a Clash-compatible and native API";
    homepage = "https://github.com/daeuniverse/honk";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    license = lib.licenses.gpl3Only;
    mainProgram = "honk-core";
    platforms = builtins.attrNames sources;
    broken = false;
  };
}
