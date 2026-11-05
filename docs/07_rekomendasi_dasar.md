# Fitur 07: Mesin Rekomendasi Dasar (Selera + Jarak + Budget)

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 10, 7 (Rekomendasi)). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 3

## Prasyarat
- Fitur 03, 04, dan 06 selesai

## Tujuan
Backend menghitung rekomendasi dengan content-based filtering (cosine similarity) digabung jarak dan budget, dengan alasan yang bisa dibaca.

## Tugas Backend
- **Langkah 1 (sebelum kode):** tulis `docs/ALGORITHM.md`: rumus skor, vektor fitur, normalisasi, dan contoh perhitungan angka untuk 3 tempat dan 1 profil pengguna. Tunggu persetujuanku.
- Setelah disetujui: modul murni di `backend/src/recommendation/` (`scoringEngine`, `tasteProfile`, `explanationBuilder`)
- Hard filter: tutup, tidak halal (jika dipilih), harga > budget x 1.3, di luar radius, bukan VERIFIED
- Skor selera = cosine similarity; skor jarak (peluruhan Haversine); skor budget
- Bobot dibaca dari `app_config` (default: selera 0.5, jarak 0.25, budget 0.25 untuk versi dasar)
- Endpoint `GET /recommendations?lat=&lng=&budget=&limit=` mengembalikan skor, rincian per komponen, dan alasan
- Unit test minimal 10 kasus (cosine, normalisasi, filter, alasan)

## Tugas Mobile (Flutter)
- (tidak ada)

## Cara Menguji
- Uji unit: `npm test`
- Panggil endpoint dengan dua profil pengguna berbeda dan lokasi sama, bandingkan hasil
- Cocokkan satu perhitungan manual dengan hasil kode

## Kriteria Selesai
- [ ] `ALGORITHM.md` disetujui dan sesuai kode
- [ ] Rekomendasi berbeda untuk profil berbeda
- [ ] Setiap hasil punya alasan teks
- [ ] Unit test lulus

## Bukti Progress untuk Dosen
- Screenshot respons `/recommendations` dengan rincian skor
- Hasil test
- Dokumen `ALGORITHM.md`

## Bahan Artikel (isi hanya hasil nyata)
- Bagian 3.4 artikel: rumus, pseudocode, contoh perhitungan
- Alasan memilih content-based filtering

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
