# IBUHEBAT — P4K & Buku Kesehatan Ibu dan Anak (KIA) Digital

Aplikasi mobile client berbasis **Flutter (Dart)** — Final Project Mata Kuliah **Perancangan Aplikasi Mobile (CIE516)**, Universitas Esa Unggul.

> **Status Progres Proyek:** **~40% (Tahap Milestone 7 — Fondasi Arsitektur, Autentikasi S01/S01b, Beranda Dual-Mode S02, & Notifikasi H-1 S04)**. Seluruh data pasien bersifat **fiktif/dummy** (Persona: Ibu Zahra Aulia Putri, NIK `3275015408990001`, No. BPJS `09874434167`).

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
- **Laporan Final Project M7:** [`docs/Kelompok09_CIE516_M7_Healthcare.pdf`](docs/Kelompok09_CIE516_M7_Healthcare.pdf)

---

## Status Implementasi (~40%)

### Sudah Diimplementasikan (40%)
- **Fondasi Arsitektur Modular & Tema (`KiaTheme`)**: Palet Pastel Maternal Figma + kontras WCAG 2.1 Level AA (`#B42318`, `#24665E`).
- **Model Domain & State Controller (`KiaStateController`)**: Model profil, Multi-Child, Slot/Booking (dengan skema FHIR R4), Soft-Hold 3 menit, UUID Idempotency Key, & Offline Sync.
- **S01 & S01b — Login & Buat Akun KIA**: Validasi NIK 16 digit (retensi input tanpa reset), State Matrix (`Idle`, `Loading`, `Success`, `Error`, `Offline`), 3 chip gender inklusif (`Laki - Laki`, `Perempuan`, `Belum Tahu`), & Auto-Save Draft.
- **S02 — Beranda Dual-Mode**: Segmented toggle `ibu hebat (hamil)` (`32 Minggu`, HPL `15 Sep 2026`, `Slide-to-Call Ambulan`) & `ibu hebat (anak)` (`Multi-Child Sub-Selector`, `9 Bulan — Fase Aktif Merangkak`).
- **S04 — Pop-up Notifikasi H-1 & Navigasi 4-Tab**: Header personal, ikon lonceng emas dengan badge counter merah, tombol `Tandai sudah dibaca`, & Bottom Navigation Bar.

### Dalam Pengembangan — Tahap M8–M9 (60% Tersisa)
- **S03 — Layar Jadwal Mendatang & Form Booking Klinik** *(placeholder WIP saat ini)*: Kalender faskes, Form Auto-Fill NIK/BPJS, dialog Conflict 1-ketukan, & Offline QR Code.
- **S05 — Pustaka Edukasi & Tips Terverifikasi Offline** *(placeholder WIP saat ini)*: Artikel kesehatan & SQLite cache lokal.
- **S06 — Profil Lengkap, Pin View Loket & RBAC 3 Peran** *(saat ini profil dasar + Logout)*: Enkripsi `FlutterSecureStorage` AES-256, Mode Pin View, Biometric/PIN App Lock, & integrasi `SCHEDULE_EXACT_ALARM` + FCM.

---

## Menjalankan Aplikasi

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
