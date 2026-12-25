---
name: omnistudio-review
description: Review OmniScript, Integration Procedure, Data Mapper (DataRaptor), dan FlexCard hasil retrieve/export terhadap standar Saasten. Pakai sebelum deploy komponen OmniStudio.
---

# Review OmniStudio

Runtime project (standard runtime atau managed package) biasanya tertulis di `docs/project-profile.md`. Jika file itu tidak
ada, tentukan dari bentuk filenya atau tanyakan.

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

1. Tentukan komponen yang direview, dengan urutan:
   - nama komponen atau file yang diberikan user
   - Standard runtime: file di `force-app/**/omni*` hasil retrieve
   - Managed package: datapack di `vlocity/` hasil `packExport`
   - jika folder project memakai git (`git rev-parse --is-inside-work-tree` berhasil), file OmniStudio di `git diff`
2. Cek setiap komponen terhadap checklist di bawah. Jika project punya `docs/omnistudio-standards.md`, baca juga. Bila
   berbeda, aturan project yang dipakai dan perbedaannya disebutkan.
3. Buat daftar dependency antar komponen (OmniScript → IP → Data Mapper / Apex) dalam tabel.
4. Laporkan dalam tabel: Severity (Critical/High/Medium/Low) | komponen | masalah | bukti | usulan. Arti severity sama
   dengan skill `apex-review`. Temuan yang belum pasti ditulis "perlu dicek" beserta cara memverifikasinya.
5. Jangan mengubah JSON atau metadata OmniStudio secara langsung. Usulkan perubahannya untuk dibuat di designer.

## Checklist

**Penamaan** (status di Saasten: Usulan; detail di `saasten-omnistudio-spec`)
- [ ] OmniScript: Type = domain, SubType = aksi, Language
- [ ] Integration Procedure `<Domain>_<Aksi>`; Data Mapper `DMExtract` / `DMLoad` / `DMTransform`; FlexCard `<Domain><Isi>Card`
- [ ] Element: prefix jenis + PascalCase, mis. `HTTP_GetProducts`, `DM_LoadProducts`

**Versi**
- [ ] Versi aktif benar; tidak ada dua versi aktif yang tidak sengaja

**Integration Procedure**
- [ ] Setiap HTTP/Remote Action punya penanganan error dan timeout
- [ ] Response dibentuk dengan Response Action, bukan mengembalikan seluruh data
- [ ] Endpoint lewat Named Credential, tanpa URL atau credential hardcode

**Data Mapper**
- [ ] Extract difilter dari input; tidak ada Extract tanpa filter
- [ ] Load punya upsert key yang jelas
- [ ] Field yang di-load sesuai FLS user yang menjalankan

**OmniScript dan FlexCard**
- [ ] Remote Action / IP yang dipanggil ada dan namanya cocok
- [ ] Logika dan integrasi di Integration Procedure, bukan di OmniScript
- [ ] Tidak ada data sensitif di Set Values, log, atau contoh data

**Dependency**
- [ ] Apex class (Remote Action / Open Interface), LWC kustom, Named Credential, dan Custom Label ikut dalam deploy
- [ ] Urutan deploy: Data Mapper, IP, OmniScript, FlexCard, lalu aktivasi
