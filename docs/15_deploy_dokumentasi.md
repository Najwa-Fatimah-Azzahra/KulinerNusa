# Fitur 15: Deploy, Pengujian Akhir, dan Dokumentasi

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 12, 13, 14, 15). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 6 sampai 7

## Prasyarat
- Fitur inti (01-12) selesai

## Tujuan
Backend ter-deploy, aplikasi diuji penuh, repositori rapi, dan dokumen untuk artikel siap.

## Tugas Backend
- Deploy backend + PostgreSQL di hosting Node.js (bukan Supabase/Firebase); migrasi dan seed berjalan; variabel lingkungan aman; CORS dan rate limit produksi
- Cek penyimpanan upload di hosting (jika disk sementara, jelaskan batasan atau pakai volume)
- Swagger tetap bisa diakses, Postman collection di `docs/`
- Jalankan seluruh test dan simpan hasilnya

## Tugas Mobile (Flutter)
- Arahkan base URL ke backend ter-deploy; build APK rilis dan uji di HP asli
- Perbaiki bug dan rapikan UI; semua kondisi error tertangani
- Uji alur lengkap skenario demo (Bagian 16)

## Cara Menguji
- Install APK di HP lain dan jalankan skenario demo penuh
- Uji dengan data seluler dan Wi-Fi
- Cek repo: tidak ada secret, README lengkap

## Kriteria Selesai
- [ ] Backend ter-deploy dan diakses aplikasi
- [ ] Test lulus, Swagger dan Postman tersedia
- [ ] README, ARCHITECTURE, API, ERD, ALGORITHM, TESTING lengkap
- [ ] Tidak ada secret di repo (cek riwayat commit)

## Bukti Progress untuk Dosen
- Screenshot tiap layar utama di `docs/screenshots/`
- Tabel pengujian black-box di `TESTING.md`
- APK dan link repo

## Bahan Artikel (isi hanya hasil nyata)
- Bagian 4.1 dan 4.3 artikel
- Isi `ARTIKEL_BAHAN.md`: latar belakang, perbandingan aplikasi sejenis, batasan, saran

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
