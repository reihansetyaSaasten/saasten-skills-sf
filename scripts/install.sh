#!/usr/bin/env bash
# Pasang skill Saasten ke Cursor.
#
# Pemakaian:
#   ./scripts/install.sh --user              # ke ~/.cursor/skills (berlaku di semua repo di laptop ini)
#   ./scripts/install.sh --project <path>    # ke <path>/.cursor/skills (satu repo, ikut di-commit untuk tim)
#
# Skill yang sudah ada dengan nama sama akan ditimpa versi terbaru dari repo ini.

set -euo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)/skills"

copy_to() {
    local dest="$1"
    mkdir -p "$dest"
    for dir in "$SRC"/*/; do
        local name
        name="$(basename "$dir")"
        rm -rf "${dest:?}/$name"
        cp -R "$dir" "$dest/$name"
        echo "  + $name -> $dest/$name"
    done
}

case "${1:-}" in
    --user)
        copy_to "$HOME/.cursor/skills"
        ;;
    --project)
        target="${2:?Pakai: --project <path ke repo>}"
        copy_to "$target/.cursor/skills"
        ;;
    *)
        echo "Pakai: $0 --user | --project <path>"
        exit 1
        ;;
esac

echo "Selesai. Restart Cursor, lalu cek Settings > Rules (bagian Agent Decides) atau ketik /<nama-skill> di chat."
