# IBUHEBAT — P4K & Buku Kesehatan Ibu dan Anak (KIA) Digital

Aplikasi mobile client berbasis **Flutter (Dart)** — Final Project Mata Kuliah **Perancangan Aplikasi Mobile (CIE516)**, Universitas Esa Unggul.

> **Status Progres Proyek:** **Seluruh layar utama S01–S06 sesuai desain Figma telah diimplementasikan (pure Flutter/Dart SDK tanpa paket pihak ketiga)**. Seluruh data pasien bersifat **fiktif/dummy** (Persona: Ibu Zahra Aulia Putri, NIK `3275015408990001`, No. BPJS `09874434167`).

---

## Anggota Tim — Kelompok 9 PAM (`-1 Roamer`)

Sesuai **Lampiran A Revisi — Lembar Kontrak Kelompok** (Kelas KH001 / Semester 5):

| No | Nama Lengkap | NIM | Peran Utama |
|---|---|---|---|
| 1 | **Shafa Dhiya Raihanah** | `20240801160` | Project Manager & Documentation |
| 2 | **Zahra Aulia Putri** | `20240801371` | UI/UX Designer |
| 3 | **Muhammad Ali Akbar** | `20240801218` | Integration Developer |
| 4 | **Rafdi Muliawan** | `20240801193` | Frontend Developer |

- **Prototype Desain (Figma):** https://www.figma.com/design/EYkzE8yCGrSyrQJi4SVF4c/Untitled?node-id=0-1&p=f&t=556C8sKMqUESbgHX-0

---

## Fitur & Tampilan Sesuai Desain Figma (S01–S06)

- **Fondasi Arsitektur Modular & Tema (`KiaTheme`)**: Palet Pastel Maternal Figma + kontras WCAG 2.1 Level AA (`#B42318`, `#24665E`) serta tema kartu anak adaptif gender (`#83C5BE`, `#E5989B`, `#B8CFB3`).
- **S01 & S01b — Login & Buat Akun KIA**: Validasi NIK 16 digit (retensi input tanpa reset), State Matrix (`Idle`, `Loading`, `Success`, `Error`, `Offline`), 3 chip gender inklusif (`Laki - Laki`, `Perempuan`, `Belum Tahu`), & Auto-Save Draft.
- **S02 — Beranda Dual-Mode**: Segmented toggle `ibu hebat (hamil)` (`32 Minggu`, HPL `15 Sep 2026`, `Slide-to-Call Ambulan`) & `ibu hebat (anak)` (`Multi-Child Sub-Selector`, tema kartu sesuai 3 frame Figma, ringkasan jadwal terdekat & pintasan cepat).
- **S03 — Jadwal Mendatang & Booking Klinik**: Kartu jadwal berpita samping pink/toska sesuai Figma, Form Booking Auto-Fill NIK/BPJS + **Soft-Hold Kuota 3 Menit**, penanganan **Conflict 1-ketukan**, **Offline QR Code**, pratinjau **HL7 FHIR R4 (SATUSEHAT)**, & tombol **Cek Status Server (Idempotent Sync)**.
- **S04 — Pop-up Notifikasi H-1 & Navigasi 4-Tab**: Header personal, ikon lonceng emas dengan badge counter merah, tombol `Tandai sudah dibaca`, & Bottom Navigation Bar 4 menu.
- **S05 — Edukasi dan Tips Terverifikasi Offline**: Kartu thumbnail krem `#F0EBE3` sesuai Figma (`Nutrisi Trimester 3`, `Checklist Tas Bersalin`, `Resep MPASI Pertama si Kecil`), pencarian & filter kategori luring, bookmark artikel, serta **Checklist Tas Bersalin P4K** interaktif.
- **S06 — Profil, Mode Pin View Loket & RBAC 3 Peran**: Avatar melingkar, kartu Golongan Darah & No. BPJS sesuai Figma, dialog **Mode Pin View Loket** ber-QR Offline, toggle **Biometric/PIN App Lock (AES-256)**, simulasi **RBAC 3 Aktor** (`Pasien`, `Admin Loket`, `Tenaga Kesehatan`), & tombol **Logout** berkonfirmasi.

---

## Menjalankan Aplikasi

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
