# Fitur 05: Jelajah Peta, Filter, dan Pencarian

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 8.3, 7 (Places)). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 2

## Prasyarat
- Fitur 04 selesai
- Google Maps SDK API key (dibatasi package name + SHA-1)

## Tujuan
Pengguna melihat tempat di peta sekitar lokasinya, memfilter, dan mencari.

## Tugas Backend
- (tidak ada)

## Tugas Mobile (Flutter)
- Layar peta (google_maps_flutter) dengan penanda dari `GET /places` sesuai area peta/radius 1-10 km
- Bottom sheet filter: jenis masakan, harga, halal, jarak, buka sekarang, tipe, rating, kota
- Pencarian teks (nama tempat atau menu) dengan debounce
- Kartu ringkas saat penanda diketuk, tombol 'cari di area ini'
- State loading, kosong, dan error; key peta tidak ditulis di repo

## Cara Menguji
- Jalankan di emulator/HP dan cek penanda muncul di tiga kota
- Kombinasikan beberapa filter dan pastikan hasil sesuai
- Matikan internet dan cek pesan error

## Kriteria Selesai
- [ ] Peta menampilkan tempat dari API sendiri
- [ ] Filter gabungan dan pencarian berfungsi
- [ ] Tidak ada API key di repo

## Bukti Progress untuk Dosen
- Screenshot peta, filter, hasil pencarian
- Rekaman layar singkat

## Bahan Artikel (isi hanya hasil nyata)
- Rancangan antarmuka peta
- Integrasi Google Maps SDK

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
