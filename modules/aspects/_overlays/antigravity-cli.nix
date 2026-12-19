final: _prev: let
  # Google Antigravity CLI (prebuilt, unfree), bumped by
  # scripts/update-versions.sh antigravity.
  # Releases: https://github.com/google-antigravity/antigravity-cli/releases
  version = "1.6.1";
  baseUrl = "https://github.com/google-antigravity/antigravity-cli/releases/download/${version}";
  sources = {
    x86_64-linux = {
      url = "${baseUrl}/agy_cli_linux_x64.tar.gz";
      hash = "sha256-dz1+a9zUjV1SLgn/oQC1bTJHqV1XD0Gtcv5M5N0vljs=";
    };
    aarch64-linux = {
      url = "${baseUrl}/agy_cli_linux_arm64.tar.gz";
      hash = "sha256-ylB1redWA1wRHE56lDh+KKpR0H4uun883r1EoBrolao=";
    };
  };
  source =
    sources.${final.stdenv.hostPlatform.system}
      or (throw "antigravity-cli is not packaged for ${final.stdenv.hostPlatform.system}");
in {
  antigravity-cli = final.stdenvNoCC.mkDerivation {
    pname = "antigravity-cli";
    inherit version;

    src = final.fetchurl {
      # The version in the name gives every release its own store path, so a
      # stale hash fails instead of reusing the previous tarball.
      name = "antigravity-cli-${version}.tar.gz";
      inherit (source) url hash;
    };

    nativeBuildInputs = [
      final.autoPatchelfHook
    ];

    buildInputs = [
      final.glibc
    ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall
      install -Dm755 antigravity $out/bin/agy
      runHook postInstall
    '';

    meta = {
      description = "Google Antigravity CLI";
      homepage = "https://github.com/google-antigravity/antigravity-cli";
      license = final.lib.licenses.unfree;
      mainProgram = "agy";
      platforms = builtins.attrNames sources;
    };
  };
}
