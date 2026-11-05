# Fitur 03: Onboarding Preferensi dan Profil Pengguna

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 6 (users), 7 (Users), 8.1, 8.7, 8.8). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 2

## Prasyarat
- Fitur 02 selesai

## Tujuan
Pengguna baru mengisi preferensi (pedas, masakan favorit, budget, halal) yang membentuk profil selera awal, dan bisa mengedit profil serta preferensi.

## Tugas Backend
- Endpoint `GET/PATCH /users/me`, `PUT /users/me/preferences`, `POST /users/me/taste-profile/reset`, `DELETE /users/me`
- Saat preferensi disimpan, bentuk `taste_profile` awal (bobot tag dari pedas, masakan favorit) dengan fungsi murni yang bisa diuji
- Validasi rentang (pedas 0-3, budget min <= maks)
- Unit test pembentukan profil awal

## Tugas Mobile (Flutter)
- Alur onboarding beberapa langkah: pedas, masakan favorit (chip), budget (slider), halal, izin lokasi (geolocator + permission_handler)
- Setelah onboarding pertama, simpan flag agar tidak diulang
- Layar Profil dan Pengaturan: edit nama, ubah preferensi, atur radius default, hapus akun
- Tangani izin lokasi ditolak (titik default pusat Surabaya)

## Cara Menguji
- Daftar akun baru, selesaikan onboarding, cek data di Swagger `GET /users/me`
- Ubah preferensi dan lihat `taste_profile` berubah (Prisma Studio)
- Tolak izin lokasi dan pastikan aplikasi tidak crash

## Kriteria Selesai
- [ ] Onboarding menyimpan preferensi dan membentuk profil selera
- [ ] Profil bisa diedit dan direset
- [ ] Aplikasi aman saat izin lokasi ditolak

## Bukti Progress untuk Dosen
- Screenshot tiap langkah onboarding dan layar profil
- Cuplikan tabel `taste_profile` di Prisma Studio

## Bahan Artikel (isi hanya hasil nyata)
- Penjelasan mengatasi cold start lewat onboarding
- Rancangan antarmuka onboarding

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
