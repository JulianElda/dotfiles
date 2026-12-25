# Vercel CLI: not in nixpkgs, so package the prebuilt binary Vercel publishes to
# npm. `just fetch-vercel` refreshes the manifest (version and hash).
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

let
  manifest = lib.importJSON ./vercel-manifest.json;
in
stdenv.mkDerivation {
  pname = "vercel";
  inherit (manifest) version;

  src = fetchurl {
    url = "https://registry.npmjs.org/@vercel/vc-native-linux-x64/-/vc-native-linux-x64-${manifest.version}.tgz";
    inherit (manifest) hash;
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];
  dontStrip = true; # the JS payload is embedded in the binary

  installPhase = ''
    runHook preInstall
    install -Dm755 bin/vercel $out/bin/vercel
    ln -s vercel $out/bin/vc
    runHook postInstall
  '';

  meta = {
    description = "Command-line interface for Vercel";
    homepage = "https://vercel.com/docs/cli";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "vercel";
  };
}
