# Theming

Desktop theming is driven by [riso](https://github.com/eldios/riso), which
renders a theme into one file per consumer, and by the Omarchy shell tree that
`modules/aspects/desktop/_hyprland/omarchy-shell.nix` assembles from the
`omarchy-quattro` input. The rendered theme lives under
`~/.local/state/riso/current/theme/`; `~/.local/state/omarchy` is a symlink to
the same tree for the Omarchy shell, which hardcodes that location.

## How it works

`riso-apply [theme] [desktop]` runs `riso theme set` with two template
directories: `~/.config/riso/themed` for local templates and the `default/themed`
tree of the Omarchy package. Themes come from `~/.config/riso/themes`, installed
by hand, plus riso's compiled-in fallback `plain`, which is what a clean machine
gets. Home Manager runs `riso-apply` on every activation, so a rebuild re-renders
the current theme.

Each consumer reads its fragment from `current/theme/`:

- **alacritty** imports `alacritty.toml`, then `~/.config/riso/overrides/alacritty.toml`; live reload.
- **ghostty** reads `ghostty.conf` through `config-file` and reloads on SIGUSR2.
- **kitty** includes `kitty.conf` and reloads on SIGUSR1.
- **rio** uses `theme = "omarchy"`, a symlink from `~/.config/rio/themes/omarchy.toml` to `rio.toml`.
- **hyprlock** sources `hyprlock.conf` and shows `current/background`.
- **hyprland** loads `hyprland.lua` from the state tree, then applies the theme's `hyprland.conf` through `hyprlang_compat.lua`, then loads `~/.config/riso/overrides/hypr.lua` when it exists.
- **neovim** loads `neovim.lua` as a plugin spec through the `~/.config/nvim/lua/plugins/theme.lua` symlink, at its next start.
- **btop**, **DankMaterialShell** and **Noctalia** are pointed at `btop.theme`, `dms.json` and `noctalia.json` by activation hooks: a setting in `btop.conf` and in the DMS `settings.json`, a palette symlink for Noctalia.
- **Caelestia** gets `caelestia.json` copied to `~/.local/state/caelestia/scheme.json` by `omarchy-theme-set` on each theme set.

The alacritty override is a real file seeded once and never rewritten, so
edits survive both a theme switch and a rebuild. Fonts are set directly in
each module; they are not part of the theme.

## Switch theme

`SUPER + SHIFT + T` opens the theme picker (`riso-carousel`, a wrapper around
`riso theme set --gui`); `SUPER + SHIFT + B` does the same for backgrounds.
From a terminal:

```bash
omarchy-theme-set <theme-name>     # render, then notify every running consumer
riso theme list
```

`omarchy-theme-set` is this repo's stand-in for the upstream script
(`modules/aspects/desktop/_hyprland/hypr/omarchy-theme-set.sh`): it calls
`riso-apply`, sends SIGUSR2 to ghostty and SIGUSR1 to kitty, touches the
alacritty override so open windows re-read the chain, copies the Caelestia
scheme, makes a running Noctalia reload its palette, and hands the wallpaper to
DankMaterialShell, Caelestia or Noctalia when one of them is running. `riso` on
PATH is a wrapper that points the pickers at the same script, so
`riso theme set --gui` or `--tui` from a terminal applies fully as well.

## Desktop stacks

Every shell is installed and exactly one runs, so switching is a matter of
stopping processes, not rebuilding
(`modules/aspects/desktop/_hyprland/hypr/desktop-switch.sh`):

```bash
desktop-switch omarchy     # Omarchy 4, one Quickshell process
desktop-switch dms         # DankMaterialShell
desktop-switch caelestia   # Caelestia
desktop-switch noctalia    # Noctalia
desktop-switch retheme     # re-apply the theme to the running stack
desktop-switch current     # which one is running
desktop-switch list        # which ones are installed
```

The choice is written to `~/.local/state/desktop-stack`; the Hyprland
autostart reads it at login (`omarchy` when unset) and runs `retheme` once the
shell is up. A switch that cannot start its target falls back to the first
installed stack rather than leaving the screen bare.

Monitor layouts are per host, declared through `desktop.hyprland.monitors` in
the host's Home Manager fragment and emitted as Lua for the session.
