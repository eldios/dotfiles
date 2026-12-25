# Overlay: Multica (agent board and runtime daemon) and the Pi coding agent
#
# The upstream flake (github:numtide/llm-agents.nix) packages the multica CLI,
# the desktop app and pi, but no overlay. The CLI is pinned here to the latest
# upstream release, ahead of the flake's version.
#
# Bumped by scripts/update-versions.sh multica; the nightly prebuild runs it.
# Releases: https://github.com/multica-ai/multica/releases
{llm-agents-nix, ...}: final: _prev: let
  upstream = llm-agents-nix.packages.${final.stdenv.hostPlatform.system};
  version = "0.17.3";
in {
  multica = upstream.multica.overrideAttrs (old: {
    inherit version;
    src = final.fetchFromGitHub {
      # The version in the name gives every release its own store path, so a
      # stale hash fails instead of reusing the previous source.
      name = "multica-${version}-source";
      owner = "multica-ai";
      repo = "multica";
      tag = "v${version}";
      hash = "sha256-EOL2NhdnylD5NtEXl+ZAPMV1PZ2siVC7tWIs6SOUc74=";
    };
    vendorHash = "sha256-dj64LzLETzyhMkRACuWM4LOomHxx2FYpUJqnN10bGBU=";
  });
  # Built from the multica release above, so its pnpm dependencies follow it.
  multica-desktop = (upstream.multica-desktop.override {inherit (final) multica;}).overrideAttrs (old: {
    pnpmDeps = old.pnpmDeps.overrideAttrs {
      outputHash = "sha256-Nv0LDgf9xTww7VNJsVAO9DdM8/Eu6WfR8m++p9ywMK0=";
    };
    # The wrapper starts Electron on the bundle, so app.isPackaged is false and
    # the app would run in dev mode: localhost:8080, ignoring desktop.json.
    postInstall =
      (old.postInstall or "")
      + ''
        substituteInPlace $out/share/multica-desktop/out/main/index.js \
          --replace-fail 'var is = { dev: !electron.app.isPackaged };' 'var is = { dev: false };'
      '';
  });
  pi = upstream.pi;
}
# vim: set ts=2 sw=2 et ai list nu

