# Fitur 11: Profil Selera yang Belajar dan Layar Seleraku

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 10.3, 8.7). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 5

## Prasyarat
- Fitur 06, 07, dan 10 selesai

## Tujuan
Profil selera diperbarui otomatis dari aksi pengguna sehingga rekomendasi makin pas.

## Tugas Backend
- Pembaruan `taste_profile` dari aksi: favorit +0.10, rating >= 4 +0.15, rating <= 2 -0.15, lihat detail +0.02, buka rute +0.05; decay kecil; batas 0-1
- Fungsi murni + unit test (naik/turun/batas/decay)
- Hook di endpoint favorit, ulasan, dan events
- Endpoint `GET /users/me/taste-profile` untuk visualisasi

## Tugas Mobile (Flutter)
- Layar 'Seleraku': bar pedas, kuah, manis, gurih, dan jenis masakan teratas
- Tombol edit preferensi dan reset profil

## Cara Menguji
- Beri rating 5 beberapa tempat berkuah, lihat profil dan rekomendasi bergeser
- Reset profil dan cek kembali ke kondisi awal

## Kriteria Selesai
- [ ] Profil berubah sesuai aksi
- [ ] Rekomendasi bergeser terukur
- [ ] Unit test lulus

## Bukti Progress untuk Dosen
- Screenshot Seleraku sebelum dan sesudah beberapa aksi
- Perbandingan top-5 sebelum dan sesudah

## Bahan Artikel (isi hanya hasil nyata)
- Pembaruan profil selera (3.4) dan hasilnya (4.4)

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
