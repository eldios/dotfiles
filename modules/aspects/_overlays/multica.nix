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
  version = "0.19.1";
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
      hash = "sha256-VBSZIr82qASfmbQglDLx7/pkY2R8E0GQwDwE5MgpCYk=";
    };
    vendorHash = "sha256-aVfJq9P4a/RB9dYwT9Wrtc9I1lcDWy+FzjDoa+q7OPg=";
  });
  # Built from the multica release above, so its pnpm dependencies follow it.
  multica-desktop = (upstream.multica-desktop.override {inherit (final) multica;}).overrideAttrs (old: {
    pnpmDeps = old.pnpmDeps.overrideAttrs {
      outputHash = "sha256-uLPPBs1kzjX6jgtRrsGxIqBu9WJ9KS50+cpcBoVr8P4=";
    };
    # Replaces the upstream postPatch, which matches one exact plugin list:
    # main-process deps are bundled, no node_modules at runtime.
    #
    # The wrapper starts Electron on the bundle, so app.isPackaged is false and
    # the app would run in dev mode: the "Multica Canary" profile (index.ts)
    # and localhost:8080, ignoring desktop.json (`is.dev`, in postInstall).
    postPatch = ''
      sed -i '/^  main: {/,/^  },/s/externalizeDepsPlugin([^)]*),\?//' \
        apps/desktop/electron.vite.config.ts
      substituteInPlace apps/desktop/electron.vite.config.ts \
        --replace-fail '  main: {' '  main: { build: { externalizeDeps: false },'
      substituteInPlace apps/desktop/src/main/index.ts \
        --replace-fail 'if (!app.isPackaged) {' 'if (false) {'
    '';
    postInstall =
      (old.postInstall or "")
      + ''
        substituteInPlace $out/share/multica-desktop/out/main/main-app-*.js \
          --replace-fail 'var is = { dev: !electron.app.isPackaged };' 'var is = { dev: false };'

        # Started on a bare script, the app has no version and the updater
        # throws at startup; Electron reads it from a package.json.
        echo '{"name":"multica-desktop","productName":"Multica","version":"${version}","main":"out/main/index.js"}' \
          > $out/share/multica-desktop/package.json
        substituteInPlace $out/bin/multica-desktop \
          --replace-fail share/multica-desktop/out/main/index.js share/multica-desktop
      '';
  });
  pi = upstream.pi;
}
# vim: set ts=2 sw=2 et ai list nu

