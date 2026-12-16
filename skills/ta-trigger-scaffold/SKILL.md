---
name: ta-trigger-scaffold
description: Membuat kerangka Trigger Action Framework sesuai standar Saasten - TA class tipis, Service class, test class, dan instruksi record metadata Trigger Action. Pakai saat developer minta logika trigger baru pada sebuah objek.
---

# Scaffold Trigger Action + Service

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
- Object dan ObjectAlias (mis. `Opportunity` / `Opp`; alias mengikuti tabel Object Alias di Saasten Naming Conventions)
- Initial (`AT`, `VR`, `QR`) dan Event (`BI`, `BU`, `BD`, `AI`, `AU`)
- Nama Function (PascalCase) dan kondisi pemicu (field apa berubah dari apa ke apa)
- Efek yang diharapkan (record/field yang diubah) dan kasus yang harus dilewati
- Order dan Bypass untuk record metadata Trigger Action (boleh "tolong cek dan usulkan")

## Langkah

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
