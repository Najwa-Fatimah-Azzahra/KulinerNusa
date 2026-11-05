# Fitur 02: Autentikasi JWT (Register, Login, Refresh, Role)

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 7 (Auth), 8.1, 12). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 1

## Prasyarat
- Fitur 01 selesai

## Tujuan
Pengguna bisa mendaftar, masuk, tetap login (refresh token), keluar, dan sistem membedakan role USER dan ADMIN. Tanpa Firebase/Google Sign-In.

## Tugas Backend
- Endpoint `POST /auth/register`, `/auth/login`, `/auth/refresh`, `/auth/logout`, `GET /auth/me`
- Password di-hash bcrypt; access token pendek; refresh token disimpan ter-hash di tabel `refresh_tokens` dan bisa dicabut
- Middleware `authenticate` dan `requireRole('ADMIN')`
- Rate limit lebih ketat pada `/auth`
- Validasi zod (email valid, password minimal 8 karakter), kode error seragam (401, 403, 409)
- Seed satu akun admin dari variabel `.env`
- Unit/integration test (Jest + Supertest): register, login salah password, token kedaluwarsa, akses tanpa role

## Tugas Mobile (Flutter)
- Layar Login dan Registrasi dengan validasi form dan pesan error dari API
- Simpan token di `flutter_secure_storage`; interceptor dio untuk menyisipkan token dan auto-refresh saat 401
- Guard route: belum login diarahkan ke login; admin diarahkan ke area admin
- Tombol logout

## Cara Menguji
- Daftar, login, panggil `/auth/me` lewat Swagger (Authorize)
- Di aplikasi: daftar akun baru, tutup aplikasi, buka lagi, tetap login
- Coba token salah dan akses endpoint admin sebagai USER (harus 403)

## Kriteria Selesai
- [ ] Register/login/refresh/logout berfungsi di Swagger dan aplikasi
- [ ] Role USER dan ADMIN dibedakan
- [ ] Test backend untuk auth lulus
- [ ] Tidak ada password/token tersimpan polos

## Bukti Progress untuk Dosen
- Screenshot layar login/registrasi dan respons Swagger
- Hasil `npm test`
- Link commit

## Bahan Artikel (isi hanya hasil nyata)
- Bagian keamanan: hashing, JWT, refresh token, rate limit
- Use case diagram: registrasi dan login

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
