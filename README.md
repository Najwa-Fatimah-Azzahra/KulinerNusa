# Kuliner Nusa

Aplikasi mobile rekomendasi kuliner berbasis Flutter dengan backend REST API.
Tugas Akhir Mata Kuliah Pemrograman Aplikasi Bergerak.

## Fitur Utama
- Autentikasi (login/register, JWT) dan onboarding profil selera
- Jelajah tempat kuliner (daftar, peta, filter)
- Detail tempat, favorit, dan riwayat
- Rekomendasi "Makan Apa?" berbasis selera dan cuaca
- Ulasan dengan foto
- Profil dan notifikasi lokal
- Dashboard admin (verifikasi tempat, atribut, bobot rekomendasi, import tempat)

## Tech Stack
- **Mobile:** Flutter, Riverpod, go_router, Dio
- **Backend:** Node.js, TypeScript, Express, Prisma, PostgreSQL, Swagger (cek)
- **Data cuaca:** Open-Meteo

## Struktur Folder

```
KulinerNusa/
├── app/                      # Flutter
│   └── lib/
│       ├── main.dart
│       ├── core/             # config, network, errors, storage, services, theme, router, models
│       └── features/
│           └── <fitur>/      # auth, onboarding, home, explore, detail,
│               ├── data/     # recommendation, review, profile, admin, health
│               ├── domain/
│               └── presentation/ (screens, widgets, providers)
├── api/                      # Backend
│   ├── prisma/               # schema, migrations, seed
│   ├── src/
│   │   ├── modules/<fitur>/  # router, controller, service, schemas
│   │   ├── middleware/
│   │   ├── config/
│   │   └── utils/
│   └── tests/modules/<fitur>/
├── data/                     # places.csv dan data awal
└── docs/                     # instruksi pengerjaan 00-15
```

## Menjalankan Backend

```bash
cd api
npm install
cp .env.example .env      # isi DATABASE_URL dan JWT secret
npx prisma generate
npx prisma migrate dev
npm run dev
npm test
```

Dokumentasi API (Swagger): `http://localhost:PORT/docs` (cek path)

## Menjalankan Aplikasi

```bash
cd app
flutter pub get
flutter run
```

Pastikan backend sudah menyala dan alamat API di konfigurasi app sudah benar.