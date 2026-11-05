# Fitur 08: Beranda Rekomendasi dan 'Makan Apa Hari Ini?'

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 8.2, 8.5, 7 (Rekomendasi)). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 3

## Prasyarat
- Fitur 07 selesai

## Tujuan
Beranda menampilkan rekomendasi dan alasan; fitur 'Makan Apa Hari Ini' memberi 3 pilihan sesuai budget plus tombol Acak.

## Tugas Backend
- `POST /recommendations/what-to-eat` (3 terbaik sesuai budget dan jumlah orang)
- `POST /recommendations/random` (acak berbobot dari kandidat teratas, bukan acak murni)
- Test: Acak hanya memilih dari kandidat lolos filter

## Tugas Mobile (Flutter)
- Beranda: kartu rekomendasi (foto, nama, jarak, perkiraan waktu tempuh, harga, rating, status buka, alasan), pull-to-refresh, bagian 'Dekat kamu' dan 'Favoritmu'
- Layar 'Makan Apa Hari Ini': input budget, jumlah orang, preferensi cepat, hasil 3 tempat, tombol Acak dengan animasi singkat
- Navigasi bawah: Beranda, Jelajah, Makan Apa, Favorit, Profil

## Cara Menguji
- Ubah budget dan lokasi, hasil harus berubah
- Tekan Acak berkali-kali, hasil bervariasi tetapi tetap sesuai budget
- Pengguna baru tanpa riwayat tetap mendapat rekomendasi (cold start)

## Kriteria Selesai
- [ ] Beranda dan Makan Apa Hari Ini berfungsi dengan data API
- [ ] Alasan rekomendasi tampil
- [ ] Acak sesuai budget

## Bukti Progress untuk Dosen
- Screenshot beranda dan hasil Makan Apa Hari Ini
- Rekaman layar singkat

## Bahan Artikel (isi hanya hasil nyata)
- Hasil implementasi algoritma (bagian 4.2)
- Activity diagram alur rekomendasi

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
