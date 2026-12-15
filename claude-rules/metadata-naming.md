---
paths:
  - "force-app/**/flows/**"
  - "force-app/**/lwc/**"
  - "force-app/**/aura/**"
  - "force-app/**/pages/**"
  - "force-app/**/email/**"
  - "force-app/**/classes/**"
---

# Penamaan metadata Saasten - Flow, LWC, Aura, Apex Controller/Service, Visualforce, Email Template

# Penamaan metadata

| Tipe | Pattern | Contoh |
| --- | --- | --- |
| Record-Triggered Flow | `<Object>_TRG_<Event>_<Function>` | `Opportunity_TRG_AU_NotifyOwner` |
| Scheduled Flow | `<Object>_SCH_<Function>` | `Contract_SCH_ExpiryReminder` |
| LWC | `lwc_<Name>` | `lwc_OpportunityList` |
| Aura | `aura_<Name>` | `aura_CaseConsole` |
| Apex Controller (VFP/LWC) | `<Name>Controller` | `OpportunityListController` |
| Apex Service (Flow/Apex) | `<Name>Service` | `CloseDateSyncService` |
| Visualforce | `VFP_<Name>` | `VFP_QuotePdf` |
| Email Template | `ET_[Object]_[Action]` | `ET_Quote_Approved` |

Kode `<Event>` pada Flow mengikuti kode event Trigger Action: `BI`, `BU`, `BD`, `AI`, `AU`.

Automation record-triggered hanya Flow atau Apex Trigger Action. Penamaan keduanya tidak saling tumpang tindih, dan
satu perubahan field yang sama tidak diotomasi di Flow dan Trigger Action sekaligus.
