---
name: apex-review
description: Review perubahan Apex, Trigger (TAF), dan LWC terhadap standar Saasten sebelum peer review dan deploy. Pakai saat developer minta self-review atau review file tertentu.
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
- Ruang lingkup: file yang dibuat/diubah di task ini (daftar file atau `@file` / `@folder`)
- Fokus review: Definition of Done lengkap, atau aspek tertentu (keamanan, limit, test)
- Boleh menjalankan test dan Code Analyzer di org dev atau tidak

## Langkah

1. Kumpulkan file yang direview: dari `@file`/`@folder` yang dilampirkan, atau dari daftar file yang dibuat/diubah
   di chat task ini. Project belum memakai git, jadi jangan menjalankan `git diff`. Jika daftar file tidak jelas, tanyakan.
2. Cek setiap file terhadap `docs/review-checklist.md` dan `docs/coding-standards.md`, terutama:
   - suffix nama variabel per tipe (`xxxID` untuk Id tunggal, `Dec`, `Blob`), pola Map `<value>By<key>Map`, boolean `is`/`has`
   - Property Assignment Style untuk sObject
   - TA class `TA_[AT|VR|QR]_[ObjectAlias]_[Event]_[Function]` hanya orkestrasi; logic di Service; ada instruksi metadata
   - LWC/VF: business logic di Controller
   - `with sharing` (atau alasan tertulis), SOQL statis saja (tanpa `Database.query()`)
   - cek null dan empty sebelum DML dan akses field; komentar dan error message dalam Bahasa Inggris
   - nama Flow, LWC, Aura, VF, Email Template sesuai rule `metadata-naming`
   - tidak ada SOQL/DML di loop, aman untuk 200 record
   - test class `<ClassName>Test`: positif, negatif, bulk, assertion eksplisit
3. Cari otomasi lain di objek yang sama (trigger, TA class lain, Flow) yang bisa bentrok.
4. Jalankan test class yang berubah dan Code Analyzer (perintah ada di CLAUDE.md).
5. Laporkan dalam tabel: Severity (Critical/High/Medium/Low) | file:baris | masalah | bukti | usulan.
6. Temuan yang belum pasti ditulis "perlu dicek" beserta cara memverifikasinya.
7. Jangan mengubah kode kecuali diminta.
