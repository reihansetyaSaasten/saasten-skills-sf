---
paths:
  - "force-app/**/lwc/**"
---

# Standar LWC Saasten

- Ikuti CLAUDE.md, rule `metadata-naming` (nama komponen `lwc_<Name>`), dan docs/coding-standards.md bagian LWC bila ada.
- Data baca-saja lewat @wire atau Apex `@AuraEnabled(cacheable=true)`.
- Tangani state loading, error, dan data kosong.
- Pakai base components (lightning-card, lightning-datatable) sebelum membuat komponen sendiri.
- Label teks lewat Custom Label, bukan hardcode.
- Business logic LWC ada di Apex `<Name>Controller` (`with sharing`), tidak dipecah ke Service.
- Sertakan Jest test untuk render dan error state.
