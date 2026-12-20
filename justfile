date := `date -u +"%Y-%m-%d %H:%M:%S%z"`
hostname := `hostname`

default:
    @just --list

push:
    #!/usr/bin/env bash
    set -euo pipefail
    git add .
    git commit -m "update from {{ hostname }}@{{ date }}" || true
    for remote in $(git remote); do
        echo "Pushing to ${remote}..."
        git push "${remote}" HEAD
    done

build-config HOSTNAME *FLAGS:
  @just build .#nixosConfigurations.{{ HOSTNAME }}.config.system.build.toplevel {{ FLAGS }}

build INPUT *FLAGS:
    #!/usr/bin/env bash
    set -euo pipefail
    nix build {{ INPUT }} --log-format internal-json {{ FLAGS }} |& nom --json
    if command -v attic >/dev/null 2>&1 && attic cache info public >/dev/null 2>&1; then
        echo "Pushing to attic cache..."
        attic push public ./result
    else
        echo "Skipping attic push (attic not configured or cache 'aurelia' not found)"
    fi

rebuild TYPE HOSTNAME *FLAGS:
    @just build {{ HOSTNAME }} {{ FLAGS }}
    nix run .#nixos-rebuild-ng -- {{ TYPE }} --flake .{{ HOSTNAME }} --sudo

switch *FLAGS:
    @just rebuild switch {{ hostname }} {{ FLAGS }}

boot *FLAGS:
    @just rebuild boot {{ hostname }} {{ FLAGS }}

update:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! git diff --quiet || ! git diff --cached --quiet; then
        echo "Git working tree is not clean, aborting." >&2
        exit 1
    fi
    nix flake update
    just push

remote-switch HOSTNAME SSH *FLAGS:
    @just remote-rebuild switch {{ HOSTNAME }} {{ SSH }} {{ FLAGS }}

remote-boot HOSTNAME SSH *FLAGS:
    @just remote-rebuild boot {{ HOSTNAME }} {{ SSH }} {{ FLAGS }}

remote-rebuild ACTION HOSTNAME SSH *FLAGS:
    nix run .#nixos-rebuild-ng -- {{ ACTION }} \
        --flake .#{{ HOSTNAME }} \
        --target-host {{ SSH }} \
        --build-host {{ SSH }} \
        --no-reexec {{ FLAGS }}

update-dependencies:
    nix flake update nixpkgs home-manager chaotic
    nix flake archive

lint:
    nix run .#lint -- {{ justfile_directory() }}

format:
    nix fmt {{ justfile_directory() }}

home-manager *FLAGS:
    #!/usr/bin/env bash
    set -euo pipefail
    os="$(uname -s)"
    arch="$(uname -m)"
    case "${os}-${arch}" in
        Darwin-arm64)  hm_config="shell-aarch64-darwin" ;;
        Linux-x86_64)  hm_config="shell-x86_64-linux" ;;
        *)
            echo "Unsupported platform: ${os}-${arch}" >&2
            exit 1
            ;;
    esac
    echo "Using homeConfigurations.${hm_config}"
    nix build ".#homeConfigurations.${hm_config}.activationPackage" --log-format internal-json {{ FLAGS }} |& nom --json
    if command -v attic >/dev/null 2>&1 && attic cache info public >/dev/null 2>&1; then
        echo "Pushing to attic cache..."
        attic push public ./result
    else
        echo "Skipping attic push (attic not configured or cache 'public' not found)"
    fi
    ./result/activate

check:
    nix flake check --no-build
