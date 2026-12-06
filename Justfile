# Routine commands for this repo. Run them in the dev shell (nix develop);
# prebuild also needs sops when FORGEJO_TOKEN is unset.

default:
    @just --list

# Report which custom-packaged versions are behind upstream (writes nothing)
outdated:
    ./scripts/update-versions.sh --check all

# Update one custom-packaged version (overlay pin and hashes, or a tack tag pin)
update pkg:
    nice -n 19 ./scripts/update-versions.sh {{pkg}}

# Update every custom version in sequence (stops at the first failure;
# hashes already written stay written)
update-all:
    nice -n 19 ./scripts/update-versions.sh all

# Evaluate every host toplevel: catches config errors before any switch
eval-all:
    for h in $(nix eval --json .#nixosConfigurations --apply builtins.attrNames | jq -r '.[]'); do \
      nice -n 19 nix eval ".#nixosConfigurations.$h.config.system.build.toplevel.drvPath" || exit 1; \
    done

# Start the nightly prebuild on Forgejo now and print the run URL
# (token from FORGEJO_TOKEN, else sops; see the script header)
prebuild ref="main":
    ./scripts/prebuild-dispatch.sh {{ref}}

# Format nix files with the flake formatter (alejandra reads stdin when
# given no path, so the tree is passed explicitly)
fmt:
    nix fmt -- --exclude ./.tack .

# Check formatting without writing anything
fmt-check:
    nix fmt -- --check --exclude ./.tack .

# Lint the repo scripts
lint:
    shellcheck scripts/*.sh

# Everything a change has to pass before it is landed
ci: fmt-check lint eval-all
