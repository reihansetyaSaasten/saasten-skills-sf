---
name: ta-trigger-scaffold
description: Membuat kerangka Trigger Action Framework sesuai standar Saasten - TA class tipis, Service class, test class, dan instruksi record metadata Trigger Action. Pakai saat developer minta logika trigger baru pada sebuah objek.
---

# Scaffold Trigger Action + Service

Input: Object, ObjectAlias (mis. `Oppty`), Initial (`AT` Automation, `VR` Validation, `QR` Query), Event (`BI`, `BU`,
`BD`, `AI`, `AU`), nama Function singkat (PascalCase), dan requirement. Hal kecil yang belum jelas: nyatakan asumsi
lalu lanjut.

1. Cek automation yang sudah ada di objek itu: file trigger, TA class lain (`TA_*_<ObjectAlias>_*`), dan Flow
   record-triggered (`<Object>_TRG_*`). Laporkan Order yang sudah dipakai. Jika belum jelas apa yang ter-trigger,
   tanyakan dulu sebelum mengubah automation yang ada.
2. Pastikan file trigger objek sudah ada dan hanya berisi `new MetadataTriggerHandler().run();`. Jika belum ada, usulkan.
3. Buat file dari template di folder `templates/`:
   - `force-app/main/default/classes/TA_<Initial>_<ObjectAlias>_<Event>_<Function>.cls` dari `ta-class.cls.txt`
   - `force-app/main/default/classes/<Function>Service.cls` dari `service-class.cls.txt`
   - `force-app/main/default/classes/<Function>ServiceTest.cls` dari `service-class-test.cls.txt`
   - file `.cls-meta.xml` untuk masing-masing dengan API version project
4. TA class hanya meng-cast list dan memanggil Service. Semua business logic di Service, sesuai skill
   `saasten-apex-standards` (suffix, Property Assignment Style, null/empty check, komentar Bahasa Inggris).
5. Tulis instruksi record metadata Trigger Action: Object API Name, Apex Class Name, Order (tidak bentrok), Bypass
   (jika ada).
6. Jalankan test di org dev dan laporkan hasil asli.
7. Tutup dengan daftar path file yang dibuat atau diubah.

Interface TAF di template memakai nama standar (`TriggerAction.BeforeUpdate`, `TriggerAction.AfterUpdate`, dst.).
Jika versi TAF di org berbeda, ikuti yang ada di repo.
