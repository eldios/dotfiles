# Temporary fixes for packages broken in the pinned nixpkgs inputs. Each
# entry names the upstream fix it waits for; drop the entry once that fix is
# in the input the package comes from. Nothing here is meant to outlive a
# pin update or two.
#
# Desktop packages come from the `unstable` namespace (see
# unstable-packages.nix), so a fix for one of them goes inside that set.
_final: prev: {
  unstable =
    prev.unstable
    // prev.lib.optionalAttrs (prev.unstable.go.version == "1.27.4") rec {
      # Go 1.27.4 rejects Rust static libraries in #cgo LDFLAGS because of
      # their embedded LLVM bitcode sections (golang/go#83126), which breaks
      # the tantivy archive anytype-heart links. The sections are unused
      # without LTO, so they are stripped. The fix is due in Go 1.27.5
      # (golang/go#83136); drop once nixos-unstable carries it.
      anytype-heart = prev.unstable.anytype-heart.overrideAttrs (old: {
        preBuild =
          old.preBuild
          + ''
            chmod u+w deps/libs/*/libtantivy_go.a
            objcopy --remove-section=.llvmbc --remove-section=.llvmcmd deps/libs/*/libtantivy_go.a
          '';
      });
      anytype = prev.unstable.anytype.override {inherit anytype-heart;};
    };

  # terragrunt 1.2.1 and immich-go 0.32.0 build every Go package in their
  # repositories, so both install internal helpers, among them a `bin/cmd`
  # that collides in the home-manager profile. Only the root package is the
  # tool itself. Drop once nixpkgs sets subPackages for them.
  terragrunt = prev.terragrunt.overrideAttrs {subPackages = ["."];};
  immich-go = prev.immich-go.overrideAttrs {subPackages = ["."];};

  # syncthingtray 2.1.7 fails ConnectionTests::testConnection at build time
  # on nixos-26.11 (NixOS/nixpkgs#599673). Drop once nixpkgs builds it again.
  syncthingtray = prev.syncthingtray.overrideAttrs {doCheck = false;};

  # qtutilities 6.24.0 on nixos-26.11 fetches a GitHub commit diff under a
  # hash that no longer matches what GitHub serves, so syncthingtray cannot
  # build. release-26.11 already carries the right hash; the entry rewrites
  # only the stale one, so it stops applying once the channel has it and can
  # then be dropped.
  qt6Packages = prev.qt6Packages.overrideScope (_: qprev: {
    qtutilities = qprev.qtutilities.overrideAttrs (old: {
      patches =
        map (
          p:
            if (p.outputHash or null) == "sha256-w4fD73eiDZMy2iZtDykAAdI0GT4/9PptCxbiQPX5ZP4="
            then p.overrideAttrs {outputHash = "sha256-Sk1ecwlQ69jtEO1rU3oUD9qK2YQ/rPCKzpUg7iROrsk=";}
            else p
        )
        (old.patches or []);
    });
  });
}
# vim: set ts=2 sw=2 et ai list nu

