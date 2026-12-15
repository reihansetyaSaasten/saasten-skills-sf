---
name: "saasten-cursor-prompt"
description: "Menyusun prompt task Salesforce untuk Cursor atau Claude Code dengan format Saasten (GOAL, ENVIRONMENT, CONSTRAINT, ACCEPTANCE CRITERIA, OUTPUT). Pakai saat user minta prompt untuk agen coding."
---

# Saasten Cursor / Claude Code Prompt

Tujuan: menghasilkan satu prompt siap tempel yang membuat agen coding (Cursor Agent atau Claude Code) bekerja sesuai standar Saasten, tanpa memberi jawaban kodenya.

Rujukan: dokumen "AI Governance and Playbook V2" Bagian B1 dan B3, serta skill `saasten-apex-standards` untuk aturan kode.

## Aturan utama

- Output adalah **prompt**, bukan kode solusi. Jangan menyertakan implementasi, temuan bug spesifik, atau solusi manual kecuali user memintanya. Ini penting untuk perbandingan Manual vs AI (AI Enablement Assessment).
- Standar kode tidak ditulis panjang di prompt bila repo sudah punya CLAUDE.md / `.cursor/rules`. Cukup "Ikuti CLAUDE.md". Jika user bilang repo belum punya rules, tambahkan blok CODING STANDARDS ringkas dari `saasten-apex-standards`.
- Jangan memasukkan data klien asli, PII, credential, atau URL login ke prompt. Pakai placeholder atau data dummy berprefix.
- Agen hanya boleh bekerja di org dev/sandbox. Selalu tulis alias org kerja dan larangan deploy ke org lain.
- Prompt meminta rencana dulu dan menunggu persetujuan sebelum menulis kode.

## Langkah

1. Kumpulkan input. Jika ada yang kurang dan menentukan hasil, tanya maksimal 3 hal sekaligus:
   - goal bisnis dan ID tiket/task
   - jenis pekerjaan: Apex/TAF, LWC, test class, OmniStudio, Flow
   - objek, field, dan file referensi
   - alias org kerja; apakah Trigger Action Framework terpasang
   - acceptance criteria
   - apakah ini perbandingan Manual vs AI, dan apakah ada aturan test yang perlu di-override
2. Pilih varian (di bawah) sesuai jenis pekerjaan.
3. Tulis prompt dalam satu code block. Label blok dalam bahasa Inggris; isi mengikuti bahasa user.
4. Di bawah code block, beri maksimal 3 catatan pendek: apa yang perlu dicek dari hasil agen, dan file yang sebaiknya disembunyikan dengan `.cursorignore` bila ada versi manual.

## Template dasar

```
GOAL:
[Satu kalimat hasil bisnis]

TASK: [ID tiket / task]

REQUIREMENT:
- [Perilaku utama]
- [Kasus negatif / pengecualian]
- [Bulk 200 record dan update berulang (idempotent)]

ENVIRONMENT:
- Org kerja: [alias dev]. Jangan menjalankan perintah ke org lain.
- Trigger Action Framework terpasang; TA class TA_[AT|VR|QR]_[ObjectAlias]_[Event]_[Function] hanya orkestrasi, logic di <Name>Service
- Objek dan field: [API name]
- File referensi: @[file]

CONSTRAINT:
- Ikuti CLAUDE.md / project rules
- Hanya ubah file: [daftar] (atau: hanya buat file baru yang diperlukan)
- Jangan deploy; jalankan test di org kerja saja

ACCEPTANCE CRITERIA:
- [ ] [Kriteria 1]
- [ ] [Kriteria 2]
- [ ] Test class dengan assertion untuk positif, negatif, boundary, bulk

OUTPUT:
1. Rencana bernomor (file, pendekatan, risiko, test). Tunggu persetujuan saya.
2. Setelah selesai: daftar file yang dibuat/diubah, hasil test asli (termasuk yang gagal), risiko tersisa.
```

## Blok tambahan (pakai bila relevan)

TEST OVERRIDE, bila rules repo bertentangan dengan acceptance criteria:
```
TEST OVERRIDE:
- Untuk task ini, test class WAJIB punya assertion eksplisit walaupun rules repo menyatakan sebaliknya.
- Laporkan hasil test dari eksekusi nyata.
```

CODING STANDARDS, bila repo belum punya rules:
```
CODING STANDARDS:
- Suffix variabel per tipe (Obj, Rec, List, Map, Set, Str, Int, Dec, Dbl, Blob, Bs64, Date, DateTm, Time, Id); boolean is/has; Map <value>By<key>Map
- Property Assignment Style untuk semua sObject; inline constructor tidak dipakai
- with sharing; SOQL statis; tanpa SOQL/DML di loop; cek null/empty sebelum DML
- TA tipis, logic di Service; LWC/VF logic di Controller
- Komentar dan error message dalam Bahasa Inggris
```

FIXTURE, bila task butuh data uji tertentu:
```
FIXTURE:
- Buat data dummy berprefix [PREFIX] lewat TestDataFactory / Anonymous Apex di org kerja
- [Kondisi data yang dibutuhkan]
```

## Varian per jenis pekerjaan

- **Apex/TAF**: template dasar.
- **LWC**: tambahkan di REQUIREMENT state loading/error/kosong, Custom Label, Jest test; di ENVIRONMENT sebut halaman tempat komponen dipasang.
- **Test class saja**: GOAL = coverage dan perilaku kelas [Nama]; CONSTRAINT = jangan ubah kelas aslinya; AC = coverage minimal [x]% dengan assertion bermakna.
- **OmniStudio**: minta SPESIFIKASI, bukan JSON/metadata (rujuk skill `saasten-omnistudio-spec`); sebut runtime (standard / managed package).
- **Flow**: minta desain logic, entry criteria, fault path, dan cek bentrok dengan TA class; jangan minta agen mengedit XML Flow.