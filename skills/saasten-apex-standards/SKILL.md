---
name: saasten-apex-standards
description: Standar Apex Saasten - penamaan suffix, Property Assignment Style, hard rules, Trigger Action Framework (TA tipis, logic di Service), test class. Pakai saat menulis atau mereview Apex, trigger, service, controller, atau test class.
---

# Saasten Apex Standards

Dipakai untuk dua mode:
- **Tulis**: membuat atau mengubah Apex class, TA class, Service, Controller (LWC/VF), Remote Action OmniStudio, atau test class.
- **Review**: menilai kode Apex yang ditempel, diunggah, atau ada di repo.

Sumber resmi: dokumen "AI Governance and Playbook Developer" Bagian B4 dan rule `apex-standards`. Jika project punya aturan
berbeda yang tertulis, ikuti aturan project dan sebutkan perbedaannya.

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
- Mode: tulis atau review
- Tujuan bisnis dan perilaku yang diharapkan (termasuk kasus negatif)
- Objek, event (BI/BU/BD/AI/AU), dan kondisi pemicu
- Field atau record lain yang diubah sebagai efek
- Automation lain yang sudah ada di objek yang sama (Flow, TA class), atau izin untuk mengeceknya

## 1. Penamaan

Variabel lokal, parameter, dan member memakai suffix tipe. Nama tetap deskriptif (`accountRec`, bukan `accRec`).
Boolean tanpa suffix, cukup prefix `is` / `has`. Konstanta `UPPER_SNAKE_CASE`. Counter `i`, `j` boleh.

| Tipe | Suffix | Contoh |
| --- | --- | --- |
| Object instance | `xxxObj` | `wrapperObj` |
| sObject record | `xxxRec` / `xxxRecord` | `accountRec` |
| List | `xxxList` | `contactList` |
| Map | `xxxMap` | `accountByIdMap` |
| Set | `xxxSet` | `sampleRequestIdSet` |
| String | `xxxStr` | `originalSrNumberStr` |
| Integer | `xxxInt` | `rowCountInt` |
| Decimal | `xxxDec` | `discountRateDec` |
| Double | `xxxDbl` | `totalPriceDbl` |
| Blob | `xxxBlob` | `attachmentBlob` |
| Base64 | `xxxBs64` | `fileContentBs64` |
| Date | `xxxDate` | `startDate` |
| DateTime | `xxxDateTm` | `createdDateTm` |
| Time | `xxxTime` | `reminderTime` |
| ID | `xxxID` | `sampleRequestID` |

- Variabel Id tunggal memakai suffix `ID` (mis. `accountID`), mengikuti Saasten Naming Conventions. Di dalam nama collection tetap `Id`: `ownerIdSet`, `accountByIdMap`.
- Collection hanya memakai suffix collection: `nameList`, bukan `nameStrList`.
- Map memakai pola `<value>By<key>Map`, mis. `accountByIdMap`, `contactByEmailMap`.
- Long belum punya suffix resmi. Jika muncul, tanyakan suffix yang diinginkan user; jangan mengarang.

## 2. Property assignment

Buat instance dulu, lalu assign field per baris.

```apex
Account accountRec = new Account();
accountRec.Name = 'Saasten';
accountRec.Industry = 'Technology';
insert accountRec;
```

Inline constructor (`new Account(Name = ...)`) tidak dipakai, termasuk untuk satu field, test data, atau argumen
method. Semua sObject dibuat dengan Property Assignment Style.

## 3. Hard rules

1. SOQL statis saja (`[SELECT ...]` dengan bind variable `:variabel`). `Database.query()` dan dynamic SOQL tidak dipakai.
2. Tidak ada SOQL atau DML di dalam loop. Bulk-safe untuk 200 record.
3. Trigger Action hanya orkestrasi; business logic di Service. LWC dan Visualforce menyimpan business logic di
   Controller, tidak dipecah lagi ke Service.
4. Class `with sharing`. `without sharing` hanya dengan alasan tertulis di ApexDoc class.
5. Cek `!= null` dan `isEmpty()` sebelum DML atau akses field.
6. Komentar dan error message dalam Bahasa Inggris.
7. Tidak ada ID, URL, atau credential hardcode.

Rekomendasi (tidak wajib): `WITH USER_MODE` pada SOQL dan `as user` pada DML bila konteks user perlu ditegakkan;
ApexDoc `@description` di class dan method public.

## 4. Trigger Action Framework

- Trigger hanya dispatcher: `new MetadataTriggerHandler().run();`
- Nama class: `TA_[Initial]_[ObjectAlias]_[Event]_[Function]`.
  - Initial: `AT` (Automation), `VR` (Validation), `QR` (Query).
  - Event: `BI`, `BU`, `BD`, `AI`, `AU`.
  - Contoh: `TA_AT_Opp_BU_SyncCloseDate`.
- TA class hanya meng-cast list dan memanggil Service (`<Name>Service`).
- Service membandingkan nilai lama vs baru di awal supaya logic hanya jalan saat relevan dan idempotent.
- Setiap TA class disertai instruksi metadata record: Object API Name, Apex Class Name, Order, dan Bypass jika ada.

## 5. Test class

- Setiap class baru punya test class `<ClassName>Test`.
- Skenario positif, negatif, dan bulk 200 record.
- Assertion wajib dan memeriksa hasil: `Assert.areEqual(expected, actual, 'message in English')`.
- Data lewat `@TestSetup` / test data builder, nama record diawali prefix test project (default `SAAS-TEST-`);
  tanpa `SeeAllData=true`, tanpa ID hardcode.

## Mode Tulis: langkah

1. Jalankan langkah 0 (klarifikasi) sampai input wajib lengkap.
2. Tulis kode lengkap sesuai aturan di atas: TA class tipis + Service, atau Controller untuk LWC/VF, plus test class.
3. Setelah kode, beri checklist singkat (Definition of Done di bawah).
4. Sebutkan langkah manual: record metadata Trigger Action, menjalankan test di sandbox, cek automation lain
   (Flow, TA class) di objek yang sama.

## Definition of Done

- [ ] Bulk-safe, tidak ada SOQL/DML di loop, aman 200 record
- [ ] SOQL statis saja, tanpa `Database.query()`
- [ ] Suffix nama, pola Map, dan property assignment sesuai standar
- [ ] `with sharing` (atau alasan tertulis)
- [ ] Cek null dan empty sebelum DML dan akses field
- [ ] Komentar dan error message dalam Bahasa Inggris
- [ ] TA tipis, logic di Service; LWC/VF logic di Controller
- [ ] Test class dengan assertion untuk positif, negatif, bulk

## Mode Review: format laporan

| Severity | Baris / bagian | Masalah | Usulan |
| --- | --- | --- | --- |

Severity: Critical (kebocoran data, celah keamanan, kehilangan data), High (bug fungsional, kena limit di volume
nyata), Medium (standar tidak dipenuhi, test kurang), Low (gaya). Temuan yang belum pasti ditulis "perlu dicek" dengan
cara memverifikasinya. Jangan menulis ulang kode kecuali diminta.
