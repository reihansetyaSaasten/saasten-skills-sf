---
name: "saasten-omnistudio-spec"
description: "Membuat spesifikasi teknis OmniStudio (OmniScript, Integration Procedure, Data Mapper, FlexCard) sesuai pola dan penamaan Saasten. Pakai saat user mendesain atau mendokumentasikan komponen OmniStudio."
---

# Saasten OmniStudio Spec

Tujuan: menghasilkan spesifikasi yang bisa langsung dibangun developer di OmniStudio designer, bukan JSON datapack atau XML metadata.

Rujukan: dokumen "AI Governance & Playbook: Salesforce Development" Bagian B2.1 dan `docs/omnistudio-standards.md` di paket Saasten AI Playbook Kit. Untuk Apex Remote Action / Open Interface, ikuti skill `saasten-apex-standards`.

## Aturan utama

- Jangan menulis JSON datapack atau metadata OmniStudio lengkap kecuali user memintanya secara eksplisit.
- Semua contoh data adalah dummy. Jangan memakai nama, nomor (MSISDN, NIK), atau data pelanggan asli.
- OmniScript hanya untuk interaksi pengguna; logika dan integrasi di Integration Procedure.
- Nama mengikuti pola di bawah (status: Usulan). Jika project user punya pola sendiri, ikuti project dan sebutkan perbedaannya.

## Langkah

1. Pastikan input berikut. Jika kurang dan menentukan, tanya maksimal 3 hal sekaligus:
   - kebutuhan bisnis dan sumber/tujuan data (objek Salesforce, API eksternal)
   - runtime: standard runtime (metadata, sf CLI) atau managed package (mis. `vlocity_cmt`, Vlocity Build)
   - komponen yang diminta: OmniScript, IP, Data Mapper, FlexCard
2. Susun spesifikasi dengan struktur di bawah, hanya bagian yang relevan.
3. Akhiri dengan daftar open question bila ada asumsi.

## Penamaan (Usulan)

| Komponen | Pola | Contoh |
| --- | --- | --- |
| OmniScript | Type = domain, SubType = aksi, Language | Order / ChangePlan / English |
| Integration Procedure | `<Domain>_<Aksi>` | `Product_SyncFromExternal` |
| Data Mapper Extract | `DMExtract<Object><Tujuan>` | `DMExtractAccountSummary` |
| Data Mapper Load | `DMLoad<Object><Tujuan>` | `DMLoadProduct2Upsert` |
| Data Mapper Transform | `DMTransform<Tujuan>` | `DMTransformOrderPayload` |
| FlexCard | `<Domain><Isi>Card` | `AccountAssetsCard` |
| Apex Remote Action | `<Domain>OmniService` | `ProductOmniService` |

Nama element: prefix jenis + PascalCase, mis. `HTTP_GetProducts`, `DM_LoadProducts`, `SV_SetDefaults`, `RA_CalculatePrice`, `Cond_HasError`, `Resp_Return`.

## Struktur spesifikasi

### 1. Ringkasan
Tujuan, pemicu (dari mana OmniScript/IP dipanggil), runtime, dan alat deploy.

### 2. Daftar komponen dan dependency
| Komponen | Jenis | Nama | Dipanggil oleh |
| --- | --- | --- | --- |

Sertakan Apex, LWC kustom, Named Credential, dan Custom Label yang dibutuhkan.

### 3. OmniScript (bila ada)
| # | Step | Element | Jenis | Isi / aksi |
| --- | --- | --- | --- | --- |

### 4. Integration Procedure
| # | Element | Jenis | Input | Output / aksi | Penanganan gagal |
| --- | --- | --- | --- | --- | --- |

Setiap HTTP Action / Remote Action wajib punya penanganan gagal dan timeout. Response dibentuk dengan Response Action berisi field yang dibutuhkan saja.

### 5. Data Mapper
Untuk setiap Data Mapper:
- Jenis (Extract, Turbo Extract, Load, Transform), objek, filter dari input
- Untuk Load: upsert key yang jelas (mis. `ProductCode`)

| Sumber | Tujuan | Transformasi / default |
| --- | --- | --- |

### 6. Contoh data
Contoh input dan output JSON (dummy), termasuk satu contoh respons gagal.

### 7. Skenario uji
| # | Skenario | Input | Hasil yang diharapkan |
| --- | --- | --- | --- |

Minimal: sukses, data tidak ditemukan, sistem eksternal gagal/timeout, update record yang sudah ada.

### 8. Deploy dan aktivasi
- Standard runtime: retrieve/deploy metadata dengan sf CLI.
- Managed package: `vlocity packExport` / `packDeploy` dengan job file.
- Apex dan LWC kustom selalu lewat sf CLI.
- Urutan: Data Mapper, lalu IP, lalu OmniScript, lalu FlexCard; aktifkan dan preview di org tujuan. Hanya satu versi aktif per komponen.