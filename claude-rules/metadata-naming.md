---
paths:
  - "force-app/**/flows/**"
  - "force-app/**/lwc/**"
  - "force-app/**/aura/**"
  - "force-app/**/pages/**"
  - "force-app/**/email/**"
  - "force-app/**/classes/**"
---

# Penamaan metadata Saasten - Flow, LWC, Aura, Apex Controller/Service/Batch/Schedulable/Queueable/integrasi, Visualforce, Email Template

# Penamaan metadata

| Tipe | Pattern | Contoh |
| --- | --- | --- |
| Screen Flow | `<Object>_SCR_<Function>` | `Opp_SCR_UploadBADoc` |
| Record-Triggered Flow | `<Object>_TRG_<Event>_<Function>` | `Opp_TRG_AU_SendEmailWenClosed` |
| Schedule-Triggered Flow | `<Object>_SCH_<Function>` | `Contact_SCH_SendBirthdayEmails` |
| Autolaunched Flow | `AL_<Function>` | `AL_OwnerRecordIsChanged` |
| LWC | `lwc_<Name>` | `lwc_OpportunityList` |
| Aura | `aura_<Name>` | `aura_CaseConsole` |
| Apex Controller (VF/LWC) | `<Name>Controller` | `OpportunityListController` |
| Apex Service (Flow/Apex) | `<Name>Service` | `CloseDateSyncService` |
| Batch Apex | `Batch_<Name>` | `Batch_SyncOrderStatus` |
| Schedulable Apex | `Schedule_<Name>` | `Schedule_SyncOrderStatus` |
| Queueable Apex | `Queue_<Name>` | `Queue_SendOrderToSap` |
| Integrasi REST / SOAP | `REST_<Name>_Callout` / `REST_<Name>_CallIn` (SOAP: `SOAP_`) | `REST_SAP_Callout`, `REST_BAP_CallIn` |
| Visualforce | `<Name>Page` | `ProfitabilitySimulationPage` |
| Email Template | `ET_[Object]_[Action]` | `ET_Quote_Approved` |

Acuan utama: dokumen Saasten Salesforce Naming Conventions (Edition 2025). LWC/Aura dan Email Template `ET_` adalah
standar tim. `<Object>` pada nama Flow memakai alias object (mis. `Opp`).

Kode `<Event>` pada Flow mengikuti kode event Trigger Action: `BI`, `BU`, `BD`, `AI`, `AU`.

Automation record-triggered hanya Flow atau Apex Trigger Action. Penamaan keduanya tidak saling tumpang tindih, dan
satu perubahan field yang sama tidak diotomasi di Flow dan Trigger Action sekaligus.
