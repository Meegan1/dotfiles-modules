{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs,
  makeWrapper,
}:

# Companion server for simple-bar (see the ubersicht aspect): accepts refresh
# requests on http://127.0.0.1:7776/<realm>/<kind>/<action> and pushes them to
# the widget's websockets on ws://127.0.0.1:7777. Ports come from the
# config.js in the source tree (http 7776 / ws 7777), matching the
# serverSocketPort in .simplebarrc.
buildNpmPackage {
  pname = "simple-bar-server";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "Jean-Tinland";
    repo = "simple-bar-server";
    rev = "bb3fd3978d04791ae8c3ae4a11f9b97d3b512eea";
    hash = "sha256-9E2j3iyAlISHwR39jt0B6fhwA2M3/t+Hkf15w6gjwxg=";
  };

  npmDepsHash = "sha256-JKUiOqAAoE/TJriErvaaT03uKtX8t1gFh+JzG4GcriI=";

  # package.json only has dev/start scripts
  dontNpmBuild = true;

  # package.json has no "bin" entry, so wrap the entrypoint ourselves
  postInstall = ''
    makeWrapper ${lib.getExe nodejs} $out/bin/simple-bar-server \
      --add-flags "$out/lib/node_modules/simple-bar-server/index.js"
  '';

  meta.mainProgram = "simple-bar-server";
}
