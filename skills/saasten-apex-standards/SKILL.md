---
name: "saasten-apex-standards"
description: "Standar Apex Saasten: penamaan suffix, is/has, Property Assignment Style, Trigger Action Framework, USER_MODE, bulk, test. Pakai saat menulis atau mereview Apex, trigger, atau test class."
---

# Saasten Apex Standards

Dipakai untuk dua mode:
- **Tulis**: membuat atau mengubah Apex class, TA class (trigger), Remote Action OmniStudio, LWC controller, atau test class.
- **Review**: menilai kode Apex yang ditempel atau diunggah user.

Sumber resmi: dokumen "AI Governance & Playbook: Salesforce Development" Bagian B4 dan `docs/coding-standards.md` di paket Saasten AI Playbook Kit. Jika user menyebut aturan project yang berbeda, ikuti aturan project dan sebutkan perbedaannya.

## 1. Penamaan variabel (wajib)

| Tipe | Suffix | Contoh |
| --- | --- | --- |
| Object instance | `xxxObj` | `helperObj` |
| sObject record | `xxxRec` / `xxxRecord` | `accountRec` |
| List | `xxxList` | `contactList` |
| Map | `xxxMap` | `accountMap` |
| Set | `xxxSet` | `accountIdSet` |
| String | `xxxStr` | `nameStr` |
| Integer | `xxxInt` | `countInt` |
| Double | `xxxDbl` | `amountDbl` |
| Base64 | `xxxBs64` | `fileBs64` |
| Date | `xxxDate` | `startDate` |
| DateTime | `xxxDateTm` | `createdDateTm` |
| Time | `xxxTime` | `openTime` |
| ID | `xxxID` | `accountID` |
| Boolean | prefix `is` / `has`, tanpa suffix `Bln` | `isActive`, `hasError` |

Decimal, Long, dan Blob belum punya suffix resmi. Jika muncul, tanyakan suffix yang diinginkan user; jangan mengarang.

## 2. Instansiasi sObject (wajib)

Property Assignment Style: buat instance dulu, lalu isi field satu per baris.

```apex
Account accountRec = new Account();
accountRec.Name = nameStr;
accountRec.Industry = 'Telecommunications';

List<Account> accountList = new List<Account>();
accountList.add(accountRec);
Boolean isValid = !accountList.isEmpty();
```

Jangan: `new Account(Name = nameStr, Industry = 'Telecommunications')`.

## 3. Trigger Action Framework (wajib)

- Satu file trigger per objek, isinya hanya memanggil handler TAF (`new MetadataTriggerHandler().run();`).
- Logika di TA class, satu class per aksi, nama `TA_AT_<Object>_<Context>_<Aksi>`.
  Contoh: `TA_AT_Quote_AU_CloseWonOpportunity`.
- Context: BI, BU, BD, AI, AU, AD, AUD.
- Implement interface TAF sesuai context (mis. `TriggerAction.AfterUpdate` dengan `afterUpdate(List<SObject> newList, List<SObject> oldList)`). Jika versi TAF di org user berbeda, ikuti yang ada di repo user.
- Daftarkan class di custom metadata Trigger Action dengan Order yang tidak bentrok; ingatkan user untuk mengecek TA class dan Flow lain di objek yang sama.
- Bandingkan nilai lama vs baru di awal supaya aksi hanya jalan saat relevan dan idempotent.

## 4. Keamanan dan limit (wajib)

- Class `with sharing`; jika `without sharing`, tulis alasannya di ApexDoc.
- SOQL `WITH USER_MODE`; DML `insert as user` / `update as user`.
- Dynamic SOQL hanya dengan bind variable (`Database.queryWithBinds`).
- Tidak ada SOQL/DML di dalam loop: kumpulkan ID ke Set, query sekali, simpan ke Map.
- Harus aman untuk 200 record dalam satu transaksi.
- Tidak ada ID, URL, atau credential hardcode; pakai Custom Metadata, Custom Label, Named Credential.

## 5. Test class (wajib)

- Nama `<Kelas>Test`, `@IsTest private`, tanpa `SeeAllData=true`.
- Skenario positif, negatif, boundary, dan bulk 200 record.
- Assertion eksplisit dengan pesan: `Assert.areEqual(expected, actual, 'pesan')`.
- Data lewat TestDataFactory atau `@TestSetup`, nama record diawali prefix test project (default `SAAS-TEST-` bila user tidak menyebut).
- Konstanta test juga ikut suffix: `BULK_SIZE_INT`, `TEST_PREFIX_STR`.
- Catatan: ada rules Cursor lama yang melarang assertion. Skill ini mewajibkan assertion kecuali user menyatakan aturan project-nya berbeda.

## 6. Format

- Indentasi 4 spasi, maksimal 120 kolom (Prettier `tabWidth` 4, `printWidth` 120).
- ApexDoc `@description` di class dan method public.

## Mode Tulis: langkah

1. Pastikan requirement, objek, context trigger, dan field jelas. Jika kurang, tanya maksimal 3 hal yang benar-benar menentukan.
2. Tulis kode lengkap sesuai aturan di atas, plus test class bila membuat class baru.
3. Setelah kode, beri checklist singkat: penamaan, Property Assignment Style, USER_MODE/as user, bulk, test.
4. Sebutkan langkah yang tetap harus dilakukan user: registrasi custom metadata TAF, menjalankan test di sandbox, cek otomasi lain di objek yang sama.

## Mode Review: format laporan

| Severity | Baris / bagian | Masalah | Usulan |
| --- | --- | --- | --- |

Severity: Critical (kebocoran data, celah keamanan, kehilangan data), High (bug fungsional, kena limit di volume nyata), Medium (standar tidak dipenuhi, test kurang), Low (gaya). Temuan yang belum pasti ditulis "perlu dicek" dengan cara memverifikasinya. Setelah tabel, tawarkan versi kode yang sudah diperbaiki.