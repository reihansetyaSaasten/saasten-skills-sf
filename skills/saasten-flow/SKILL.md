---
name: saasten-flow
description: Mendesain dan mereview Salesforce Flow sesuai standar Saasten - penamaan, entry criteria, fault path, dan cek bentrok dengan Trigger Action. Pakai saat user butuh desain Flow baru atau review Flow yang sudah ada.
---

# Saasten Flow

Tujuan: menghasilkan desain yang bisa langsung dibangun di Flow Builder, atau laporan review Flow yang sudah ada.

Rujukan: dokumen "AI Governance and Playbook Developer" Bagian B2, B4.4, dan C5.11, serta rule `metadata-naming`.
Bagian bertanda **(Usulan)** belum menjadi standar resmi Saasten. Jika project punya aturan sendiri, ikuti project.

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

**Input wajib skill ini:**
- Mode: desain atau review
- Object, pemicu (dibuat, diubah, terjadwal, tombol/layar), dan kondisi kapan Flow berjalan
- Hasil yang diharapkan dan kasus yang harus dilewati
- Perilaku saat gagal: tampilkan error ke user, kirim notifikasi, atau catat
- Automation lain di object yang sama (Flow, TA class), atau izin untuk mengeceknya

## Aturan utama

1. Jangan menulis atau mengedit XML Flow. AI membuat desain dan review; Flow dibangun manusia di Flow Builder. Membaca
   XML hasil retrieve untuk review boleh.
2. Automation record-triggered hanya Flow atau Trigger Action. Satu perubahan field yang sama tidak diotomasi di keduanya.
3. Tidak ada Get, Create, Update, atau Delete Records di dalam Loop. Kumpulkan ke collection, proses sekali di luar loop.
4. Entry criteria ketat: Flow hanya jalan saat field yang relevan berubah.
5. Setiap element yang mengakses data atau memanggil Apex/sistem eksternal punya fault path.
6. Tidak ada ID, URL, atau nama user hardcode. Pakai Custom Metadata, Custom Label, atau query berdasarkan DeveloperName.
7. Aman untuk 200 record sekaligus dan untuk update berulang.

## Penamaan

| Tipe | Pattern | Contoh |
| --- | --- | --- |
| Screen Flow | `<Object>_SCR_<Function>` | `Opp_SCR_UploadBADoc` |
| Record-Triggered Flow | `<Object>_TRG_<Event>_<Function>` | `Opp_TRG_AU_NotifyOwner` |
| Schedule-Triggered Flow | `<Object>_SCH_<Function>` | `Contact_SCH_SendBirthdayEmails` |
| Autolaunched Flow | `AL_<Function>` | `AL_OwnerRecordIsChanged` |

- `<Object>` memakai alias object (mis. `Opp`). `<Event>`: `BI`, `BU`, `BD`, `AI`, `AU`.
- Before-save = `B*`, after-save = `A*`.
- Pemicu "created or updated" belum punya kode di standar Saasten. Tanyakan ke user; jangan mengarang kode baru.
- Nama element dan variabel di dalam Flow belum diatur. **(Usulan)** Pakai kata kerja + objek yang jelas, mis.
  `Get_Active_Contacts`, `Update_Related_Orders`, dan isi Description di setiap element penting.

## Flow atau Trigger Action? (Usulan)

| Kondisi | Pilihan |
| --- | --- |
| Object sudah punya automation utama di salah satu sisi | Ikuti sisi itu supaya urutan jalan mudah dilacak |
| Isi field di record yang sama, logic sederhana | Before-save Flow |
| Buat/ubah sedikit record terkait, kirim notifikasi | After-save Flow |
| Butuh Map, agregasi, logic bercabang banyak, atau volume besar | Trigger Action + Service |
| Butuh kontrol transaksi (savepoint, partial success) | Trigger Action + Service |
| Terjadwal dengan volume besar | `Batch_<Name>` + `Schedule_<Name>` |

Jika Trigger Action lebih cocok, katakan dengan alasannya dan arahkan ke skill `saasten-taf`.

## Mode Desain: langkah

1. Jalankan langkah 0 (klarifikasi) sampai input wajib lengkap.
2. Cek automation lain di object: `force-app/**/flows/*`, `TA_*_<ObjectAlias>_*`, dan file trigger. Jika project tidak
   bisa dibaca, minta user mengecek Flow Trigger Explorer.
3. Nilai apakah Flow pilihan yang tepat memakai tabel di atas.
4. Tulis desain dengan struktur di bawah.

### Struktur desain

**Ringkasan**: nama Flow, tipe, object, pemicu, tujuan bisnis, dan alasan before-save atau after-save.

**Entry criteria**: kondisi lengkap dan pilihan "only when a record is updated to meet the condition requirements" atau
formula dengan `$Record__Prior`.

**Variabel**
| Nama | Tipe | Collection | Dipakai untuk |
| --- | --- | --- | --- |

**Element berurutan**
| # | Element | Jenis | Isi / kondisi | Lanjut ke | Fault path |
| --- | --- | --- | --- | --- | --- |

**Penanganan gagal**: apa yang dilihat user, siapa yang diberi tahu. Untuk membatalkan save di record-triggered Flow,
pakai element Custom Error dengan pesan Bahasa Inggris.

**Urutan jalan**: posisi terhadap Flow lain (Trigger Order di Flow Trigger Explorer) dan terhadap TA class di object itu.

**Skenario uji**
| # | Skenario | Data (dummy) | Hasil yang diharapkan |
| --- | --- | --- | --- |

Minimal: kondisi terpenuhi, tidak terpenuhi, update ulang tanpa perubahan field, 200 record sekaligus, dan gagal.

**Langkah manual**: aktivasi, Custom Label/Metadata yang harus dibuat, dan akses user untuk Screen Flow.

## Mode Review: langkah

1. Baca Flow dari file `.flow-meta.xml` hasil retrieve, screenshot, atau deskripsi user. Sebutkan bagian yang tidak
   terlihat.
2. Cek terhadap checklist, lalu laporkan: Severity (Critical/High/Medium/Low) | element | masalah | bukti | usulan.
3. Temuan yang belum pasti ditulis "perlu dicek" beserta cara memverifikasinya.

- [ ] Nama sesuai pola; Description Flow terisi
- [ ] Tidak ada akses data di dalam Loop
- [ ] Entry criteria ketat; tidak jalan ulang saat field relevan tidak berubah
- [ ] Update field record sendiri memakai before-save, bukan after-save + Update Records
- [ ] Fault path di setiap element data, Apex action, dan callout
- [ ] Hasil Get Records yang kosong ditangani sebelum dipakai
- [ ] Get Records punya filter dan hanya mengambil yang dibutuhkan
- [ ] Tidak ada ID atau URL hardcode
- [ ] Tidak bentrok dengan Flow atau TA class lain di object dan field yang sama
- [ ] Screen Flow: konteks jalan (user atau system) sesuai kebutuhan akses data
- [ ] Hanya versi yang benar yang aktif

Jangan mengubah file Flow. Usulan perbaikan ditulis sebagai langkah di Flow Builder.
