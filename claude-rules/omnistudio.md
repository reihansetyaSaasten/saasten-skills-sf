---
paths:
  - "force-app/**/omni*/**"
  - "vlocity/**"
---

# Aturan OmniStudio Saasten

- Ikuti docs/omnistudio-standards.md dan runtime di docs/project-profile.md.
- Jangan edit JSON datapack atau metadata OmniStudio langsung kecuali diminta secara eksplisit.
- Untuk permintaan OmniStudio, hasilkan spesifikasi: daftar step/element, mapping field, contoh input dan output JSON,
  lalu developer membangunnya di designer.
- Sebutkan dependency: OmniScript → Integration Procedure → Data Mapper / Apex Remote Action / LWC kustom.
