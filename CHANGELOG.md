# Changelog

## 0.9.0 · 2026-12-25
Penamaan dan pola Trigger Action Framework tidak berubah.
- Skill baru: `saasten-fsd-analysis`, `saasten-flow`, `saasten-lwc`, `saasten-debug`. Bagian yang belum diatur standar
  Saasten ditandai (Usulan)
- `ta-trigger-scaffold` diganti nama menjadi `saasten-taf`. Hapus folder `ta-trigger-scaffold` lama di project atau
  laptop setelah update supaya skill tidak muncul dobel
- `saasten-taf`: template dipisah per event (insert, update, delete) karena interface TAF berbeda; sebelumnya
  hanya cocok untuk update. Template test sekarang punya assertion. Tambah tabel event dan placeholder
- `saasten-apex-standards` dan rule `apex-standards`: tambah access mode per versi API (API 67 default user mode,
  `WITH SECURITY_ENFORCED` tidak bisa dipakai); skill memuat tabel penamaan metadata
- Review kode digabung ke `apex-review`; mode Review di `saasten-apex-standards` dihapus
- `apex-review` dan `omnistudio-review`: checklist ada di dalam skill, file `docs/` project dibaca bila ada, `git diff`
  dipakai bila project memakai git
- `saasten-cursor-prompt`: tawaran langsung membuat rencana di chat yang sama; varian task merujuk ke skill terkait
- Rule `lwc-standards` dan `omnistudio`: rujukan `docs/` hanya bila file ada
- `scripts/install.sh` sekarang bisa langsung dijalankan di macOS/Linux (sebelumnya "Permission denied")

## 0.8.1 · 2026-12-21
- `saasten-cursor-prompt`: tidak lagi menanyakan atau menyebut "perbandingan Manual vs AI" di klarifikasi

## 0.8.0 · 2026-12-16
- Penamaan diselaraskan dengan dokumen Saasten Salesforce Naming Conventions (Edition 2025):
  - Variabel Id tunggal `xxxID` (collection tetap `ownerIdSet`, `accountByIdMap`)
  - Alias Opportunity `Opp` (contoh `TA_AT_Opp_BU_SyncCloseDate`)
  - Visualforce `<Name>Page`
  - Batch `Batch_<Name>`, Schedulable `Schedule_<Name>`, Queueable `Queue_<Name>`
  - Integrasi `REST_<Name>_Callout` / `REST_<Name>_CallIn` (SOAP: `SOAP_`)
  - Flow: tambah Screen `<Object>_SCR_<Function>` dan Autolaunched `AL_<Function>`
- Tetap standar tim: Boolean prefix `is`/`has`, Email Template `ET_[Object]_[Action]`, `lwc_` / `aura_`

## 0.7.1 · 2026-12-15
- `saasten-cursor-prompt`: pertanyaan "perbandingan Manual vs AI" dihapus (aturan tanpa solusi hanya berlaku bila user menyebut assessment); org kerja dicek sendiri lewat `sf config get target-org` dan TAF dideteksi dari kode, tidak ditanyakan; jenis task mengikuti 11 jenis katalog C5; acceptance criteria diusulkan otomatis bila belum ada

## 0.7.0 · 2026-12-15
- Dukungan Claude Code: folder `claude-rules/` (rules dengan `paths`), `scripts/sync-claude-rules.py`, opsi install `--claude-project` / `--claude-user` (`-ClaudeProject` / `-ClaudeUser`), prompt install Claude Code di README

## 0.6.1 · 2026-12-15
- Perbaikan varian Controller/LWC: logic bisnis LWC/VF di Controller, tidak dipecah ke Service (sesuai rule `lwc-standards`)

## 0.6.0 · 2026-12-15
- `saasten-cursor-prompt`: varian per jenis task (11 jenis) dengan pertanyaan klarifikasi dan isi khusus, sama dengan katalog C5

## 0.5.0 · 2026-12-15
- Project belum memakai git: `apex-review` dan `omnistudio-review` mereview file yang dilampirkan / daftar file task, tanpa `git diff`
- Prompt install tidak lagi meminta commit folder `.cursor/`

## 0.4.1 · 2026-12-15
- Rujukan dokumen diganti menjadi "AI Governance and Playbook Developer"

## 0.4.0 · 2026-12-15
- Semua skill punya langkah 0 "Klarifikasi dulu": input wajib per skill, semua pertanyaan dalam satu tabel
  (opsi + rekomendasi), tunggu jawaban, lalu ringkas pemahaman sebelum mulai

## 0.3.0 · 2026-12-15
- Tambah folder `rules/`: apex-standards, metadata-naming, lwc-standards, omnistudio
- Script install dan prompt install ikut memasang rules ke `.cursor/rules/` (mode project)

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
