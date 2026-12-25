---
name: apex-review
description: Review perubahan Apex, Trigger (TAF), dan LWC terhadap standar Saasten sebelum peer review dan deploy. Pakai saat developer minta self-review, review file tertentu, atau review kode lama.
---

# Review Apex / TAF / LWC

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
- Ruang lingkup: file yang dibuat/diubah di task ini (daftar file, `@file` / `@folder`, atau kode yang ditempel)
- Fokus review: Definition of Done lengkap, atau aspek tertentu (keamanan, limit, test)
- Boleh menjalankan test dan Code Analyzer di org dev atau tidak (lewati bila tidak ada akses project)

## Langkah

1. Kumpulkan file yang direview, dengan urutan:
   - file yang dilampirkan, ditempel, atau disebut user
   - daftar file yang dibuat/diubah di chat task ini
   - jika folder project memakai git (`git rev-parse --is-inside-work-tree` berhasil), `git status` dan `git diff`
   Jika daftar file masih tidak jelas, tanyakan.
2. Baca juga kode yang dipanggil atau memanggil file itu, supaya temuan tidak salah konteks.
3. Cek setiap file terhadap checklist di bawah. Jika project punya `docs/review-checklist.md` atau
   `docs/coding-standards.md`, baca juga. Bila berbeda, aturan project yang dipakai dan perbedaannya disebutkan.
4. Cari automation lain di objek yang sama (trigger, TA class lain, Flow) yang bisa bentrok.
5. Bila diizinkan, jalankan test class yang berubah dan Code Analyzer di org dev:
   - `sf apex run test --class-names <Kelas>Test --result-format human --code-coverage --target-org <dev-alias>`
   - `sf code-analyzer run --target force-app`
   Laporkan hasil asli, termasuk yang gagal. Jika tidak dijalankan, tulis "test belum dijalankan".
6. Laporkan temuan sesuai format di bawah.
7. Jangan mengubah kode kecuali diminta.

## Checklist

**Penamaan** (detail di `saasten-apex-standards` dan rule `metadata-naming`)
- [ ] Suffix variabel per tipe (`xxxID` untuk Id tunggal, `Dec`, `Blob`), Map `<value>By<key>Map`, Boolean `is`/`has`
- [ ] TA class `TA_[AT|VR|QR]_[ObjectAlias]_[Event]_[Function]`, Service `<Name>Service`, Controller `<Name>Controller`
- [ ] Nama Flow, LWC, Aura, Visualforce, dan Email Template sesuai pola

**Struktur**
- [ ] Property Assignment Style untuk semua sObject; tidak ada inline constructor
- [ ] TA class hanya orkestrasi, logic di Service, ada instruksi record metadata Trigger Action
- [ ] Interface TAF sesuai event: insert hanya menerima `triggerNew`, delete hanya `triggerOld`
- [ ] LWC/VF: business logic di Controller
- [ ] Service membandingkan nilai lama vs baru untuk event update (idempotent)

**Limit dan data**
- [ ] SOQL statis saja, tanpa `Database.query()`
- [ ] Tidak ada SOQL/DML di loop, termasuk di method yang dipanggil dari dalam loop
- [ ] Aman untuk 200 record
- [ ] Cek null dan empty sebelum DML dan akses field, termasuk hasil `Map.get()`

**Keamanan**
- [ ] `with sharing`, atau `without sharing` dengan alasan tertulis di ApexDoc
- [ ] Access mode sesuai `apiVersion`: di API 67 ke atas SOQL/DML default-nya user mode dan `WITH SECURITY_ENFORCED`
      tidak bisa dipakai
- [ ] Tidak ada ID, URL, credential, atau data klien hardcode

**LWC**
- [ ] State loading, kosong, dan error ditangani
- [ ] Teks UI lewat Custom Label; base component dipakai sebelum membuat sendiri
- [ ] Data di-refresh setelah simpan
- [ ] Jest test untuk render dan error state

**Test class**
- [ ] `<ClassName>Test` dengan skenario positif, negatif, dan bulk 200
- [ ] Setiap method punya assertion yang memeriksa hasil, bukan `Assert.isTrue(true)` atau hanya coverage
- [ ] Tanpa `SeeAllData=true`, tanpa ID hardcode, data memakai prefix test

**Lainnya**
- [ ] Komentar dan error message dalam Bahasa Inggris
- [ ] Tidak ada `TODO`, placeholder `{{...}}`, atau `System.debug` sisa

## Format laporan

| Severity | File:baris | Masalah | Bukti | Usulan |
| --- | --- | --- | --- | --- |

| Severity | Arti | Tindakan |
| --- | --- | --- |
| Critical | Kebocoran data, celah keamanan, kehilangan data, gagal di produksi | Blokir deploy |
| High | Bug fungsional, kena limit di volume nyata | Perbaiki sebelum deploy |
| Medium | Standar tidak dipenuhi, test kurang | Perbaiki atau buat tiket |
| Low | Gaya, penamaan kecil, saran | Opsional |

- Urutkan dari yang paling berat. Temuan yang belum pasti ditulis "perlu dicek" beserta cara memverifikasinya.
- Jika tidak ada temuan, katakan begitu. Jangan mencari-cari temuan kecil.
- Tutup dengan satu kalimat: siap untuk peer review, atau apa yang harus diperbaiki dulu.
