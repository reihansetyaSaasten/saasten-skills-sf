---
name: apex-review
description: Review perubahan Apex, Trigger (TAF), dan LWC terhadap standar Saasten sebelum membuka PR. Pakai saat developer minta self-review atau review branch.
---

# Review Apex / TAF / LWC

1. Jalankan `git diff main...HEAD --stat` lalu `git diff main...HEAD` untuk melihat perubahan.
2. Cek setiap file terhadap `docs/review-checklist.md` dan `docs/coding-standards.md`, terutama:
   - suffix nama variabel per tipe dan boolean `is`/`has`
   - Property Assignment Style untuk sObject
   - TA class mengikuti pola `TA_AT_<Object>_<Context>_<Aksi>` dan terdaftar di custom metadata TAF
   - `with sharing`, `WITH USER_MODE`, DML `as user`
   - tidak ada SOQL/DML di loop, aman untuk 200 record
   - test class: positif, negatif, boundary, bulk, assertion eksplisit
3. Cari otomasi lain di objek yang sama (trigger, TA class lain, Flow) yang bisa bentrok.
4. Jalankan test class yang berubah dan Code Analyzer (perintah ada di CLAUDE.md).
5. Laporkan dalam tabel: Severity (Critical/High/Medium/Low) | file:baris | masalah | bukti | usulan.
6. Temuan yang belum pasti ditulis "perlu dicek" beserta cara memverifikasinya.
7. Jangan mengubah kode kecuali diminta.
