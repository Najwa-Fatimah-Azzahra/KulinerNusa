# URUTAN PROMPT PER FITUR: KulinerNusa

Gunakan file-file ini **satu per satu**, berurutan. Setiap file adalah satu langkah progres yang bisa dilaporkan ke dosen (ada bukti: screenshot, hasil uji, commit).

## Cara Pakai di Antigravity

1. Taruh semua file ini di folder `prompts/` pada proyek, bersama `KulinerNusa_Prompt_v2.md` dan `data/Data_Tempat_KulinerNusa_Terisi.csv`.
2. Kirim: `Baca KulinerNusa_Prompt_v2.md, lalu baca prompts/01_setup_monorepo.md. Rangkum rencanamu dulu tanpa menulis kode, lalu tunggu persetujuanku.`
3. Setelah rencana disetujui: `Kerjakan sesuai prompts/01_setup_monorepo.md. Backend dulu, tunjukkan hasil uji, tunggu konfirmasi, baru mobile.`
4. Cek hasil, commit ke GitHub, lalu lanjut ke file berikutnya.
5. Jangan gabungkan dua fitur dalam satu sesi.

## Daftar Fitur dan Jadwal

| No | File | Fitur | Minggu | Status |
|---|---|---|---|---|
| 01 | `01_setup_monorepo.md` | Setup Monorepo, Database, dan Kerangka Backend | Minggu 1 | ☐ |
| 02 | `02_auth_jwt.md` | Autentikasi JWT (Register, Login, Refresh, Role) | Minggu 1 | ☐ |
| 03 | `03_onboarding_profil.md` | Onboarding Preferensi dan Profil Pengguna | Minggu 2 | ☐ |
| 04 | `04_places_api_csv.md` | API Tempat dan Import CSV | Minggu 2 | ☐ |
| 05 | `05_peta_jelajah.md` | Jelajah Peta, Filter, dan Pencarian | Minggu 2 | ☐ |
| 06 | `06_detail_favorit.md` | Detail Tempat, Favorit, dan Riwayat Aksi | Minggu 2 | ☐ |
| 07 | `07_rekomendasi_dasar.md` | Mesin Rekomendasi Dasar (Selera + Jarak + Budget) | Minggu 3 | ☐ |
| 08 | `08_beranda_makan_apa.md` | Beranda Rekomendasi dan 'Makan Apa Hari Ini?' | Minggu 3 | ☐ |
| 09 | `09_cuaca_konteks.md` | Rekomendasi Kontekstual (Cuaca + Waktu Makan) | Minggu 4 | ☐ |
| 10 | `10_ulasan_foto.md` | Ulasan dan Foto | Minggu 5 | ☐ |
| 11 | `11_profil_selera_belajar.md` | Profil Selera yang Belajar dan Layar Seleraku | Minggu 5 | ☐ |
| 12 | `12_admin_dashboard.md` | Dashboard Admin | Minggu 5 | ☐ |
| 13 | `13_import_places_api.md` | Import dari Google Places API | Minggu 5 (pangkas jika waktu mepet) | ☐ |
| 14 | `14_notifikasi_lokal.md` | Notifikasi Lokal Jam Makan | Minggu 5 (pangkas jika waktu mepet) | ☐ |
| 15 | `15_deploy_dokumentasi.md` | Deploy, Pengujian Akhir, dan Dokumentasi | Minggu 6 sampai 7 | ☐ |

## Aturan Selama Pengerjaan

- Dilarang Firebase/Supabase. Kalau Antigravity menyarankannya, tolak dan rujuk Bagian 1 `KulinerNusa_Prompt_v2.md`.
- Satu fitur = satu atau beberapa commit dengan pesan jelas (contoh: `feat(auth): add JWT login and refresh`).
- Setelah tiap fitur, kumpulkan **bukti progres** (screenshot, rekaman layar, hasil test, link commit) di folder `docs/progress/` dan beri tanggal.
- Jika waktu mepet, pangkas dalam urutan: fitur 13, fitur 14, pengaturan bobot admin (bagian fitur 12), multi-foto ulasan (fitur 10).
- Fitur inti yang tidak boleh dipangkas: 01-09, 10 (versi sederhana), 11, 12 (verifikasi dan penandaan), 15.

## Template Laporan Progres untuk Dosen (satu halaman per fitur)

```
Fitur      : (nama fitur)
Tanggal    : 
Yang selesai: 
Bukti       : (screenshot / link commit)
Kendala    : 
Rencana berikutnya: 
```

## Template Pesan Commit

`feat(<modul>): <ringkas>` untuk fitur, `fix(<modul>): <ringkas>` untuk perbaikan, `docs: <ringkas>` untuk dokumentasi, `test(<modul>): <ringkas>` untuk pengujian.
