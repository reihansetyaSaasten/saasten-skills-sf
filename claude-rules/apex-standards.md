---
paths:
  - "force-app/**/*.cls"
  - "force-app/**/*.trigger"
---

# Standar Apex Saasten - naming, property assignment, hard rules, Trigger Action Framework, test class

# Naming

Variabel lokal, parameter, dan member memakai suffix tipe. Nama tetap deskriptif (`accountRec`, bukan `accRec`).
Boolean tanpa suffix, cukup prefix `is` / `has`. Konstanta `UPPER_SNAKE_CASE`. Counter `i`, `j` boleh.

| Tipe | Suffix | Contoh |
| --- | --- | --- |
| Object instance | `xxxObj` | `wrapperObj` |
| sObject record | `xxxRec` / `xxxRecord` | `accountRec` |
| List | `xxxList` | `contactList` |
| Map | `xxxMap` | `sampleRequestMap` |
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

Variabel Id tunggal memakai suffix `ID` (mis. `accountID`), mengikuti Saasten Naming Conventions. Di dalam nama collection tetap `Id`: `ownerIdSet`, `accountByIdMap`.

Collection hanya memakai suffix collection: `nameList`, bukan `nameStrList`. `Set<Id> sampleRequestIdSet` tetap memakai
`Id` karena itu bagian nama. Map memakai pola `<value>By<key>Map`.

```apex
Map<Id, Account> accountByIdMap = new Map<Id, Account>();
Map<String, List<Contact>> contactByEmailMap = new Map<String, List<Contact>>();
```

# Property assignment

Buat instance dulu, lalu assign field per baris.

```apex
Account accountRec = new Account();
accountRec.Name = 'Saasten';
accountRec.Industry = 'Technology';
insert accountRec;
```

Inline constructor (`new Account(Name = ...)`) tidak dipakai, termasuk untuk satu field, test data, atau argumen
method. Semua sObject dibuat dengan Property Assignment Style.

# Hard rules

1. SOQL statis saja (`[SELECT ...]` dengan bind variable `:variabel`). `Database.query()` dan dynamic SOQL tidak dipakai.
2. Tidak ada SOQL atau DML di dalam loop. Bulk-safe untuk 200 record.
3. Trigger Action hanya orkestrasi. Business logic di Service. LWC dan Visualforce menyimpan business logic di
   Controller, tidak dipecah lagi ke Service.
4. Class `with sharing`. `without sharing` hanya dengan alasan tertulis di ApexDoc class.
5. Cek `!= null` dan `isEmpty()` sebelum DML atau akses field.
6. Komentar dan error message dalam Bahasa Inggris.
7. Tidak ada ID, URL, atau credential hardcode. Pakai Custom Metadata, Custom Label, Named Credential.

Rekomendasi (tidak wajib): `WITH USER_MODE` pada SOQL dan `as user` pada DML bila konteks user perlu ditegakkan.

# Access mode dan versi API

Cek `apiVersion` di `.cls-meta.xml` sebelum menulis atau mereview SOQL dan DML. Perilaku default Salesforce berbeda:

| Kondisi | API 66 ke bawah | API 67 ke atas |
| --- | --- | --- |
| SOQL dan DML tanpa keterangan | System mode | User mode: permission object, field, dan sharing user berlaku |
| Class tanpa keyword sharing | Tergantung pemanggil | `with sharing` |
| `WITH SECURITY_ENFORCED` | Bisa, tetapi jangan dipakai di kode baru | Tidak bisa dipakai lagi; ganti `WITH USER_MODE` |

Usulan cara kerja (belum menjadi standar resmi Saasten):
- Tulis access mode secara eksplisit bila hasilnya penting: `WITH USER_MODE` / `as user`, atau `WITH SYSTEM_MODE` /
  `as system`.
- Automation yang harus mengubah field yang tidak bisa diakses user memakai system mode, dengan alasan di ApexDoc.
  Class tetap `with sharing`.
- Menaikkan `apiVersion` class lama ke 67 dianggap perubahan perilaku: jalankan test dengan user non-admin
  (`System.runAs`), bukan hanya compile.

# Trigger Action Framework

Trigger hanya dispatcher. Tanpa logic.

```apex
trigger OpportunityTrigger on Opportunity(before insert, before update, before delete, after insert, after update) {
    new MetadataTriggerHandler().run();
}
```

Nama class: `TA_[Initial]_[ObjectAlias]_[Event]_[Function]`.

| Initial | Arti |
| --- | --- |
| `AT` | Automation |
| `VR` | Validation |
| `QR` | Query |

| Event | Kode |
| --- | --- |
| Before Insert | `BI` |
| Before Update | `BU` |
| Before Delete | `BD` |
| After Insert | `AI` |
| After Update | `AU` |

Setiap TA class disertai instruksi metadata record: Object API Name, Apex Class Name, Order, dan Bypass jika ada.

```apex
public with sharing class TA_AT_Opp_BU_SyncCloseDate implements TriggerAction.BeforeUpdate {
    public void beforeUpdate(List<SObject> triggerNew, List<SObject> triggerOld) {
        List<Opportunity> opportunityList = (List<Opportunity>) triggerNew;
        Map<Id, Opportunity> oldOpportunityByIdMap = new Map<Id, Opportunity>((List<Opportunity>) triggerOld);
        CloseDateSyncService.syncCloseDate(opportunityList, oldOpportunityByIdMap);
    }
}
```

```apex
public with sharing class CloseDateSyncService {
    public static void syncCloseDate(List<Opportunity> opportunityList, Map<Id, Opportunity> oldOpportunityByIdMap) {
        if (opportunityList == null || opportunityList.isEmpty() || oldOpportunityByIdMap == null) {
            return;
        }
        for (Opportunity opportunityRec : opportunityList) {
            Opportunity oldOpportunityRec = oldOpportunityByIdMap.get(opportunityRec.Id);
            if (oldOpportunityRec == null || opportunityRec.StageName == oldOpportunityRec.StageName) {
                continue;
            }
            // Business logic for the stage change goes here
        }
    }
}
```

# Test class

- Setiap class baru punya test class `<ClassName>Test`.
- Skenario positif, negatif, dan bulk 200 record.
- Assertion wajib dan memeriksa hasil yang diharapkan: `Assert.areEqual(expected, actual, 'message in English')`.
- Data lewat `@TestSetup` / test data builder dengan prefix nama yang jelas. Tanpa `SeeAllData=true`, tanpa ID hardcode.
