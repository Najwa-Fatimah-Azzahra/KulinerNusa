# Kuliner Nusa

Aplikasi mobile rekomendasi kuliner berbasis **Flutter** dengan backend **REST API (Express + TypeScript + Prisma + PostgreSQL)**.

Tugas Akhir Mata Kuliah Pemrograman Aplikasi Bergerak.

## Fitur Utama

- **Autentikasi**: registrasi dan login dengan JWT, serta onboarding profil selera
- **Jelajah tempat kuliner**: tampilan daftar dan peta, dengan filter
- **Detail tempat**: informasi lengkap, favorit, dan riwayat kunjungan
- **Makan Apa?**: rekomendasi berdasarkan selera dan konteks cuaca
- **Ulasan**: ulasan tempat dengan foto serta halaman daftar ulasan lengkap
- **Kontribusi Tempat**: pengajuan tempat kuliner baru oleh pengguna beserta daftar status (*Pengajuanku*)
- **Profil**: profil selera belajar, ganti/hapus foto profil (crop bundar), dan pengaturan notifikasi lokal
- **Dashboard admin**: verifikasi tempat, lengkapi atribut, edit foto tempat, bobot rekomendasi, kelola pengguna (ubah role & hapus akun), laporan, dan import tempat (Google Places / OpenStreetMap)

## Tech Stack

| Bagian | Teknologi |
|---|---|
| Mobile | Flutter, Riverpod, go_router, Dio |
| Backend | Node.js (>= 20), TypeScript, Express, Zod |
| Database | PostgreSQL + Prisma ORM |
| Dokumentasi API | Swagger (swagger-jsdoc, swagger-ui-express) |
| Testing | Jest, Supertest |
| Cuaca | Open-Meteo |

## Arsitektur

Proyek memakai arsitektur **feature-first** dengan pemisahan layer pada sisi Flutter:

- `core/` berisi utilitas global (network, storage, router, theme, errors, models bersama)
- `features/<fitur>/` dibagi menjadi `data` (service, akses API), `domain` (model), dan `presentation` (screens, widgets, providers)

Pada backend, setiap modul memisahkan **router → controller → service** dengan validasi skema Zod.

## Struktur Folder

```
KulinerNusa/
├── app/                              # Aplikasi Flutter
│   └── lib/
│       ├── main.dart
│       ├── core/
│       │   ├── config/               # konfigurasi API
│       │   ├── errors/               # exception bersama
│       │   ├── models/               # model lintas fitur (place_model)
│       │   ├── network/              # api client (Dio, interceptor JWT)
│       │   ├── router/               # go_router
│       │   ├── services/             # notification service
│       │   ├── storage/              # token storage
│       │   └── theme/
│       └── features/
│           ├── auth/
│           ├── onboarding/
│           ├── home/
│           ├── explore/
│           ├── detail/
│           ├── recommendation/
│           ├── review/
│           ├── place_submission/
│           ├── profile/
│           ├── admin/
│           └── health/
│               ├── data/
│               ├── domain/
│               └── presentation/     # screens, widgets, providers
├── api/                              # Backend
│   ├── prisma/                       # schema, migrations, seed
│   ├── src/
│   │   ├── modules/<fitur>/          # router, controller, service, schemas
│   │   ├── middleware/
│   │   ├── config/
│   │   ├── utils/
│   │   ├── app.ts
│   │   ├── server.ts
│   │   └── swagger.ts
│   └── tests/modules/<fitur>/
├── data/                             # places.csv dan data awal
└── docs/                             # instruksi pengerjaan 00-15
```

## Prasyarat

- Flutter SDK
- Node.js >= 20
- PostgreSQL yang sudah berjalan

## Menjalankan Backend

```bash
cd api
npm install
cp .env.example .env        # Windows CMD: copy .env.example .env
```

Isi `api/.env` (minimal `DATABASE_URL` dan secret JWT), lalu:

```bash
npm run db:generate
npm run db:migrate
npm run db:seed             # data awal (opsional)
npm run dev
```

Setelah berjalan:

- API: `http://localhost:3000`
- Dokumentasi Swagger: `http://localhost:3000/docs`
- Health check: `http://localhost:3000/api/v1/health`

Menjalankan test:

```bash
npm test
```

> Port `3000` adalah nilai bawaan. Jika `PORT` di `.env` diubah, sesuaikan alamat di atas.

## Menjalankan Aplikasi Flutter

```bash
cd app
flutter pub get
flutter run
```

Pastikan backend sudah menyala dan alamat API di `app/lib/core/config/api_config.dart` sesuai. Pada emulator Android, `localhost` komputer diakses lewat `http://10.0.2.2:3000`. Pada perangkat fisik, gunakan alamat IP komputer di jaringan yang sama.

## Skrip Backend

| Perintah | Fungsi |
|---|---|
| `npm run dev` | Menjalankan server mode pengembangan |
| `npm run build` | Kompilasi TypeScript |
| `npm start` | Menjalankan hasil build |
| `npm test` | Menjalankan seluruh test |
| `npm run lint` | Pengecekan kode dengan ESLint |
| `npm run db:migrate` | Menjalankan migrasi Prisma |
| `npm run db:seed` | Mengisi data awal |
| `npm run db:studio` | Membuka Prisma Studio |

> Hati-hati: `npm run db:reset` menghapus seluruh data database.

## Keamanan

File `.env` berisi secret dan **tidak boleh** di-commit. Gunakan `api/.env.example` sebagai acuan variabel yang dibutuhkan.

## Pengembang

Najwa Fatimah Azzahra, Universitas Negeri Surabaya