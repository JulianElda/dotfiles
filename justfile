# Global commands, run from anywhere with `just -g`.

set shell := ["bash", "-euo", "pipefail", "-c"]

# List the recipes.
default:
    @just --global-justfile --list

# Fast-forward every repo in ~/workspace, in parallel. Repos without an upstream are skipped.
pull-workspace:
    #!/usr/bin/env bash
    set -euo pipefail
    pull() {
        name=$(basename "$1")
        git -C "$1" rev-parse -q --verify '@{u}' >/dev/null 2>&1 || { echo "skip  $name (no upstream)"; return 0; }
        if out=$(git -C "$1" pull 2>&1); then
            echo "ok    $name: $(tail -n1 <<<"$out")"
        else
            printf 'FAIL  %s\n%s\n' "$name" "$out"; return 1
        fi
    }
    export -f pull
    printf '%s\0' ~/workspace/*/.git | xargs -0 -P 8 -I{} bash -c 'pull "$(dirname "$1")"' _ {}

# Update the flake and claude-code, then rebuild NixOS.
update-nixos:
    @just --justfile ~/.config/nixos/justfile update
