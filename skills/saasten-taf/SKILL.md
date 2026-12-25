---
name: saasten-taf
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
2. Pastikan file trigger objek sudah ada, hanya berisi `new MetadataTriggerHandler().run();`, dan **event yang dipakai
   ada di deklarasi trigger**. Jika belum, usulkan perubahannya.
3. Pilih template di folder `templates/` sesuai event (tabel di bawah), lalu buat:
   - `force-app/main/default/classes/TA_<Initial>_<ObjectAlias>_<Event>_<Function>.cls` dari `ta-class-*.cls.txt`
   - `force-app/main/default/classes/<Function>Service.cls` dari `service-class-*.cls.txt`
   - `force-app/main/default/classes/<Function>ServiceTest.cls` dari `service-class-test-*.cls.txt`
   - file `.cls-meta.xml` untuk masing-masing dengan API version project
4. Ganti semua placeholder. Tidak boleh ada `{{` atau `TODO` yang tersisa di file hasil.
5. TA class hanya meng-cast list dan memanggil Service. Semua business logic di Service, sesuai skill
   `saasten-apex-standards` (suffix, Property Assignment Style, null/empty check, komentar Bahasa Inggris).
6. Tulis instruksi record metadata Trigger Action: Object API Name (diisi di field event yang sesuai, mis. Before
   Update), Apex Class Name, Order (tidak bentrok), Bypass (jika ada).
7. Jalankan test di org dev dan laporkan hasil asli. Test di template menjalankan DML, jadi record metadata Trigger
   Action harus sudah ada di org. Jika test gagal karena logic tidak jalan, cek record metadata dulu.
8. Tutup dengan daftar path file yang dibuat atau diubah.

## Template per event

| Event | `{{Interface}}` | `{{triggerMethod}}` | Template | Yang tersedia | Aturan |
| --- | --- | --- | --- | --- | --- |
| `BI` | `BeforeInsert` | `beforeInsert` | `*-insert` | Data baru, `Id` masih null | Isi field langsung di record, tanpa DML ke record yang sama |
| `AI` | `AfterInsert` | `afterInsert` | `*-insert` | Data baru, `Id` sudah ada | Record trigger read-only; ubah record terkait lewat DML |
| `BU` | `BeforeUpdate` | `beforeUpdate` | `*-update` | Data baru dan lama | Bandingkan lama vs baru; isi field langsung di record |
| `AU` | `AfterUpdate` | `afterUpdate` | `*-update` | Data baru dan lama | Bandingkan lama vs baru; ubah record terkait lewat DML |
| `BD` | `BeforeDelete` | `beforeDelete` | `*-delete` | Data lama saja | `VR`: `addError()`; `AT`: ubah record terkait |

After Delete dan After Undelete didukung TAF, tetapi belum punya kode event di standar Saasten. Jika dibutuhkan,
tanyakan kodenya ke user; jangan mengarang.

## Placeholder

| Placeholder | Isi | Contoh standar | Contoh custom object |
| --- | --- | --- | --- |
| `{{Object}}` | API name | `Opportunity` | `Sample_Request__c` |
| `{{ObjectName}}` | PascalCase tanpa `_` dan `__c` | `Opportunity` | `SampleRequest` |
| `{{objectVar}}` | camelCase untuk variabel | `opportunity` | `sampleRequest` |
| `{{TriggerField}}`, `{{TriggerFieldType}}` | Field pemicu dan tipe Apex-nya | `StageName`, `String` | `Status__c`, `String` |
| `{{matchingValue}}` / `{{nonMatchingValue}}` | Nilai yang memicu / tidak memicu | `'Closed Won'` / `'Prospecting'` | |
| `{{initialValue}}` | Nilai awal data test sebelum update | `'Qualification'` | |
| `{{ResultField}}`, `{{expectedValue}}`, `{{unchangedValue}}` | Field yang diperiksa, hasil bila diproses / dilewati | | |

- Kondisi di `isRelevantChange` / `isRelevantRecord` hanya contoh satu field. Sesuaikan dengan kondisi pemicu.
- `triggerValue` di template test diberi suffix sesuai tipenya (mis. `triggerValueStr`).
- Jika object memakai Auto Number (field `Name` tidak bisa diisi), beri prefix test di field teks lain.
- Jika hasilnya ada di record terkait, ganti query dan assertion test ke object tersebut.
- Setiap method test wajib punya assertion yang memeriksa hasil. Jangan hanya mengejar coverage.

Jika versi TAF di org berbeda, ikuti interface yang ada di repo.
