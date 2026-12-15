#!/usr/bin/env python3
"""Buat claude-rules/*.md (Claude Code) dari rules/*.mdc (Cursor).

Claude Code membaca .claude/rules/*.md dan hanya memakai field `paths` di frontmatter.
Jalankan setiap kali rules/*.mdc berubah:  python scripts/sync-claude-rules.py
"""
import pathlib, re

root = pathlib.Path(__file__).resolve().parent.parent
src, dst = root / "rules", root / "claude-rules"
dst.mkdir(exist_ok=True)
for f in sorted(src.glob("*.mdc")):
    text = f.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    front, body = (m.group(1), text[m.end():]) if m else ("", text)
    meta = dict(re.findall(r"^(\w+):\s*(.*)$", front, re.M))
    globs = [g.strip() for g in meta.get("globs", "").split(",") if g.strip()]
    always = meta.get("alwaysApply", "false").strip().lower() == "true"
    out = []
    if globs and not always:
        out += ["---", "paths:"] + [f'  - "{g}"' for g in globs] + ["---", ""]
    if meta.get("description"):
        out += [f"# {meta['description'].strip()}", ""]
    out.append(body.lstrip("\n"))
    (dst / (f.stem + ".md")).write_text("\n".join(out), encoding="utf-8")
    print("  +", f.stem + ".md")
