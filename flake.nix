{
  description = "Lele's NixOS fleet";

  # Every module under ./modules is a den module, auto-imported by
  # import-tree; plain NixOS and Home Manager modules live under `_` paths,
  # which import-tree skips. Hosts, users and features are declared there.
  # Inputs are pinned by tack in ./.tack (pins.toml, pins.lock.json).
  outputs = {self, ...} @ args: let
    # The resolver also returns its own internals and the pins that
    # all_follow synthesises (flake-parts among them, which den takes as a
    # switch to flake-parts mode); modules get the declared pins only.
    declared = (fromTOML (builtins.readFile ./.tack/pins.toml)).inputs;
    pins = builtins.intersectAttrs declared ((import ./.tack) {overrides = args.tackOverrides or {};});
    # Fetch pins are bare store paths, and nix.registry wants attribute sets.
    asInput = pin:
      if builtins.isAttrs pin
      then pin
      else {outPath = pin;};
    inputs = builtins.mapAttrs (_: asInput) pins // {inherit self;};
  in
    (inputs.nixpkgs.lib.evalModules {
      modules = [(inputs.import-tree ./modules)];
      specialArgs = {inherit inputs;};
    }).config.flake;
}
