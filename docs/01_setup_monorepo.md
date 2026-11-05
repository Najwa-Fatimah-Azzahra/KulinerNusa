# Fitur 01: Setup Monorepo, Database, dan Kerangka Backend

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 3, 4, 5, 6, 12). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 1

## Prasyarat
- Node.js LTS, Docker Desktop, Flutter, Git terpasang
- Repositori GitHub sudah dibuat (kosong)

## Tujuan
Fondasi proyek yang bisa dijalankan: struktur monorepo, PostgreSQL via Docker Compose, backend Express + TypeScript + Prisma dengan Swagger, dan proyek Flutter kosong yang terhubung ke backend.

## Tugas Backend
- Buat struktur `backend/`, `mobile/`, `docs/`, `data/` sesuai Bagian 5
- `docker-compose.yml` untuk PostgreSQL + `.env.example` (tanpa secret) + `.gitignore` yang mengabaikan `.env`
- Setup Express + TypeScript, helmet, cors, rate limit, format respons seragam, error handler terpusat, validasi zod
- Prisma: tulis `schema.prisma` lengkap sesuai Bagian 6, jalankan migrasi pertama
- Endpoint `GET /api/v1/health` dan Swagger UI di `/docs`
- Konfigurasi lint/format dan skrip `npm run dev`, `build`, `test`

## Tugas Mobile (Flutter)
- Buat proyek Flutter di `mobile/`, struktur feature-first, Riverpod, go_router, dio
- Konfigurasi base URL API lewat `--dart-define` atau `.env.example`
- Tema (Material 3, palet hangat kuliner), layar splash, dan satu layar yang memanggil `/health` lalu menampilkan statusnya

## Cara Menguji
- `docker compose up -d` lalu `npm run dev`; buka `/docs` dan `/api/v1/health`
- `npx prisma migrate dev` berhasil dan tabel terbentuk (cek via Prisma Studio)
- `flutter run`: layar splash menampilkan status backend

## Kriteria Selesai
- [ ] Backend, database, Swagger berjalan lokal
- [ ] Aplikasi Flutter memanggil API sendiri
- [ ] Tidak ada secret di repo, `.env` ter-ignore
- [ ] README berisi langkah setup

## Bukti Progress untuk Dosen
- Screenshot Swagger UI dan Prisma Studio
- Screenshot aplikasi Flutter menampilkan status backend
- Link commit/PR di GitHub

## Bahan Artikel (isi hanya hasil nyata)
- Draf `docs/ARCHITECTURE.md` (diagram 3-tier)
- Alasan memilih Express, Prisma, PostgreSQL, Flutter

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
