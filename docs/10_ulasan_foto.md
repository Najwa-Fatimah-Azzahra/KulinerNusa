 # Fitur 10: Ulasan dan Foto

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 8.6, 7 (Reviews), 12). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 5

## Prasyarat
- Fitur 04 dan 06 selesai

## Tujuan
Pengguna menulis ulasan dengan rating dan foto, rating rata-rata tempat diperbarui otomatis.

## Tugas Backend
- Endpoint `GET /places/:id/reviews`, `POST/PATCH/DELETE` ulasan, `POST /reviews/:id/report`
- Satu ulasan per pengguna per tempat (unique)
- Upload dengan multer: jpeg/png/webp, maks 2 MB, nama file acak, maks 3 foto, serve statis aman
- Perbarui `ratingAvg` dan `ratingCount` dalam transaksi
- Hanya pemilik yang boleh mengubah/menghapus ulasannya
- Test: duplikat ulasan, ukuran file, otorisasi

## Tugas Mobile (Flutter)
- Layar tulis/edit ulasan: rating bintang, komentar, pilih sampai 3 foto (kompres sebelum upload)
- Daftar ulasan di detail tempat dengan foto
- Tombol laporkan ulasan

## Cara Menguji
- Kirim ulasan dengan foto, cek rating rata-rata tempat berubah
- Coba upload file bukan gambar atau > 2 MB (harus ditolak)
- Coba ubah ulasan pengguna lain (harus 403)

## Kriteria Selesai
- [ ] Ulasan dan foto tersimpan dan tampil
- [ ] Rating rata-rata benar
- [ ] Validasi upload dan otorisasi berfungsi

## Bukti Progress untuk Dosen
- Screenshot tulis ulasan dan daftar ulasan
- Cuplikan Swagger upload

## Bahan Artikel (isi hanya hasil nyata)
- Keamanan upload
- Use case: memberi ulasan

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
