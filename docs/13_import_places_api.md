# Fitur 13 (Opsional): Import dari Google Places API

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 9.2). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 5 (pangkas jika waktu mepet)

## Prasyarat
- Fitur 12 selesai
- Google Places API key + billing aktif (di `.env` backend)

## Tujuan
Admin memperbanyak data tempat otomatis per kota dan kata kunci, lalu melengkapinya lewat antrean.

## Tugas Backend
- `POST /admin/import/places-api` (city, keywords[]): Text/Nearby Search dengan field mask minimal, pagination, batas permintaan per sesi/hari
- Mode preview lalu commit; deteksi duplikat via `googlePlaceId` dan kedekatan nama + koordinat
- Simpan sebagai `source=GOOGLE_PLACES`, `status=PENDING`, `taggedByAdmin=false`, `lastSyncedAt`
- Usulan tag otomatis dari kata kunci nama (ditandai usulan, admin yang konfirmasi)
- Tidak menyalin foto/ulasan Google; simpan `googlePlaceId` dan data turunan yang diperbarui berkala; catat atribusi

## Tugas Mobile (Flutter)
- UI import di admin: pilih kota dan kata kunci, pratinjau hasil, pilih yang diimpor

## Cara Menguji
- Impor 'nasi krawu' di Gresik dan 'rawon' di Sidoarjo, cek hasil masuk antrean
- Impor ulang kata kunci sama, tidak boleh duplikat
- Cek biaya/kuota di Google Cloud Console

## Kriteria Selesai
- [ ] Impor berjalan dengan batas aman
- [ ] Tidak ada duplikat
- [ ] Data masuk PENDING dan bisa dilengkapi admin

## Bukti Progress untuk Dosen
- Screenshot pratinjau import dan antrean
- Jumlah data sebelum/sesudah

## Bahan Artikel (isi hanya hasil nyata)
- Integrasi Google Places API dan catatan ketentuan penyimpanan data

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
