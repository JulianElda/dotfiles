# Sentry CLI v4 (`sentry`): nixpkgs only has the older `sentry-cli`, so package
# the prebuilt binary. `just fetch-sentry` refreshes the manifest.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

let
  manifest = lib.importJSON ./sentry-manifest.json;
in
stdenv.mkDerivation {
  pname = "sentry";
  inherit (manifest) version;

  src = fetchurl {
    url = "https://downloads.sentry-cdn.com/sentry-cli/${manifest.version}/sentry-linux-x64";
    inherit (manifest) sha256;
  };

  dontUnpack = true;
  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];
  dontStrip = true; # the JS payload is embedded in the binary

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/sentry
    runHook postInstall
  '';

  meta = {
    description = "Command-line interface for Sentry";
    homepage = "https://cli.sentry.dev";
    license = lib.licenses.fsl11Asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "sentry";
  };
}
