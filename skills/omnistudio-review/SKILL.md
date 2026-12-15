---
name: omnistudio-review
description: Review OmniScript, Integration Procedure, Data Mapper (DataRaptor), dan FlexCard hasil retrieve/export terhadap standar Saasten. Pakai sebelum deploy komponen OmniStudio.
---

# Review OmniStudio

Runtime project ada di `docs/project-profile.md` (standard runtime atau managed package).

## 0. Klarifikasi dulu (wajib)

Sebelum mengerjakan, cek input wajib di bawah. Jika ada yang belum jelas dan menentukan hasil, ajukan **semua
pertanyaan sekaligus dalam satu tabel**, lalu tunggu jawaban user. Jangan bertanya bertahap.

| # | Pertanyaan | Opsi | Rekomendasi |
| --- | --- | --- | --- |

- Maksimal 5 pertanyaan. Selalu beri opsi dan rekomendasi supaya user cukup menjawab nomor atau opsi.
- Hal kecil tidak ditanyakan: tulis sebagai asumsi di awal jawaban, lalu lanjut.
- Setelah dijawab, ringkas pemahaman dalam 2-3 baris (tujuan, ruang lingkup, asumsi), lalu mulai.
- Jangan menanyakan ulang hal yang sudah dijawab atau sudah ada di konteks (file, rules, project profile).
- Jika semua input wajib sudah jelas, lewati tabel dan langsung tulis ringkasan pemahaman.

**Input wajib skill ini:**
- Runtime: standard runtime atau managed package
- Komponen yang direview (nama komponen, atau file hasil retrieve yang dilampirkan)
- Target org deploy berikutnya (SIT/UAT) untuk mengecek dependency

## Langkah

1. Tentukan komponen yang direview dari nama yang diberikan user atau file yang dilampirkan:
   - Standard runtime: file di `force-app/**/omni*` hasil retrieve
   - Managed package: datapack di `vlocity/` hasil `packExport`
   Project belum memakai git, jadi jangan menjalankan `git diff`.
2. Untuk setiap komponen, cek terhadap `docs/omnistudio-standards.md`:
   - penamaan Type/SubType/Language, nama IP dan Data Mapper sesuai pola
   - versi aktif yang benar dan tidak ada dua versi aktif yang tidak sengaja
   - Integration Procedure: setiap HTTP/Remote Action punya penanganan error dan timeout;
     response dibentuk dengan Response Action, bukan mengembalikan seluruh data
   - Data Mapper: filter memakai input, tidak ada Extract tanpa filter; field yang di-load
     sesuai FLS user yang menjalankan
   - OmniScript: Remote Action / IP yang dipanggil ada dan namanya cocok; tidak ada data sensitif
     di Set Values atau di log
   - Dependency: Apex class (Remote Action / Open Interface) dan LWC kustom ikut dalam deploy
3. Buat daftar dependency antar komponen (OmniScript → IP → Data Mapper / Apex) dalam tabel.
4. Laporkan dalam tabel: Severity | komponen | masalah | usulan.
5. Jangan mengubah JSON atau metadata OmniStudio secara langsung. Usulkan perubahannya untuk dibuat di designer.
