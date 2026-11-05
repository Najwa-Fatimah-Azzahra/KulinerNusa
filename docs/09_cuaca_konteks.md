# Fitur 09: Rekomendasi Kontekstual (Cuaca + Waktu Makan)

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 10.2, 11, 7 (Cuaca)). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 4

## Prasyarat
- Fitur 07 dan 08 selesai
- OpenWeather API key (di `.env` backend)

## Tujuan
Rekomendasi menyesuaikan cuaca dan waktu makan, dan ini menjadi pembeda utama aplikasi.

## Tugas Backend
- Service OpenWeather di backend + cache 10 menit per grid koordinat + fallback jika gagal
- `GET /weather` dan `GET /context` (cuaca + waktu makan turunan, zona Asia/Jakarta)
- Aturan cuaca di `app_config.weatherRules` (hujan: naikkan kuah/hangat; panas >= 32°C: naikkan dingin/minuman)
- `skorCuaca` dan `skorWaktu`; bobot default selera 0.35, cuaca 0.20, waktu 0.15, jarak 0.15, budget 0.15
- `explanationBuilder` memuat alasan cuaca dan waktu
- **Mode demo:** header/toggle admin untuk mensimulasikan cuaca dan jam
- Unit test aturan cuaca, rentang jam, dan fallback tanpa cuaca
- Skrip evaluasi: profil simulasi x konteks (hujan siang, panas sore, malam), simpan tabel top-5 ke `docs/TESTING.md`

## Tugas Mobile (Flutter)
- Header konteks di beranda: ikon cuaca, suhu, sapaan waktu
- Tampilkan alasan baru ('Hujan dan jam makan siang, ...')
- Pesan jelas jika cuaca tidak tersedia

## Cara Menguji
- Aktifkan mode demo: ubah cuaca hujan lalu panas, hasil rekomendasi harus berbeda masuk akal
- Matikan koneksi OpenWeather (key salah) dan pastikan rekomendasi tetap jalan
- Jalankan skrip evaluasi dan baca tabelnya

## Kriteria Selesai
- [ ] Cuaca dan waktu memengaruhi skor secara terukur
- [ ] Alasan menyebut faktor kontekstual
- [ ] Fallback bekerja
- [ ] Mode demo berfungsi
- [ ] Tabel evaluasi tersimpan

## Bukti Progress untuk Dosen
- Screenshot beranda saat hujan vs panas
- Tabel evaluasi di `TESTING.md`
- Rekaman layar mode demo

## Bahan Artikel (isi hanya hasil nyata)
- Inti kontribusi: rekomendasi sadar konteks
- Tabel hasil evaluasi (bagian 4.4)
- Integrasi OpenWeather

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
