---
name: saasten-debug
description: Mencari akar masalah error Salesforce dari pesan error, debug log, atau perilaku yang salah, lalu mengusulkan perbaikan minimal dan test regresi. Pakai saat ada bug, exception, governor limit, atau test yang gagal.
---

# Saasten Debug

Tujuan: menemukan akar masalah dengan bukti sebelum mengubah apa pun, lalu memperbaikinya sekecil mungkin.

Rujukan: dokumen "AI Governance and Playbook Developer" Bagian A4 (klasifikasi data), B2, dan C5.6. Perbaikan kode
mengikuti skill `saasten-apex-standards`, `saasten-lwc`, atau `saasten-flow`.

## 0. Bersihkan data dulu (wajib)

Debug log bisa memuat data pelanggan dan token. Data Restricted tidak boleh masuk ke AI, jadi pembersihan dilakukan
**user di editor sebelum log ditempel atau dilampirkan**.

Jika user baru akan mengirim log, beri daftar ini. Find & Replace di VS Code / Cursor, mode regex aktif:

| Yang dicari | Regex | Ganti dengan |
| --- | --- | --- |
| Email / username | `[\w.+-]+@[\w-]+\.[\w.-]+` | `<EMAIL>` |
| NIK (16 digit) | `\b\d{16}\b` | `<NIK>` |
| Nomor HP Indonesia | `(?<![\w.])\+?(?:62)?0?8\d{7,11}\b` | `<MSISDN>` |
| ID record Salesforce | `\b(?=(?:[a-zA-Z]*\d){3})[a-zA-Z0-9]{15}(?:[a-zA-Z0-9]{3})?\b` | `<ID>` |

- Nama orang, alamat, dan token tidak bisa dicari dengan regex. Periksa manual, terutama baris `USER_DEBUG`,
  `VARIABLE_ASSIGNMENT`, dan isi callout.
- Jika hubungan antar record penting, ganti ID yang sama dengan label yang sama, mis. `ID_ACCOUNT_A`.
- Cukup kirim potongan di sekitar error ditambah bagian `LIMIT_USAGE_FOR_NS`, bukan seluruh log.
- Jika log yang diterima ternyata memuat data Restricted, berhenti. Jangan mengulang isinya. Minta versi bersih dan
  ingatkan pelaporan sesuai Bagian A6.

## 1. Kumpulkan konteks

Ajukan hanya yang belum diketahui dan menentukan arah, sekaligus dalam satu tabel (# | Pertanyaan | Opsi |
Rekomendasi), maksimal 5:

- Pesan error lengkap, dan di mana munculnya (UI, test, batch, integrasi)
- Perilaku yang diharapkan dan yang terjadi
- Bisa direproduce atau tidak, dengan langkah, user/profile, dan jumlah record
- Sejak kapan, dan apa yang berubah sebelumnya (deploy, konfigurasi, versi API, data)
- Org: dev atau sandbox. Agen tidak mengakses UAT dan Production; untuk masalah di sana, minta user mengambil lognya

Jika error dan filenya sudah jelas, langsung ke langkah 2.

## 2. Cari akar masalah

1. Tentukan titik masuk transaksi: `CODE_UNIT_STARTED` (trigger, LWC, batch, Flow).
2. Cari `EXCEPTION_THROWN` atau `FATAL_ERROR` **pertama**. Error berikutnya sering hanya akibat.
3. Telusuri stack trace ke class milik project, melewati class framework (`MetadataTriggerHandler`).
4. Baca `LIMIT_USAGE_FOR_NS`: limit mana yang habis atau hampir habis.
5. Cek automation lain yang ikut jalan di transaksi yang sama: Flow, TA class, validation rule, managed package.
6. Buat maksimal 3 hipotesis, urut dari yang paling mungkin:

| # | Hipotesis | Bukti yang mendukung | Bukti yang melemahkan | Cara membuktikan |
| --- | --- | --- | --- | --- |

7. Buktikan dulu: test yang mereproduksi bug, Anonymous Apex dengan data dummy di org dev, atau baris log yang jelas.
   Jika belum terbukti, tulis "belum terbukti" dan sebutkan data yang dibutuhkan. Jangan menebak.

### Gejala yang sering muncul

| Gejala | Yang dicek dulu |
| --- | --- |
| `Too many SOQL queries: 101` | SOQL di loop, atau beberapa automation di object yang sama |
| `Too many DML statements: 151` | DML di loop, termasuk di method yang dipanggil dari loop |
| `Apex CPU time limit exceeded` | Loop bersarang, automation yang saling memicu |
| `Attempt to de-reference a null object` | `Map.get()` tanpa cek null, field yang tidak di-query |
| `List has no rows for assignment to SObject` | Query ke satu record tanpa hasil; di API 67 ke atas cek juga akses user |
| `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY` | Error asli ada di trigger atau Flow object tersebut; baca pesan di dalamnya |
| `UNABLE_TO_LOCK_ROW` | Proses paralel mengubah record induk yang sama |
| `MIXED_DML_OPERATION` | DML object setup (mis. User) dan non-setup dalam satu transaksi |
| Data tidak muncul atau tidak tersimpan, tanpa error | Sharing, FLS, dan access mode setelah `apiVersion` naik ke 67 |
| Trigger Action tidak jalan | Record metadata (object di field event yang benar, nama class, Bypass), event di deklarasi trigger |
| Test lulus di dev, gagal di org lain | Data atau konfigurasi org, record metadata belum ikut deploy, urutan automation |

## 3. Usulkan perbaikan

- Perubahan sekecil mungkin yang menyelesaikan akar masalah. Refactor di luar itu ditulis terpisah sebagai saran.
- Jangan menutupi gejala: tidak menelan exception dengan `catch` kosong, tidak menghapus assertion, tidak menaikkan
  limit dengan memindahkan ke async tanpa alasan.
- Tampilkan rencana dan file yang akan diubah. **Tunggu persetujuan sebelum mengubah file.**
- Sertakan test regresi yang gagal sebelum perbaikan dan lulus sesudahnya.

## 4. Laporan

```
MASALAH: [apa yang gagal dan dampaknya]
LOKASI: [class/Flow, method, baris]
AKAR MASALAH: [penyebab, bukan gejala] (terbukti / belum terbukti)
BUKTI: [baris log, hasil test, atau query]
PERBAIKAN: [perubahan minimal, daftar file]
TEST REGRESI: [nama method dan skenario]
HASIL TEST: [hasil asli, atau "belum dijalankan"]
RISIKO: [automation atau data lain yang terpengaruh]
```

Jika data yang sudah tersimpan ikut rusak, sebutkan. Perbaikan data adalah langkah terpisah dan butuh persetujuan.
