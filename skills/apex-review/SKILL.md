---
name: apex-review
description: Review perubahan Apex, Trigger (TAF), dan LWC terhadap standar Saasten sebelum membuka PR. Pakai saat developer minta self-review atau review branch.
---

# Review Apex / TAF / LWC

1. Jalankan `git diff main...HEAD --stat` lalu `git diff main...HEAD` untuk melihat perubahan.
2. Cek setiap file terhadap `docs/review-checklist.md` dan `docs/coding-standards.md`, terutama:
   - suffix nama variabel per tipe (`Id` bukan `ID`, `Dec`, `Blob`), pola Map `<value>By<key>Map`, boolean `is`/`has`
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
