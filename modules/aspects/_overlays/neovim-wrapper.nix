# The neovim aspect wraps neovim-unwrapped from nixos-unstable with the
# wrapper of the stable channel, which rewrites the desktop entry under the
# name it has up to Neovim 0.12. Neovim 0.13 installs it as
# org.neovim.nvim.desktop, so the wrapper is pointed at that name for the
# versions that use it.
_final: prev: {
  wrapNeovimUnstable = unwrapped: args:
    (prev.wrapNeovimUnstable unwrapped args).overrideAttrs (old:
      prev.lib.optionalAttrs (prev.lib.versionAtLeast (prev.lib.getVersion unwrapped) "0.13") {
        postBuild =
          builtins.replaceStrings
          ["share/applications/nvim.desktop"]
          ["share/applications/org.neovim.nvim.desktop"]
          old.postBuild;
      });
}
# vim: set ts=2 sw=2 et ai list nu

