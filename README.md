# KulinerNusa

Aplikasi rekomendasi kuliner lokal untuk Surabaya, Sidoarjo, dan Gresik.  
Rekomendasi kontekstual berdasarkan selera, cuaca, waktu makan, jarak, dan budget.

## Arsitektur

```
Flutter Mobile App  <--HTTPS/JSON-->  Express REST API  <-->  PostgreSQL
                                            |
                                  OpenWeather API (cuaca)
                                  Google Places API (data)
                                  File uploads (folder uploads/)
```

## Struktur Monorepo

```
KulinerNusa/
├── api/          # Backend Express + TypeScript + Prisma
├── app/          # Flutter mobile app
├── data/         # Data awal (CSV tempat)
└── docs/         # Dokumentasi & instruksi pengerjaan
```

## Prasyarat

- Node.js >= 20 LTS
- Docker Desktop (untuk PostgreSQL lokal)
- Flutter SDK >= 3.13 (stable)
- Git

## Setup Cepat

### 1. Clone & masuk ke repo

```bash
git clone <repo-url> kulinernusa
cd kulinernusa
```

### 2. Backend (API)

```bash
cd api
cp .env.example .env        # isi nilai yang diperlukan
docker compose up -d        # jalankan PostgreSQL
npm install
npm run db:migrate          # migrasi database
npm run db:seed             # isi data awal
npm run dev                 # server berjalan di http://localhost:3000
```

Buka:
- Swagger UI: http://localhost:3000/docs
- Health check: http://localhost:3000/api/v1/health

### 3. Mobile (Flutter)

```bash
cd app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
```

> **Catatan:** Gunakan `10.0.2.2` untuk emulator Android (alias localhost host), atau IP asli untuk perangkat fisik.

## Variabel Lingkungan

Lihat [`api/.env.example`](api/.env.example) untuk daftar lengkap variabel yang diperlukan.  
Jangan pernah commit file `.env` ke repository.

## Dokumentasi

| File | Isi |
|------|-----|
| `docs/ARCHITECTURE.md` | Diagram arsitektur 3-tier |
| `docs/API.md` | Daftar endpoint + contoh |
| `docs/ALGORITHM.md` | Rumus rekomendasi + contoh angka |
| `docs/ERD.md` | Diagram relasi database |
| `docs/TESTING.md` | Hasil uji + evaluasi simulasi |
| `docs/ARTIKEL_BAHAN.md` | Bahan draf artikel ilmiah |

## Lisensi

Proyek tugas akhir mata kuliah — tidak untuk didistribusikan.

