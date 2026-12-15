# Changelog

## 0.2.2 · 2026-12-15
- SOQL statis saja; `Database.query()` dan dynamic SOQL tidak dipakai

## 0.2.1 · 2026-12-15
- Inline constructor tidak dipakai sama sekali; semua sObject memakai Property Assignment Style

## 0.2.0 · 2026-12-15
- Standar Apex diselaraskan dengan rules tim: suffix `Id`/`Dec`/`Blob`, pola Map `<value>By<key>Map`,
  inline constructor terbatas, SOQL statis, null/empty check, komentar Bahasa Inggris
- Trigger Action: nama `TA_[AT|VR|QR]_[ObjectAlias]_[Event]_[Function]`, TA tipis dan logic di Service
- `ta-trigger-scaffold`: template baru TA + Service + ServiceTest
- `apex-review`, `saasten-cursor-prompt`, `saasten-omnistudio-spec` disesuaikan

## 0.1.3 · 2026-12-15
- README: URL repo resmi dan prompt install otomatis untuk Cursor / Claude Code

## 0.1.2 · 2026-12-15
- Target hanya Cursor: `--user` ke `~/.cursor/skills/`, `--project` ke `<repo>/.cursor/skills/`

## 0.1.1 · 2026-12-15
- `--project` hanya menyalin ke `.claude/skills/` (dibaca Cursor dan Claude Code), tidak lagi ke `.cursor/skills/` agar skill tidak muncul dobel

## 0.1.0 · 2026-12-15
- Rilis awal: saasten-apex-standards, saasten-cursor-prompt, saasten-omnistudio-spec,
  apex-review, omnistudio-review, ta-trigger-scaffold
- Script install untuk macOS/Linux (`install.sh`) dan Windows (`install.ps1`)
