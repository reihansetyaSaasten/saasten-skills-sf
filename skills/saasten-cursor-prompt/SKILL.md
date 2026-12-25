---
name: "saasten-cursor-prompt"
description: "Menyusun prompt task Salesforce untuk Cursor atau Claude Code dengan format Saasten (GOAL, ENVIRONMENT, CONSTRAINT, ACCEPTANCE CRITERIA, OUTPUT). Pakai saat user minta prompt untuk agen coding."
---

# Saasten Cursor / Claude Code Prompt

Tujuan: menghasilkan satu prompt siap tempel yang membuat agen coding (Cursor Agent atau Claude Code) bekerja sesuai standar Saasten, tanpa memberi jawaban kodenya.

Rujukan: dokumen "AI Governance and Playbook Developer" Bagian B1 dan B3, serta skill `saasten-apex-standards` untuk aturan kode.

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

**Input wajib skill ini (ditanyakan bila belum jelas):**
- Goal bisnis dan ID task (bila ada)
- Jenis task, salah satu dari 11 jenis di "Varian per jenis pekerjaan": Trigger Action, Service class,
  Controller, LWC, Test class, Bug fix, Review kode lama, OmniStudio, Batch/Schedulable, Integrasi callout REST,
  Desain Flow. Ambil pertanyaan khusus jenis itu dari tabel varian.
- Objek, field, dan file referensi
- Acceptance criteria. Jika user belum punya, jangan ditanyakan: usulkan default dari kolom "Isi khusus"
  varian jenis task, tulis sebagai asumsi.

**Dicek sendiri, tidak ditanyakan:**
- Org kerja: jalankan `sf config get target-org` di project. Jika hasilnya org dev/sandbox, pakai alias itu dan
  tulis sebagai asumsi. Tanyakan hanya jika tidak ada default org, perintah tidak bisa dijalankan, atau aliasnya
  tampak seperti produksi/UAT.
- Trigger Action Framework (hanya untuk jenis Trigger Action): cari pemanggilan `MetadataTriggerHandler` atau class
  `TA_*` di `force-app`. Jika ditemukan, anggap terpasang; jika tidak, tulis "TAF belum terdeteksi" sebagai catatan.

## Aturan utama

- Output adalah **prompt**, bukan kode solusi. Jangan menyertakan implementasi, temuan bug spesifik, atau solusi manual kecuali user memintanya.
- Jangan menanyakan atau menyebut apakah prompt ini untuk perbandingan Manual vs AI. Aturan berikut hanya berlaku bila user sendiri menyebutnya: prompt untuk perbandingan Manual vs AI (assessment) sama sekali tidak boleh memuat solusi atau temuan dari versi manual.
- Standar kode tidak ditulis panjang di prompt bila repo sudah punya CLAUDE.md / `.cursor/rules`. Cukup "Ikuti CLAUDE.md". Jika user bilang repo belum punya rules, tambahkan blok CODING STANDARDS ringkas dari `saasten-apex-standards`.
- Jangan memasukkan data klien asli, PII, credential, atau URL login ke prompt. Pakai placeholder atau data dummy berprefix.
- Agen hanya boleh bekerja di org dev/sandbox. Selalu tulis alias org kerja dan larangan deploy ke org lain.
- Prompt meminta rencana dulu dan menunggu persetujuan sebelum menulis kode.

## Langkah

1. Jalankan langkah 0 (klarifikasi) sampai input wajib lengkap.
2. Pilih varian (di bawah) sesuai jenis pekerjaan.
3. Tulis prompt dalam satu code block. Label blok dalam bahasa Inggris; isi mengikuti bahasa user.
4. Di bawah code block, beri maksimal 3 catatan pendek: apa yang perlu dicek dari hasil agen, dan file yang sebaiknya disembunyikan dengan `.cursorignore` bila ada versi manual.
5. Jika skill ini dijalankan di Cursor atau Claude Code dan file project bisa dibaca, tutup dengan tawaran: "Balas `plan`
   untuk langsung membuat rencana di chat ini, atau salin prompt ke chat baru."
   - Jika user membalas `plan`: pakai prompt tadi sebagai task, baca file dan automation terkait, lalu tulis rencana
     bernomor. **Jangan menulis atau mengubah file sebelum rencana disetujui.**
   - Di Claude app, atau bila file project tidak bisa dibaca, lewati tawaran ini.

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
- Suffix variabel per tipe (Obj, Rec, List, Map, Set, Str, Int, Dec, Dbl, Blob, Bs64, Date, DateTm, Time, ID); boolean is/has; Map <value>By<key>Map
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

Tentukan jenis task dari permintaan user. Pertanyaan klarifikasi di langkah 0 diambil dari kolom "Tanya bila belum jelas";
isi khusus masuk ke prompt hasil. Jenis task mengikuti katalog C5 di dokumen "AI Governance and Playbook Developer".
Skill di kolom "Isi khusus" hanya disebut di prompt bila terpasang di project.

| Jenis task | Tanya bila belum jelas | Isi khusus di prompt |
| --- | --- | --- |
| Trigger Action | Event (BI/BU/BD/AI/AU), kapan berjalan, pengecualian, automation lain di object | TA tipis + `[Name]Service`, idempotent, bulk 200, instruksi record metadata TAF (Object, Context, Order, Bypass); kerangka dari `/saasten-taf` |
| Service class | Pemanggil (TA, Batch, Remote Action; bukan LWC), input/output method, perilaku saat gagal, sharing | Signature method, SOQL statis di luar loop, null/empty check sebelum DML |
| Controller (LWC/VF) | Baca atau ubah data (cacheable), bentuk data ke UI, error ke UI, batas data | `@AuraEnabled`, `with sharing`, logic bisnis LWC/VF di Controller (tidak dipecah ke Service), `AuraHandledException`, LIMIT |
| LWC | Lokasi komponen, read-only/edit, user tanpa akses field, ada logic bisnis (di Controller) | Folder `lwc_[Name]`, target `js-meta.xml`, state loading/kosong/error, refresh setelah simpan, Custom Label, Jest test render/error, Controller sesuai baris di atas; ikuti `/saasten-lwc` |
| Test class | Tambah atau tulis ulang, sumber data test, callout/async, target coverage | Jangan ubah class yang dites; positif, negatif, bulk 200; `Assert.*`; tanpa `SeeAllData` |
| Bug fix | Error/log tersedia, bisa direproduce, file yang boleh diubah, test regresi | Root cause dengan bukti sebelum mengubah apa pun; perubahan minimal; test regresi; ikuti `/saasten-debug` |
| Review kode lama | Mode (review saja / review lalu perbaiki), fokus review | Arahkan ke `/apex-review`; tabel Severity / baris / masalah / usulan |
| OmniStudio | Runtime, komponen, endpoint dan autentikasi, perilaku saat gagal | Minta SPESIFIKASI, bukan JSON/metadata (rujuk `saasten-omnistudio-spec`) |
| Batch / Schedulable | Volume data, batch size, record gagal, jadwal | `Database.getQueryLocator` dengan SOQL statis, logic di Service, DML parsial + catat error; nama `Batch_<Name>` / `Schedule_<Name>` (async lain `Queue_<Name>`) |
| Integrasi callout REST | Sinkron/asinkron, Named Credential, perilaku saat gagal/timeout, contoh JSON | class `REST_<Name>_Callout` (logic bisnis tetap di Service), `callout:[NamaNC]`, timeout, wrapper class, status non-2xx ditangani, `HttpCalloutMock` sukses dan gagal, tanpa callout setelah DML |
| Desain Flow | Before/after-save, entry criteria, automation lain di object, fault path | Minta desain logic (nama `<Object>_TRG_<Event>_<Function>`, `<Object>_SCH_<Function>`, `<Object>_SCR_<Function>`, atau `AL_<Function>`), element berurutan, fault path; jangan minta agen mengedit XML Flow; ikuti `/saasten-flow` |
