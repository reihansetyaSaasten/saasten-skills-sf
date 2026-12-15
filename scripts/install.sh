#!/usr/bin/env bash
# Pasang skill dan rules Saasten ke Cursor atau Claude Code.
#
# Pemakaian:
#   ./scripts/install.sh --user                     # Cursor: ~/.cursor/skills (semua project di laptop ini)
#   ./scripts/install.sh --project <path>           # Cursor: <path>/.cursor/skills + <path>/.cursor/rules
#   ./scripts/install.sh --claude-user              # Claude Code: ~/.claude/skills
#   ./scripts/install.sh --claude-project <path>    # Claude Code: <path>/.claude/skills + <path>/.claude/rules
#
# Skill yang sudah ada dengan nama sama akan ditimpa versi terbaru dari repo ini.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/skills"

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
        echo "Catatan: rules project tidak dipasang di level user. Pakai --project untuk memasang rules ke repo."
        ;;
    --project)
        target="${2:?Pakai: --project <path ke repo>}"
        copy_to "$target/.cursor/skills"
        mkdir -p "$target/.cursor/rules"
        for f in "$ROOT"/rules/*.mdc; do
            cp "$f" "$target/.cursor/rules/"
            echo "  + $(basename "$f") -> $target/.cursor/rules/"
        done
        ;;
    --claude-user)
        copy_to "$HOME/.claude/skills"
        echo "Catatan: rules project tidak dipasang di level user. Pakai --claude-project untuk memasang rules."
        echo "Selesai. Di Claude Code ketik / untuk melihat skill; jika belum muncul jalankan /reload-skills."
        exit 0
        ;;
    --claude-project)
        target="${2:?Pakai: --claude-project <path ke project>}"
        copy_to "$target/.claude/skills"
        mkdir -p "$target/.claude/rules"
        for f in "$ROOT"/claude-rules/*.md; do
            cp "$f" "$target/.claude/rules/"
            echo "  + $(basename "$f") -> $target/.claude/rules/"
        done
        echo "Selesai. Di Claude Code ketik / untuk melihat skill; jika belum muncul jalankan /reload-skills."
        exit 0
        ;;
    *)
        echo "Pakai: $0 --user | --project <path> | --claude-user | --claude-project <path>"
        exit 1
        ;;
esac

echo "Selesai. Restart Cursor, lalu cek Customize > Rules dan Customize > Skills, atau ketik /<nama-skill> di chat."
