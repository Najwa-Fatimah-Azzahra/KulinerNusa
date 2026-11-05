# Fitur 04: API Tempat dan Import CSV

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 6 (places), 7 (Places), 9.1). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 2

## Prasyarat
- Fitur 02 selesai
- `data/Data_Tempat_KulinerNusa_Terisi.csv` ada di folder proyek

## Tujuan
Backend menyediakan data tempat (CRUD, filter, pencarian, radius) dan data awal dimasukkan lewat import CSV.

## Tugas Backend
- Endpoint `GET /places` dengan filter: city, type, cuisine, halal, priceMin/Max, openNow, ratingMin, q, lat, lng, radiusKm, sort, page, limit (Haversine + bounding box)
- `GET /places/:id`; `POST /places` (USER = PENDING, ADMIN = VERIFIED); `PATCH/DELETE` khusus admin
- Fungsi `isOpenNow` (zona waktu Asia/Jakarta, hari tutup, jam lewat tengah malam)
- `prisma/seed.ts` dan endpoint admin `POST /admin/import/csv` mode preview (validasi + daftar baris error) lalu commit, idempotent (nama + kota + kedekatan koordinat)
- Konversi: ya/tidak jadi boolean, jenis masakan dan menu jadi array, hari tutup jadi array; baris `[Contoh]` ditandai
- Index database sesuai Bagian 6, test untuk filter radius, openNow, dan import

## Tugas Mobile (Flutter)
- (tidak ada)

## Cara Menguji
- Jalankan seed, cek jumlah tempat per kota (Surabaya, Sidoarjo, Gresik)
- Uji `GET /places` dengan berbagai kombinasi filter di Swagger
- Import CSV dua kali dan pastikan tidak ada duplikat

## Kriteria Selesai
- [ ] Data CSV masuk ke database lengkap dengan atribut
- [ ] Filter dan pencarian berfungsi gabungan
- [ ] Import tidak membuat duplikat
- [ ] Test backend lulus

## Bukti Progress untuk Dosen
- Screenshot Swagger hasil filter
- Tabel jumlah data per kota/tipe
- Link commit

## Bahan Artikel (isi hanya hasil nyata)
- Penjelasan sumber dan komposisi data
- Tabel endpoint tempat untuk `docs/API.md`

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
