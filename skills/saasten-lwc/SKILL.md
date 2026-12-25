---
name: saasten-lwc
description: Membuat atau mengubah Lightning Web Component sesuai standar Saasten - lwc_<Name>, logic di Controller, state loading/kosong/error, Custom Label, dan Jest test. Pakai saat task menyentuh file di folder lwc.
---

# Saasten LWC

Rujukan: dokumen "AI Governance and Playbook Developer" Bagian C5.3 dan C5.4, rule `lwc-standards` dan `metadata-naming`.
Untuk Controller, ikuti juga skill `saasten-apex-standards`. Untuk review, pakai skill `apex-review`.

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
- Lokasi komponen: Record Page, App Page, Home, Flow Screen, atau dipanggil komponen lain
- Data yang ditampilkan dan aksi user (read-only, edit inline, form)
- Perilaku untuk user tanpa akses object/field: sembunyikan atau tampilkan pesan
- Logic bisnis yang dibutuhkan (validasi, perhitungan) dan batas jumlah data

## Aturan utama

1. Nama folder `lwc_<Name>`, mis. `lwc_OpportunityList`. Di markup ditulis `<c-lwc_-opportunity-list>`.
2. Business logic di Apex `<Name>Controller` (`with sharing`), tidak di JavaScript dan tidak dipecah ke Service.
3. Setiap komponen yang mengambil data menangani state loading, kosong, dan error.
4. Teks UI lewat Custom Label, bukan hardcode.
5. Pakai base component (`lightning-card`, `lightning-datatable`, `lightning-record-form`) sebelum membuat sendiri.
6. Error dari Apex dikirim sebagai `AuraHandledException` dengan pesan Bahasa Inggris yang aman dibaca user. Jangan
   menampilkan stack trace.
7. Ada Jest test untuk render dan error state, dan test class untuk Controller.

Suffix tipe variabel (`Str`, `List`, dst.) adalah aturan Apex. Untuk JavaScript belum ada standar Saasten: pakai
camelCase biasa. Nama parameter tetap harus sama dengan parameter di Apex.

## Pilih cara ambil data

| Kebutuhan | Pakai |
| --- | --- |
| Tampil atau edit satu record, tanpa logic | `lightning-record-form` / `lightning-record-edit-form`, tanpa Apex |
| Baca field record untuk logic tampilan | `getRecord` dari `lightning/uiRecordApi` |
| Baca data dengan filter atau gabungan object | `@wire` ke Apex `@AuraEnabled(cacheable=true)` |
| Simpan data atau aksi | Panggil Apex `@AuraEnabled` secara imperative, lalu refresh data |

- Method `cacheable=true` tidak boleh melakukan DML.
- Setelah simpan: `refreshApex(this.wiredResult)` untuk data dari Apex, atau `notifyRecordUpdateAvailable` untuk data
  dari `lightning/uiRecordApi`.
- Query di Controller selalu punya `LIMIT` dan mengikuti access mode sesuai versi API (lihat `saasten-apex-standards`).

## Contoh pola

Controller:

```apex
public with sharing class ContactListController {
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContactList(Id accountID) {
        if (accountID == null) {
            return new List<Contact>();
        }
        return [
            SELECT Id, Name, Email
            FROM Contact
            WHERE AccountId = :accountID
            WITH USER_MODE
            ORDER BY Name
            LIMIT 200
        ];
    }
}
```

`lwc_ContactList.js`:

```js
import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getContactList from '@salesforce/apex/ContactListController.getContactList';
import TITLE from '@salesforce/label/c.ContactList_Title';
import EMPTY from '@salesforce/label/c.ContactList_Empty';
import ERROR from '@salesforce/label/c.ContactList_Error';

export default class Lwc_ContactList extends LightningElement {
    @api recordId;
    label = { TITLE, EMPTY, ERROR };
    wiredResult = {};

    @wire(getContactList, { accountID: '$recordId' })
    wiredContactList(result) {
        this.wiredResult = result;
    }

    get contactList() {
        return this.wiredResult.data ?? [];
    }
    get hasError() {
        return Boolean(this.wiredResult.error);
    }
    get isLoading() {
        return !this.wiredResult.data && !this.hasError;
    }
    get isEmpty() {
        return !this.isLoading && !this.hasError && this.contactList.length === 0;
    }

    @api
    refresh() {
        return refreshApex(this.wiredResult);
    }
}
```

`lwc_ContactList.html`:

```html
<template>
    <lightning-card title={label.TITLE}>
        <template lwc:if={isLoading}>
            <lightning-spinner alternative-text={label.TITLE}></lightning-spinner>
        </template>
        <template lwc:elseif={hasError}>
            <p class="slds-p-around_medium slds-text-color_error" data-id="error">{label.ERROR}</p>
        </template>
        <template lwc:elseif={isEmpty}>
            <p class="slds-p-around_medium" data-id="empty">{label.EMPTY}</p>
        </template>
        <template lwc:else>
            <ul class="slds-p-around_medium">
                <template for:each={contactList} for:item="contact">
                    <li key={contact.Id} data-id="contact">{contact.Name}</li>
                </template>
            </ul>
        </template>
    </lightning-card>
</template>
```

`__tests__/lwc_ContactList.test.js`:

```js
import { createElement } from 'lwc';
import Lwc_ContactList from 'c/lwc_ContactList';
import getContactList from '@salesforce/apex/ContactListController.getContactList';

jest.mock(
    '@salesforce/apex/ContactListController.getContactList',
    () => {
        const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
        return { default: createApexTestWireAdapter(jest.fn()) };
    },
    { virtual: true }
);

const CONTACTS = [{ Id: '003000000000001AAA', Name: 'SAAS-TEST-Contact' }];

function createComponent() {
    const element = createElement('c-lwc_-contact-list', { is: Lwc_ContactList });
    element.recordId = '001000000000001AAA';
    document.body.appendChild(element);
    return element;
}

describe('c-lwc_-contact-list', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
    });

    it('shows a spinner while loading', () => {
        const element = createComponent();
        expect(element.shadowRoot.querySelector('lightning-spinner')).not.toBeNull();
    });

    it('renders the records', async () => {
        const element = createComponent();
        getContactList.emit(CONTACTS);
        await Promise.resolve();
        const items = element.shadowRoot.querySelectorAll('[data-id="contact"]');
        expect(items).toHaveLength(1);
        expect(items[0].textContent).toBe('SAAS-TEST-Contact');
    });

    it('shows the empty state', async () => {
        const element = createComponent();
        getContactList.emit([]);
        await Promise.resolve();
        expect(element.shadowRoot.querySelector('[data-id="empty"]')).not.toBeNull();
    });

    it('shows the error state', async () => {
        const element = createComponent();
        getContactList.error();
        await Promise.resolve();
        expect(element.shadowRoot.querySelector('[data-id="error"]')).not.toBeNull();
    });
});
```

## Langkah

1. Jalankan langkah 0 (klarifikasi) sampai input wajib lengkap.
2. Cari komponen serupa, Controller, dan Custom Label yang sudah ada di project. Pakai ulang bila cocok.
3. Tulis rencana singkat: file yang dibuat, cara ambil data, state, dan skenario test. Tunggu persetujuan bila lebih dari
   satu file.
4. Tulis `lwc_<Name>` (html, js, js-meta.xml) dan Jest test. Jika komponen butuh Apex, tulis juga `<Name>Controller` dan
   `<Name>ControllerTest`. Jika cukup dengan base component atau `lightning/uiRecordApi`, jangan membuat Controller.
   Jika Controller yang cocok sudah ada, tambahkan method di sana setelah disetujui user.
5. Jalankan `npm run test:unit` atau `npx sfdx-lwc-jest`, lalu test Apex di org dev. Laporkan hasil asli.
6. Tulis langkah manual: Custom Label yang harus dibuat, akses Apex class di permission set, dan penempatan di page.

## Definition of Done

- [ ] Nama `lwc_<Name>` dan `<Name>Controller`; target `js-meta.xml` sesuai lokasi
- [ ] State loading, kosong, dan error tampil benar
- [ ] Logic bisnis di Controller, bukan di JavaScript
- [ ] Data di-refresh setelah simpan
- [ ] Teks UI lewat Custom Label
- [ ] User tanpa akses object/field melihat pesan yang jelas, bukan halaman rusak
- [ ] Input dan tombol punya label yang terbaca screen reader **(Usulan)**
- [ ] Jest test render dan error state; test class Controller positif dan negatif
