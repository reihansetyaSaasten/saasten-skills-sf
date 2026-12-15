---
name: omnistudio-review
description: Review OmniScript, Integration Procedure, Data Mapper (DataRaptor), dan FlexCard hasil retrieve/export terhadap standar Saasten. Pakai sebelum deploy komponen OmniStudio.
---

# Review OmniStudio

Runtime project ada di `docs/project-profile.md` (standard runtime atau managed package).

1. Tentukan file yang berubah:
   - Standard runtime: `git diff main...HEAD -- force-app/**/omni*`
   - Managed package: `git diff main...HEAD -- vlocity/`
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
