# Fitur 12: Dashboard Admin

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 8.10, 7 (Admin)). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 5

## Prasyarat
- Fitur 04 dan 10 selesai

## Tujuan
Admin mengelola tempat, verifikasi, moderasi, melengkapi atribut kategori makanan, dan melihat statistik.

## Tugas Backend
- `GET /admin/stats`
- `GET /admin/places/pending`, `PATCH /admin/places/:id/verify|reject`
- `GET /admin/places/untagged` dan `PATCH /admin/places/:id/tags` (kuah, dingin, hangat, berat, ringan, pedas, manis, gurih, waktu cocok, harga, menu)
- `GET /admin/reports`, `PATCH /admin/reports/:id/resolve`, `PATCH /admin/reviews/:id/hide`
- `GET/PUT /admin/config` (bobot skor, aturan cuaca) dengan validasi jumlah bobot
- Semua dilindungi role ADMIN + test 403

## Tugas Mobile (Flutter)
- Area admin (hanya role ADMIN): ringkasan statistik, daftar tempat + form tambah/ubah
- Antrean verifikasi dan antrean 'Perlu dilengkapi' dengan form cepat dan tombol 'Simpan dan lanjut'
- Moderasi laporan dan ulasan, layar bobot skor, UI import CSV (preview dan commit)

## Cara Menguji
- Login admin, verifikasi tempat PENDING, pastikan tempat baru muncul di rekomendasi
- Login USER dan coba akses endpoint admin (harus 403)
- Ubah bobot dan lihat pengaruh pada rekomendasi

## Kriteria Selesai
- [ ] Seluruh fungsi admin bekerja
- [ ] User biasa tidak bisa mengakses
- [ ] Hanya tempat VERIFIED muncul di rekomendasi

## Bukti Progress untuk Dosen
- Screenshot dashboard, antrean, moderasi
- Rekaman layar alur verifikasi

## Bahan Artikel (isi hanya hasil nyata)
- Use case admin
- Bagian peran dan hak akses

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
