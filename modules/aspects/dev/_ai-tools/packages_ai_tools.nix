# AI coding assistant CLIs - all tools consolidated in one place.
{pkgs, ...}: {
  home.packages = with pkgs; [
    antigravity-cli # Google Antigravity CLI (local fixed-output package)
    claude-code # Anthropic (via claude-code-overlay flake)
    codex # OpenAI (via codex-cli-nix flake)
    crush # Charmbracelet (via llm-agents-nix/crush overlay)
    unstable.cursor-cli # Cursor agent CLI, binary cursor-agent (nixpkgs-unstable)
    fabric-ai # Fabric is an open-source AI CLI tool
    unstable.grok-build # xAI Grok Build CLI, binary grok (nixpkgs-unstable)
    gws # Google Workspace CLI (via gws-cli overlay)
    multica # Multica CLI and runtime daemon (via multica overlay)
    pi # Pi coding agent (via multica overlay, from llm-agents-nix)
    ollama # CPU build, used as a client (OLLAMA_HOST); no ROCm
  ];
}
# vim: set ts=2 sw=2 et ai list nu

