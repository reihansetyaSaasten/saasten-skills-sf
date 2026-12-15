# Saasten Skills

Kumpulan Agent Skills Saasten untuk development Salesforce di **Cursor**.
(Untuk Claude app, skill disimpan langsung di akun Claude, bukan dari repo ini.) Bagian dari dokumen **AI Governance & Playbook: Salesforce Development**.

Versi: 0.1.3 (draft) · Pemilik: [isi, mis. CoE / Tech Lead Salesforce]

## Daftar skill

| Skill | Kapan dipakai |
| --- | --- |
| `saasten-apex-standards` | Menulis atau mereview Apex, TA class, test class sesuai standar Saasten |
| `saasten-cursor-prompt` | Menyusun prompt task untuk Cursor / Claude Code (GOAL, ENVIRONMENT, CONSTRAINT, AC, OUTPUT) |
| `saasten-omnistudio-spec` | Membuat spesifikasi OmniScript, Integration Procedure, Data Mapper, FlexCard |
| `apex-review` | Self-review perubahan Apex/TAF/LWC di branch sebelum PR |
| `omnistudio-review` | Review komponen OmniStudio hasil retrieve/export sebelum deploy |
| `ta-trigger-scaffold` | Membuat kerangka TA class + test + registrasi custom metadata TAF |

## Pasang otomatis lewat prompt (disarankan)

Tempel prompt ini ke chat Agent Cursor di repo project. Laptop harus sudah login git dengan akun
yang punya akses ke repo ini.

```
Pasang skill Saasten dari GitHub ke repo ini.

1. Clone https://github.com/reihansetyaSaasten/saasten-skills-sf ke folder di luar repo ini:
   $HOME/.saasten-skills-sf. Kalau folder itu sudah ada, jalankan git pull saja.
2. Salin setiap folder di skills/ ke .cursor/skills/ di root repo ini.
   Timpa folder dengan nama yang sama, jangan hapus skill lain yang sudah ada.
3. Jangan mengubah file lain di repo ini.
4. Tampilkan tabel skill yang terpasang: nama, description (dari frontmatter SKILL.md),
   dan versi dari CHANGELOG.md.
5. Cek .cursor/rules/: laporkan rule yang bertentangan dengan skill
   (contoh: larangan assertion di test). Jangan diubah, cukup laporkan.
6. Ingatkan saya untuk restart Cursor dan commit folder .cursor/skills/.
```

| Kebutuhan | Ubah di prompt |
| --- | --- |
| Claude Code | `.cursor/skills/` jadi `.claude/skills/`, `.cursor/rules/` jadi `CLAUDE.md`, restart Cursor jadi jalankan ulang Claude Code |
| Semua repo di laptop | Tujuan salin jadi `$HOME/.cursor/skills/`, hapus langkah commit |
| Sebagian skill saja | Langkah 2: "Salin hanya folder berikut dari skills/: ..." |
| Update skill | Jalankan prompt yang sama (langkah 1 otomatis git pull) |

## Pasang manual dengan script

Clone dulu repo ini (sekali saja):

```bash
git clone https://github.com/reihansetyaSaasten/saasten-skills-sf.git ~/saasten-skills-sf
```

### Untuk semua repo di laptop kamu

```bash
~/saasten-skills-sf/scripts/install.sh --user
```

Windows:

```powershell
~\saasten-skills-sf\scripts\install.ps1 -User
```

Skill disalin ke `~/.cursor/skills/` dan berlaku di semua repo yang dibuka di Cursor.

### Untuk satu repo project (dibagi ke tim lewat commit)

```bash
~/saasten-skills-sf/scripts/install.sh --project /path/ke/repo-project
```

Skill disalin ke `.cursor/skills/` di repo project. Commit hasilnya supaya semua developer di project dapat.
Pilih salah satu (user atau project) agar skill tidak muncul dobel.

## Update

```bash
cd ~/saasten-skills-sf && git pull && ./scripts/install.sh --user
```

## Cek di Cursor

1. Restart Cursor.
2. Buka Settings > Rules. Skill muncul di bagian Agent Decides.
3. Tes di chat Agent, misalnya `/saasten-cursor-prompt buatkan prompt untuk DEV-27`.

Catatan: jika ada rules Cursor yang bertentangan dengan skill, rules yang menang. Bersihkan rules lama
yang konflik (mis. larangan assertion di test) sebelum mengetes.

## Kontribusi

1. Buat branch `skill/<nama>`.
2. Satu skill = satu folder berisi `SKILL.md`. Nama folder sama dengan `name` di frontmatter
   (huruf kecil, angka, tanda hubung).
3. Jangan memasukkan data klien, credential, atau nama pelanggan.
4. Buka PR; Tech Lead / CoE mereview. Catat perubahan di `CHANGELOG.md`.
