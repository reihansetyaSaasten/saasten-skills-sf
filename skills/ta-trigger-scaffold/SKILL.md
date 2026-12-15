---
name: ta-trigger-scaffold
description: Membuat kerangka Trigger Action Framework (TA class, test class, dan registrasi custom metadata) sesuai standar Saasten. Pakai saat developer minta logika trigger baru pada sebuah objek.
---

# Scaffold TA class (Trigger Action Framework)

Input yang dibutuhkan: Object, context (BI, BU, BD, AI, AU, AD, AUD), nama aksi singkat (PascalCase), dan requirement.

1. Cek otomasi yang sudah ada di objek itu: trigger, TA class lain (`TA_AT_<Object>_*`), dan Flow record-triggered.
   Laporkan urutan (Order) yang sudah dipakai.
2. Pastikan file trigger objek sudah ada dan hanya memanggil handler TAF. Jika belum ada, usulkan dulu.
3. Buat file dari template di folder `templates/`:
   - `TA_AT_<Object>_<Context>_<Aksi>.cls` dari `ta-class.cls.txt`
   - `TA_AT_<Object>_<Context>_<Aksi>Test.cls` dari `ta-class-test.cls.txt`
   - metadata `.cls-meta.xml` dengan API version dari CLAUDE.md
4. Isi logika sesuai requirement. Ikuti aturan Apex di CLAUDE.md (suffix, Property Assignment Style, USER_MODE).
5. Buat record custom metadata Trigger Action untuk mendaftarkan class pada context yang benar,
   dengan Order yang tidak bentrok. Ikuti record yang sudah ada di repo sebagai contoh format.
6. Jalankan test dan laporkan hasil asli.

Catatan: nama interface dan field custom metadata mengikuti versi TAF yang terpasang di org.
Jika berbeda dari template, ikuti yang ada di repo.
