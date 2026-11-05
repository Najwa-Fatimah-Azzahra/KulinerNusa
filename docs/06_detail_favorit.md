# Fitur 06: Detail Tempat, Favorit, dan Riwayat Aksi

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 8.4, 8.8, 7 (Favorites)). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 2

## Prasyarat
- Fitur 04 dan 05 selesai

## Tujuan
Pengguna melihat detail tempat, menyimpan favorit, membuka rute, dan aksinya tercatat untuk pembelajaran selera.

## Tugas Backend
- Endpoint `GET /favorites`, `PUT/DELETE /favorites/:placeId`
- `POST /events` (VIEW, ROUTE_OPENED) dan `GET /history`
- `POST /places/:id/report` dan tabel `reports`
- Test kepemilikan: favorit hanya milik pengguna sendiri

## Tugas Mobile (Flutter)
- Layar detail: foto (placeholder jika kosong), jam buka + status buka/tutup, harga, rating, menu andalan, tag
- Tombol favorit, buka rute di Google Maps (deep link), pesan GoFood/GrabFood (deep link, fallback web), lapor tempat
- Catat VIEW saat detail dibuka dan ROUTE_OPENED saat rute dibuka
- Layar Favorit dan Riwayat

## Cara Menguji
- Simpan dan hapus favorit, cek di Swagger dan aplikasi
- Buka rute dan pastikan Google Maps terbuka dengan tujuan benar
- Cek tabel `user_events` terisi

## Kriteria Selesai
- [ ] Detail, favorit, deep link, dan riwayat berfungsi
- [ ] Aksi tercatat di `user_events`

## Bukti Progress untuk Dosen
- Screenshot detail, favorit, riwayat
- Cuplikan `user_events` di Prisma Studio

## Bahan Artikel (isi hanya hasil nyata)
- Penjelasan deep link sebagai integrasi ekosistem
- Use case: kelola favorit

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
