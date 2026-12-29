# GitButler as one package. The Tauri GUI binary is multi-call (`builtin-but`),
# so it also acts as the `but` CLI/TUI when invoked by that name. This adds the
# `but` and `gitbutler` symlinks to it - upstream's Linux .deb does the same
# `but -> gitbutler-tauri` symlink; nixpkgs ships only `gitbutler-tauri`.
# Bumped by scripts/update-versions.sh gitbutler.
# Upstream tags: https://github.com/gitbutlerapp/gitbutler/tags
final: _prev: let
  version = "0.23.8";
  src = final.unstable.fetchFromGitHub {
    # The version in the name gives every release its own store path, so a
    # stale hash fails instead of reusing the previous source.
    name = "gitbutler-${version}-source";
    owner = "gitbutlerapp";
    repo = "gitbutler";
    tag = "release/${version}";
    hash = "sha256-PeoI6FGNqvFTC5b3pklzNG9gvl+hp9lYPfVeeIXrD5U=";
  };
  cargoDeps = final.unstable.rustPlatform.fetchCargoVendor {
    inherit src;
    name = "gitbutler-${version}-vendor";
    hash = "sha256-OcehwfEaYKnFPvSW/WN4BCBsWjdeYw79BG1rEaKEeqI=";
  };

  # apps/web only accepts Node 24.x and pnpm enforces it against the Node it
  # runs on, so both the build and pnpm leave the nixpkgs default.
  nodejs = final.unstable.nodejs_24;
  base = final.unstable.gitbutler.override {
    inherit nodejs;
    pnpm_10 = final.unstable.pnpm_10.override {nodejs-slim = final.unstable.nodejs-slim_24;};
    # turbo 2.11.14 does not compile with the unstable Rust, which dropped box
    # patterns; the stable channel builds the same version. Drop this line once
    # NixOS/nixpkgs#607394 is in nixos-unstable.
    inherit (final) turbo;
  };
in {
  gitbutler = base.overrideAttrs (_finalAttrs: prev: {
    inherit version src cargoDeps;

    # prev.pnpmDeps already tracks the new src/version via finalAttrs;
    # only its fixed-output hash needs refreshing.
    pnpmDeps = prev.pnpmDeps.overrideAttrs {
      outputHash = "sha256-MMZDDjcT8D04jxXhQ7HsI7sQor7vhp4FuJBZ6MRBAs0=";
    };

    # The `but` integration tests build git fixtures by running scripts at
    # check time; the Nix sandbox has no git for that.
    doCheck = false;

    # 0.22.0 enables git2's unstable_sha256 feature: libgit2-sys then probes
    # for a system libgit2-experimental (GIT_EXPERIMENTAL_SHA256), which
    # nixpkgs does not ship. Build the vendored, sha256-enabled libgit2
    # instead of forcing the system one.
    # OpenSSL stays the system one: with cargoSetupHook's defaults off
    # (below) openssl-sys would otherwise build its vendored copy, which
    # needs perl.
    env =
      prev.env
      // {
        LIBGIT2_NO_VENDOR = 0;
        OPENSSL_NO_VENDOR = 1;
      };

    # cargoSetupHook otherwise exports LIBGIT2_NO_VENDOR=1 and
    # AWS_LC_SYS_USE_SYSTEM=1 at preConfigure, over the values in `env`;
    # nixpkgs ships neither libgit2-experimental nor a system aws-lc for the
    # aws-lc-sys crate.
    dontCargoUseSystemLibs = true;

    # Release builds ship only the askpass helper and enable `builtin-but`
    # (scripts/release.sh upstream); the updater stays off under Nix.
    postPatch = ''
      tauriConfRelease="crates/gitbutler-tauri/tauri.conf.release.json"
      jq '.
          | (.version = "${version}")
          | (.bundle.createUpdaterArtifacts = false)
          | (.bundle.externalBin = ["gitbutler-git-askpass"])
        ' "$tauriConfRelease" | sponge "$tauriConfRelease"

      substituteInPlace apps/desktop/src/lib/backend/tauri.ts \
        --replace-fail 'checkUpdate = tauriCheck;' 'checkUpdate = () => null;'
    '';

    # From 0.23.0 package.json declares devEngines.runtime, so pnpm installs
    # the upstream Node tarball and node_modules/.bin/node runs it; that
    # generic dynamic binary has no loader on NixOS. Point it at the nixpkgs
    # Node already in nativeBuildInputs, before nixpkgs' preBuild runs turbo.
    preBuild =
      ''
        for n in node_modules/.pnpm/node@runtime+*/node_modules/node/bin/node; do
          if [[ -e $n ]]; then
            ln -sf ${nodejs}/bin/node "$n"
          fi
        done
      ''
      + (prev.preBuild or "");

    # `builtin-but` makes the one binary act as `but` when invoked by that name.
    tauriBuildFlags =
      prev.tauriBuildFlags
      ++ [
        "--features"
        "builtin-but,packaged-but-distribution"
      ];

    # `but` = CLI/TUI (with `but tui` / `but gui` subcommands); `gitbutler` = GUI.
    # Both symlink the one multi-call binary, like upstream's .deb `but` symlink.
    postInstall =
      (prev.postInstall or "")
      + ''
        ln -sf gitbutler-tauri $out/bin/but
        ln -sf gitbutler-tauri $out/bin/gitbutler
      '';
  });
}
# vim: set ts=2 sw=2 et ai list nu

