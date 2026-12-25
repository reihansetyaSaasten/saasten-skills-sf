# Saasten Skills

Kumpulan Agent Skills dan Rules Saasten untuk development Salesforce di **Cursor** dan **Claude Code**.
(Untuk Claude app, skill disimpan langsung di akun Claude, bukan dari repo ini.) Bagian dari dokumen **AI Governance and Playbook Developer**.

Versi: 0.9.0 (draft) · Pemilik: [isi, mis. CoE / Tech Lead Salesforce]

## Daftar skill

Urutan sesuai alur kerja, dari dokumen kebutuhan sampai siap peer review.

| Skill | Kapan dipakai |
| --- | --- |
| `saasten-fsd-analysis` | Menganalisis FSD/BRD: gap, pertanyaan ke BA, opsi solusi, dan pecahan task |
| `saasten-cursor-prompt` | Menyusun prompt task untuk Cursor / Claude Code (GOAL, ENVIRONMENT, CONSTRAINT, AC, OUTPUT) |
| `saasten-apex-standards` | Menulis atau mengubah Apex, TA class, dan test class sesuai standar Saasten |
| `saasten-taf` | Membuat TA class tipis + Service + test class + instruksi metadata Trigger Action |
| `saasten-lwc` | Membuat atau mengubah LWC, Controller, dan Jest test |
| `saasten-flow` | Mendesain dan mereview Flow |
| `saasten-omnistudio-spec` | Membuat spesifikasi OmniScript, Integration Procedure, Data Mapper, FlexCard |
| `saasten-debug` | Mencari akar masalah error atau debug log, lalu perbaikan minimal dan test regresi |
| `apex-review` | Review Apex/TAF/LWC: self-review sebelum peer review, atau review kode lama |
| `omnistudio-review` | Review komponen OmniStudio hasil retrieve/export sebelum deploy |

Bagian bertanda **(Usulan)** di dalam skill belum menjadi standar resmi Saasten dan perlu direview Tech Lead / CoE.

## Daftar rules

| Rule | Aktif saat |
| --- | --- |
| `apex-standards.mdc` | File `.cls` dan `.trigger` |
| `metadata-naming.mdc` | File Flow, LWC, Aura, Visualforce, Email Template, class |
| `lwc-standards.mdc` | File di folder `lwc/` |
| `omnistudio.mdc` | File OmniStudio dan `vlocity/` |

## Folder

| Folder | Untuk | Dipasang ke |
| --- | --- | --- |
| `skills/` | Cursor dan Claude Code (format `SKILL.md` sama) | `.cursor/skills/` atau `.claude/skills/` |
| `rules/*.mdc` | Cursor (`globs`) | `.cursor/rules/` |
| `claude-rules/*.md` | Claude Code (`paths`), dibuat dari `rules/` dengan `scripts/sync-claude-rules.py` | `.claude/rules/` |

Setiap kali `rules/*.mdc` diubah, jalankan `python scripts/sync-claude-rules.py` lalu commit keduanya.

## Pasang untuk Claude Code

Tempel prompt ini ke chat Claude Code (extension) di folder project:

```
Pasang skill dan rules Saasten dari GitHub ke project ini untuk Claude Code.

1. Clone https://github.com/reihansetyaSaasten/saasten-skills-sf ke folder di luar project ini:
   $HOME/.saasten-skills-sf (di Windows: $env:USERPROFILE\.saasten-skills-sf).
   Kalau folder itu sudah ada, jalankan git pull saja.
2. Salin setiap folder di skills/ ke .claude/skills/ di root project ini.
3. Salin setiap file di claude-rules/ ke .claude/rules/ di root project ini.
   Untuk langkah 2 dan 3: timpa yang namanya sama, jangan hapus skill atau rule lain yang sudah ada.
   Pengecualian: jika ada folder skill lama ta-trigger-scaffold, hapus karena sudah diganti saasten-taf.
4. Jangan mengubah file lain di project ini.
5. Tampilkan tabel yang terpasang: jenis (skill/rule), nama, description atau paths dari frontmatter,
   dan versi dari CHANGELOG.md.
6. Cek CLAUDE.md dan rule lain di .claude/rules/ yang bukan dari repo skill: laporkan yang bertentangan
   dengan rules Saasten. Jangan diubah, cukup laporkan.
7. Ingatkan saya: ketik / untuk melihat skill; jika belum muncul, jalankan /reload-skills.
```

Atau lewat script: `./scripts/install.sh --claude-project <path>` / `.\scripts\install.ps1 -ClaudeProject <path>`
(level user: `--claude-user` / `-ClaudeUser`).

## Pasang untuk Cursor lewat prompt (disarankan)

Tempel prompt ini ke chat Agent Cursor di folder project. Git hanya dipakai untuk mengambil repo skill ini,
jadi laptop harus sudah install Git dan login dengan akun yang punya akses ke repo ini.

```
Pasang skill dan rules Saasten dari GitHub ke project ini.

1. Clone https://github.com/reihansetyaSaasten/saasten-skills-sf ke folder di luar project ini:
   $HOME/.saasten-skills-sf (di Windows: $env:USERPROFILE\.saasten-skills-sf).
   Kalau folder itu sudah ada, jalankan git pull saja.
2. Salin setiap folder di skills/ ke .cursor/skills/ di root project ini.
3. Salin setiap file di rules/ ke .cursor/rules/ di root project ini.
   Untuk langkah 2 dan 3: timpa yang namanya sama, jangan hapus skill atau rule lain yang sudah ada.
   Pengecualian: jika ada folder skill lama ta-trigger-scaffold, hapus karena sudah diganti saasten-taf.
4. Jangan mengubah file lain di project ini.
5. Tampilkan tabel yang terpasang: jenis (skill/rule), nama, description dari frontmatter,
   dan versi dari CHANGELOG.md.
6. Cek rule lain di .cursor/rules/ yang bukan dari repo skill: laporkan yang bertentangan
   dengan rules Saasten. Jangan diubah, cukup laporkan.
7. Ingatkan saya untuk restart Cursor.
```

| Kebutuhan | Ubah di prompt |
| --- | --- |
| Claude Code | `.cursor/skills/` jadi `.claude/skills/`, `.cursor/rules/` jadi `CLAUDE.md`, restart Cursor jadi jalankan ulang Claude Code |
| Semua project di laptop | Tujuan salin jadi `$HOME/.cursor/skills/` |
| Sebagian skill saja | Langkah 2: "Salin hanya folder berikut dari skills/: ..." |
| Skill saja, tanpa rules | Hapus langkah 3 |
| Update skill | Jalankan prompt yang sama (langkah 1 otomatis git pull) |

## Pasang manual dengan script

Clone dulu repo ini (sekali saja):

```bash
git clone https://github.com/reihansetyaSaasten/saasten-skills-sf.git ~/saasten-skills-sf
```

### Untuk semua project di laptop kamu

```bash
~/saasten-skills-sf/scripts/install.sh --user
```

Windows:

```powershell
~\saasten-skills-sf\scripts\install.ps1 -User
```

Skill disalin ke `~/.cursor/skills/` dan berlaku di semua project yang dibuka di Cursor.

### Untuk satu project

```bash
~/saasten-skills-sf/scripts/install.sh --project /path/ke/project
```

Skill disalin ke `.cursor/skills/` di folder project. Setiap developer di project menjalankan install yang sama.
Pilih salah satu (user atau project) agar skill tidak muncul dobel.

## Update

```bash
cd ~/saasten-skills-sf && git pull && ./scripts/install.sh --user
```

## Cek di Cursor

1. Restart Cursor.
2. Buka Customize > Skills. Skill muncul di bagian Agent Decides.
3. Tes di chat Agent, misalnya `/saasten-cursor-prompt buatkan prompt untuk DEV-27`.

Catatan: jika ada rules Cursor yang bertentangan dengan skill, rules yang menang. Bersihkan rules lama
yang konflik (mis. larangan assertion di test) sebelum mengetes.

## Kontribusi

1. Buat branch `skill/<nama>`.
2. Satu skill = satu folder berisi `SKILL.md`. Nama folder sama dengan `name` di frontmatter
   (huruf kecil, angka, tanda hubung).
3. Jangan memasukkan data klien, credential, atau nama pelanggan.
4. Buka PR; Tech Lead / CoE mereview. Catat perubahan di `CHANGELOG.md`.
