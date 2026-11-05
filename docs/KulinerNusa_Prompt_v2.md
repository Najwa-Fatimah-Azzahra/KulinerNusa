# PROMPT v2: Bangun Aplikasi "KulinerNusa" (Frontend + Backend + REST API)

Kamu adalah senior full-stack engineer. Bangun aplikasi **KulinerNusa** yang terdiri dari **frontend mobile (Flutter)**, **backend (Node.js + Express + TypeScript)**, dan **REST API** buatan sendiri, dengan database relasional. Kerjakan **per fase** (Bagian 13). Setiap fase harus bisa dijalankan dan diuji sebelum lanjut. Jika ada hal ambigu, ambil keputusan paling masuk akal dan catat di `docs/ASSUMPTIONS.md`.

---

## 1. Konteks Tugas (WAJIB dipatuhi)

Ini tugas akhir mata kuliah Pemrograman Aplikasi Bergerak. Ketentuan dosen:

1. Aplikasi terdiri dari **frontend, backend, dan API**.
2. Topik sesuai masalah nyata / ide inovasi.
3. **Dilarang clone dan modifikasi project orang lain.** Semua kode ditulis orisinal. Jangan menyalin repositori, template aplikasi kuliner, atau UI aplikasi lain (Google Maps, GoFood, GrabFood, PergiKuliner, Qraved, dll.). Library umum dari pub.dev dan npm boleh dipakai.
4. Waktu pengerjaan **6-7 minggu**, deadline saat UAS.
5. Output yang dikumpulkan: **link video YouTube presentasi, link repositori GitHub, laporan berupa draf artikel ilmiah (format jurnal Sistem Informasi)**. Maka repositori harus rapi dan terdokumentasi, dan harus ada bahan untuk artikel (lihat Bagian 14).
6. **DILARANG memakai Firebase maupun Supabase** (atau layanan Backend-as-a-Service sejenis). Semua fungsi backend (autentikasi, database, penyimpanan file, logika bisnis) harus dibuat sendiri dan diakses melalui **REST API buatan sendiri**. Layanan pihak ketiga yang diperbolehkan hanya sebagai **sumber data lewat API** (Google Maps/Places, OpenWeather).

---

## 2. Ringkasan Aplikasi

**Nama:** KulinerNusa
**Tagline:** Rekomendasi kuliner lokal yang cocok dengan seleramu dan kondisi saat ini.
**Wilayah:** Surabaya, Sidoarjo, dan Gresik. Data per kota agar mudah diperluas.
**Jenis tempat:** kuliner lokal sebagai inti (rawon, soto, lontong balap, nasi krawu, rujak cingur, dll.). Kafe/minuman/camilan hanya sebagai kategori, dinilai dari selera, cuaca, dan jam. **Dilarang** menambah fitur "cocok untuk nugas", Wi-Fi, colokan, atau co-working.

**Masalah:** Pengguna sering bingung "makan apa dan di mana", terutama dengan budget terbatas. Aplikasi kuliner yang ada fokus pada ulasan, promo, atau pesan antar.

**Pembeda utama: Rekomendasi Kontekstual.** Skor rekomendasi dihitung dari kecocokan selera (content-based filtering), cuaca saat ini, waktu makan, jarak, dan budget, dilengkapi **alasan** yang mudah dibaca, contoh: *"Hujan dan jam makan siang. Rawon ini 8 menit dari kamu, sesuai budget."*

**Peran:** `user` dan `admin` (satu aplikasi Flutter, layar admin muncul berdasarkan role).

---

## 3. Arsitektur (3-Tier)

```
[Flutter Mobile App]  <--HTTPS/JSON-->  [Backend REST API (Express)]  <-->  [PostgreSQL]
                                                  |
                                                  +--> Google Places API (data tempat)
                                                  +--> OpenWeather API (cuaca)
                                                  +--> Penyimpanan file (folder uploads / volume)
```

Prinsip:
- Aplikasi mobile **tidak** memanggil database langsung. Semua lewat REST API.
- **Algoritma rekomendasi dijalankan di backend** (endpoint `/recommendations`), bukan di aplikasi. Ini memperkuat pemisahan frontend-backend.
- **API key pihak ketiga (Places, OpenWeather) disimpan di backend**, bukan di aplikasi, kecuali key Maps SDK untuk menampilkan peta di Flutter (dibatasi package name + SHA-1).
- Backend mengakses OpenWeather dan Places API, lalu mengekspos hasilnya lewat API sendiri (proxy + cache).

---

## 4. Tech Stack

| Lapisan | Teknologi |
|---|---|
| Mobile | Flutter (stable), Dart, Riverpod, go_router, dio, google_maps_flutter, geolocator, permission_handler, image_picker, cached_network_image, flutter_secure_storage, flutter_local_notifications, url_launcher |
| Backend | Node.js (LTS), Express, TypeScript, Prisma ORM, zod (validasi), jsonwebtoken, bcrypt, multer (upload), helmet, cors, express-rate-limit, node-cron (opsional), axios |
| Database | PostgreSQL (lokal via Docker Compose; produksi via PostgreSQL managed biasa, **bukan Supabase**) |
| Dokumentasi API | OpenAPI/Swagger UI di `/docs` |
| Testing | Jest + Supertest (backend), flutter_test (mobile, unit test) |
| Lain-lain | Docker Compose, dotenv, ESLint/Prettier |

Catatan: autentikasi memakai **JWT buatan sendiri** (email + password), **tanpa** Firebase Auth/Google Sign-In. Notifikasi memakai **notifikasi lokal terjadwal** (flutter_local_notifications), **tanpa FCM**.

---

## 5. Struktur Repositori (monorepo)

```
kulinernusa/
  README.md
  docker-compose.yml
  .gitignore
  backend/
    src/
      app.ts, server.ts
      config/            # env, db
      middleware/        # auth, role, error, validate, upload
      modules/
        auth/ users/ places/ reviews/ favorites/
        recommendations/ weather/ admin/ import/
      recommendation/    # scoringEngine, tasteProfile, explanationBuilder
      utils/
    prisma/
      schema.prisma, seed.ts, migrations/
    tests/
    .env.example
  mobile/
    lib/ (feature-first: auth, onboarding, home, explore, place_detail,
          what_to_eat, reviews, favorites, profile, admin)
    test/
    .env.example (atau --dart-define untuk base URL)
  docs/
    ASSUMPTIONS.md, ALGORITHM.md, ARCHITECTURE.md, API.md
    ERD.png/.md, TESTING.md, ARTIKEL_BAHAN.md
    postman_collection.json
  data/
    Data_Tempat_KulinerNusa_Terisi.csv
```

---

## 6. Skema Database (PostgreSQL via Prisma)

**users**: id, name, email (unique), passwordHash, role (`USER`/`ADMIN`), photoUrl, spiceLevel, halalOnly, budgetMin, budgetMax, notificationsEnabled, createdAt, updatedAt
**user_cuisine_prefs**: userId, cuisine
**taste_profile**: userId, tagKey, weight (0-1), updatedAt (PK gabungan userId + tagKey)
**places**: id, name, description, address, city (`Surabaya`/`Sidoarjo`/`Gresik`), lat, lng, googlePlaceId (nullable, unique), type (`makanan_berat`/`camilan`/`minuman`), priceMin, priceMax, halal, kuah, dingin, hangat, berat, ringan, pedas (0-3), manis (0-3), gurih (0-3), mealSarapan, mealSiang, mealMalam, mealCamilan (boolean), openTime, closeTime, closedDays (array), signatureMenu (array), cuisine (array), ratingAvg, ratingCount, status (`PENDING`/`VERIFIED`/`REJECTED`), source (`MANUAL`/`CSV_SEED`/`GOOGLE_PLACES`), taggedByAdmin, lastSyncedAt, createdById, verifiedById, createdAt, updatedAt
**place_photos**: id, placeId, url, uploadedById, createdAt
**reviews**: id, placeId, userId, rating (1-5), comment, status (`VISIBLE`/`HIDDEN`/`REPORTED`), createdAt, updatedAt (unik per userId + placeId)
**review_photos**: id, reviewId, url
**favorites**: userId, placeId, createdAt
**user_events** (riwayat aksi): id, userId, placeId, action (`VIEW`/`FAVORITE`/`REVIEW`/`ROUTE_OPENED`), rating (nullable), createdAt
**reports**: id, targetType (`REVIEW`/`PLACE`), targetId, reason, reporterId, status (`OPEN`/`RESOLVED`), createdAt
**app_config**: key, value (JSON), untuk bobot skor dan aturan cuaca
**refresh_tokens**: id, userId, tokenHash, expiresAt, revokedAt

Tambahkan indeks pada `places(city, status)`, `places(lat, lng)`, `reviews(placeId)`, `user_events(userId, createdAt)`. Pencarian dalam radius memakai rumus **Haversine** (SQL atau di aplikasi) dengan bounding-box untuk efisiensi.

---

## 7. Spesifikasi REST API

Base path `/api/v1`. Format JSON seragam: `{ "success": true, "data": ..., "message": "..." }` dan untuk error `{ "success": false, "error": { "code", "message", "details" } }`. Semua input divalidasi (zod). Gunakan kode HTTP yang tepat (200, 201, 400, 401, 403, 404, 409, 422, 429, 500). Pagination `?page=&limit=`.

**Auth**
- `POST /auth/register`, `POST /auth/login`, `POST /auth/refresh`, `POST /auth/logout`
- `GET /auth/me`

**Users**
- `GET /users/me`, `PATCH /users/me` (profil + preferensi), `DELETE /users/me`
- `PUT /users/me/preferences` (onboarding), `POST /users/me/taste-profile/reset`
- `POST /users/me/photo` (upload)

**Places**
- `GET /places` (filter: `city, type, cuisine, halal, priceMin, priceMax, openNow, ratingMin, q, lat, lng, radiusKm, sort, page, limit`)
- `GET /places/:id`
- `POST /places` (user: status PENDING; admin: boleh VERIFIED)
- `PATCH /places/:id`, `DELETE /places/:id` (admin)
- `POST /places/:id/photos` (upload)
- `POST /places/:id/report`

**Reviews**
- `GET /places/:id/reviews`
- `POST /places/:id/reviews` (maks 3 foto), `PATCH /reviews/:id`, `DELETE /reviews/:id`
- `POST /reviews/:id/report`

**Favorites & riwayat**
- `GET /favorites`, `PUT /favorites/:placeId`, `DELETE /favorites/:placeId`
- `GET /history`, `POST /events` (catat VIEW / ROUTE_OPENED)

**Rekomendasi (inti)**
- `GET /recommendations?lat=&lng=&budget=&limit=`: rekomendasi kontekstual lengkap dengan `score`, `breakdown` per komponen, dan `reason`.
- `POST /recommendations/what-to-eat` body `{ lat, lng, budget, people, quick: {...} }`: 3 tempat terbaik.
- `POST /recommendations/random` body sama: 1 tempat acak berbobot dari kandidat teratas.
- `GET /context?lat=&lng=`: cuaca terkini + waktu makan yang diturunkan backend.

**Cuaca (proxy + cache)**
- `GET /weather?lat=&lng=` memanggil OpenWeather dari backend, cache 10 menit per grid koordinat, fallback jika gagal.

**Admin** (role ADMIN)
- `GET /admin/stats`
- `GET /admin/places/pending`, `PATCH /admin/places/:id/verify`, `PATCH /admin/places/:id/reject`
- `GET /admin/places/untagged` (antrean "Perlu dilengkapi"), `PATCH /admin/places/:id/tags`
- `GET /admin/reports`, `PATCH /admin/reports/:id/resolve`, `PATCH /admin/reviews/:id/hide`
- `GET/PUT /admin/config` (bobot skor, aturan cuaca)
- `POST /admin/import/csv` (preview + commit), `POST /admin/import/places-api` (lihat Bagian 9)

Sediakan **Swagger UI** di `/docs` dan **Postman collection** di `docs/`.

---

## 8. Fitur Aplikasi (Frontend Flutter)

### 8.1 Autentikasi dan Onboarding
- Registrasi, login, logout, lupa password versi sederhana (reset via token yang ditampilkan/di-log di backend untuk lingkungan tugas, **tanpa** layanan email berbayar; jelaskan di dokumentasi).
- Token disimpan aman (flutter_secure_storage), auto-refresh saat kedaluwarsa, guard route berdasarkan role.
- Onboarding preferensi: level pedas, jenis masakan favorit, kisaran budget, halal saja, izin lokasi dan notifikasi. Dipakai membentuk `taste_profile` awal (mengatasi cold start).

### 8.2 Beranda: Rekomendasi Kontekstual
- Header konteks (ikon cuaca, suhu, sapaan waktu) dari `GET /context`.
- Daftar kartu rekomendasi dari `GET /recommendations`: foto, nama, jarak, estimasi waktu tempuh (perkiraan dari jarak), kisaran harga, rating, status buka/tutup, **alasan rekomendasi**.
- Pull-to-refresh, bagian "Dekat kamu sekarang" dan "Favoritmu".

### 8.3 Jelajah Peta
- Google Maps dengan penanda tempat dari `GET /places` (radius 1-10 km).
- Filter bottom sheet: jenis masakan, harga, halal, jarak, buka sekarang, tipe, rating minimum, kota.
- Pencarian teks (nama tempat atau menu).

### 8.4 Detail Tempat
- Galeri foto, jam buka dan status buka/tutup, harga, rating, menu andalan, tag makanan, ulasan.
- Aksi: favorit, tulis ulasan, **buka rute di Google Maps** (deep link), **pesan lewat GoFood/GrabFood** (deep link, fallback web), laporkan tempat.
- Pembukaan detail dicatat lewat `POST /events`.

### 8.5 "Makan Apa Hari Ini?"
- Input budget, jumlah orang, preferensi cepat; hasil 3 tempat terbaik; tombol **Acak** (acak berbobot dari kandidat teratas) dengan animasi singkat.

### 8.6 Ulasan dan Foto
- Rating 1-5, komentar, maksimal 3 foto (kompres di klien sebelum upload), satu ulasan per pengguna per tempat (boleh diedit).
- Rating rata-rata tempat diperbarui otomatis di backend (dalam transaksi).
- Laporkan ulasan.

### 8.7 Seleraku (profil selera)
- Visualisasi sederhana profil selera (pedas, kuah, manis, gurih, jenis masakan teratas), edit preferensi, reset profil.

### 8.8 Favorit, Riwayat, Pengaturan
- Daftar favorit, riwayat, edit profil, atur notifikasi dan radius default, hapus akun.

### 8.9 Notifikasi Lokal
- Pengingat jam makan terjadwal (sarapan, siang, malam) memakai flutter_local_notifications. Isi pesan memakai rekomendasi terakhir yang diambil dari API saat aplikasi dibuka (batasan: tanpa push server). Pengguna dapat mematikannya.

### 8.10 Dashboard Admin (dalam aplikasi)
- Statistik ringkas (pengguna, tempat, ulasan, tempat terpopuler).
- Kelola tempat (tambah/ubah/hapus), antrean verifikasi, antrean **"Perlu dilengkapi"** (isi atribut kategori makanan dengan form cepat), moderasi ulasan dan laporan, pengaturan bobot skor, **import CSV** dan **import Google Places** (Bagian 9).

---

## 9. Import Data Tempat (di Backend)

### 9.1 Seed CSV
- File `data/Data_Tempat_KulinerNusa_Terisi.csv` dengan header (berurutan): Nama tempat, Alamat, Kota, Latitude, Longitude, Tipe, Jenis masakan, Menu andalan, Harga min (Rp), Harga maks (Rp), Halal, Berkuah, Dingin, Hangat, Berat, Ringan, Pedas (0-3), Manis (0-3), Gurih (0-3), Cocok sarapan, Cocok makan siang, Cocok makan malam, Cocok camilan, Jam buka, Jam tutup, Hari tutup, Link foto (opsional), Status verifikasi, Catatan.
- Sediakan `prisma/seed.ts` **dan** endpoint `POST /admin/import/csv` dengan mode **preview** (validasi + daftar baris error) lalu **commit**. Idempotent: cocokkan nama + kota + kedekatan koordinat agar tidak ada duplikat.
- Konversi: ya/tidak menjadi boolean, jenis masakan dan menu dipisah koma menjadi array, `Hari tutup` menjadi `closedDays`. Baris berawalan `[Contoh]` ditandai sebagai data contoh agar mudah dihapus massal.

### 9.2 Import dari Google Places API (dijalankan backend)
- Endpoint admin `POST /admin/import/places-api` menerima `city` dan `keywords[]`.
- Panggil **Places API (Text Search/Nearby)** dengan field mask minimal dan pagination, batasi jumlah permintaan per sesi dan per hari.
- Hasil ditampilkan sebagai pratinjau; admin memilih yang diimpor. Deteksi duplikat dengan `googlePlaceId` dan kedekatan nama + koordinat.
- Simpan dengan `source=GOOGLE_PLACES`, `status=PENDING`, `taggedByAdmin=false`, `lastSyncedAt`.
- Atribut yang tidak disediakan Google (berkuah, dingin, pedas, manis, gurih, waktu cocok, menu andalan) dikosongkan; sediakan **usulan tag otomatis** dari kata kunci nama (contoh "rawon", "soto", "bakso" menyarankan kuah dan hangat; "es", "dawet", "teler" menyarankan dingin), ditandai sebagai usulan yang harus dikonfirmasi admin.
- Periksa **ketentuan terbaru Google Maps Platform** soal penyimpanan data Places. Prinsip aman: simpan `googlePlaceId` dan data buatan sendiri (tag, harga hasil verifikasi, foto unggahan sendiri); data turunan Google diperbarui berkala berdasarkan `googlePlaceId`; jangan menyalin foto atau ulasan Google; tampilkan atribusi Google di bagian yang diwajibkan.
- Mesin rekomendasi hanya memakai tempat `VERIFIED` (kecuali mode demo).

---

## 10. Mesin Rekomendasi (Backend)

Lokasi: `backend/src/recommendation/`. Murni fungsi (mudah diuji unit).

### 10.1 Skor akhir
```
skorAkhir = wSelera*skorSelera + wCuaca*skorCuaca + wWaktu*skorWaktu + wJarak*skorJarak + wBudget*skorBudget
```
Setiap komponen dinormalisasi 0-1. Bobot default (disimpan di `app_config`, bisa diubah admin): selera 0.35, cuaca 0.20, waktu 0.15, jarak 0.15, budget 0.15.

**Hard filter** sebelum skor: tempat tutup, tidak halal (jika pengguna halal saja), harga di atas budget maksimal x 1.3, di luar radius, status bukan VERIFIED.

### 10.2 Komponen
1. **skorSelera (content-based filtering):** ubah atribut tempat menjadi vektor fitur (cuisine, pedas, manis, gurih, kuah, berat/ringan, tipe), bandingkan dengan `taste_profile` pengguna memakai **Cosine Similarity**.
2. **skorCuaca:** aturan dari `app_config.weatherRules`. Hujan/mendung menaikkan `kuah`/`hangat` dan menurunkan `dingin`. Panas (>= 32°C) menaikkan `dingin`/minuman. Cerah/sejuk netral.
3. **skorWaktu:** cocokkan `meal*` dengan jam sekarang (sarapan 05-10, siang 11-15, malam 17-22, camilan di luar itu), zona waktu Asia/Jakarta.
4. **skorJarak:** Haversine dengan peluruhan; makin dekat makin tinggi.
5. **skorBudget:** tinggi bila rentang harga masuk budget, menurun linear bila sedikit melewati.

### 10.3 Pembelajaran profil selera
Delta bobot tag per aksi: favorit +0.10, rating >= 4 +0.15, rating <= 2 -0.15, lihat detail +0.02, buka rute +0.05. Terapkan decay kecil dan batasi 0-1. Inisialisasi dari preferensi onboarding.

### 10.4 Penjelasan
`explanationBuilder` menghasilkan kalimat alasan dari 2-3 faktor berkontribusi terbesar, dalam Bahasa Indonesia (contoh: "Hujan dan jam makan siang, Rawon Setan 8 menit dari kamu.").

### 10.5 Urutan pengerjaan
Versi sederhana dulu (selera + jarak + budget), uji, **baru** tambahkan cuaca dan waktu makan.

### 10.6 Pengujian dan evaluasi (bahan artikel)
- Unit test: cosine similarity, normalisasi jarak, aturan cuaca, filter jam buka, builder alasan (minimal 15 kasus).
- Buat skrip evaluasi sederhana: beberapa **profil pengguna simulasi** x **skenario konteks** (hujan siang, panas sore, malam) dan simpan tabel hasil top-5 ke `docs/TESTING.md`, plus contoh perhitungan skor dengan angka di `docs/ALGORITHM.md`.

---

## 11. Integrasi Eksternal

| Integrasi | Dipanggil dari | Fungsi |
|---|---|---|
| Google Maps SDK (Flutter) | Mobile | Menampilkan peta dan penanda |
| Google Places API | Backend | Import dan pelengkap data tempat |
| OpenWeather API | Backend | Cuaca terkini untuk skor dan header konteks (cache 10 menit, fallback tanpa cuaca) |
| Deep link GoFood/GrabFood dan Google Maps | Mobile | Pesan online dan navigasi |

Jika OpenWeather gagal, rekomendasi tetap berjalan tanpa faktor cuaca dan UI memberi tahu pengguna.

---

## 12. Keamanan dan Kualitas

- Password di-hash (bcrypt), JWT access token pendek + refresh token yang disimpan ter-hash di DB dan dapat dicabut.
- Validasi input di semua endpoint, `helmet`, CORS terbatas, **rate limiting** (lebih ketat di `/auth`).
- Otorisasi berbasis role (middleware), kepemilikan resource (hanya pemilik yang boleh mengubah ulasan miliknya).
- Upload: batasi tipe (jpeg/png/webp) dan ukuran (maks 2 MB), nama file acak, jangan eksekusi file upload.
- Query lewat Prisma (parameterized) untuk mencegah SQL injection.
- Jangan hardcode secret: gunakan `.env` dan sediakan `.env.example`. `.env` masuk `.gitignore`.
- Penanganan error terpusat dan log yang tidak membocorkan data sensitif.
- Aplikasi tidak boleh crash saat izin lokasi ditolak (pakai titik default pusat Surabaya), tanpa internet, atau API pihak ketiga gagal.

---

## 13. Rencana Pengerjaan 7 Minggu

**Minggu 1: Fondasi backend dan database**
Setup monorepo, Docker Compose (PostgreSQL), Prisma schema + migrasi, auth (register/login/refresh/me), middleware (validasi, role, error), Swagger. Setup proyek Flutter, tema, router, layar login/registrasi.

**Minggu 2: Data tempat dan peta**
Endpoint places (list + filter + detail), seed dan import CSV, Jelajah Peta, filter, pencarian, Detail Tempat, favorit.

**Minggu 3: Rekomendasi versi sederhana**
Onboarding preferensi, taste profile, cosine similarity, skor selera + jarak + budget, endpoint `/recommendations`, Beranda, "Makan Apa Hari Ini", unit test.

**Minggu 4: Konteks**
Endpoint cuaca (OpenWeather + cache), aturan cuaca, skor waktu makan, builder alasan, header konteks, tombol Acak, evaluasi simulasi.

**Minggu 5: Komunitas dan admin**
Ulasan + foto (upload ke backend), pembaruan profil selera dari aksi, laporan, ajukan tempat, dashboard admin, verifikasi, antrean "Perlu dilengkapi", import Google Places (jika API key siap), notifikasi lokal.

**Minggu 6: Stabilisasi dan deployment**
Pengujian menyeluruh, perbaikan bug, polishing UI, deploy backend (hosting yang mendukung Node.js + PostgreSQL), uji aplikasi dengan backend yang ter-deploy, dokumentasi (README, API.md, ARCHITECTURE.md, ERD, TESTING.md).

**Minggu 7: Penyelesaian dan pengumpulan**
Buffer perbaikan, rekam video presentasi dan unggah ke YouTube, finalisasi draf artikel ilmiah, rapikan repositori GitHub.

> Draf artikel dikerjakan **paralel** sejak minggu 3 memakai `docs/ARTIKEL_BAHAN.md`, bukan menunggu akhir.

Di akhir setiap fase, tulis ringkasan: apa yang selesai, cara menjalankan/mengujinya, dan rencana fase berikutnya. **Jangan lanjut ke fase berikutnya sebelum aku konfirmasi.** Jika waktu mepet, pangkas dalam urutan: import Places API, notifikasi lokal, pengaturan bobot admin, multi-foto ulasan.

---

## 14. Dokumentasi untuk Laporan Artikel Ilmiah (format jurnal SI)

Siapkan di `docs/` supaya penulisan laporan mudah:
- `ARCHITECTURE.md`: diagram arsitektur 3-tier, alur request, alasan pemilihan teknologi.
- `ERD`: diagram relasi database + penjelasan tabel.
- `API.md` + Swagger + Postman collection: daftar endpoint dan contoh request/response.
- `ALGORITHM.md`: rumus skor, bobot, contoh perhitungan angka, pseudocode.
- `TESTING.md`: hasil unit test, pengujian API, skenario uji fungsional (black-box) dalam tabel, dan hasil evaluasi simulasi rekomendasi.
- `ARTIKEL_BAHAN.md`: catatan latar belakang masalah, perbandingan singkat dengan aplikasi sejenis, batasan sistem, dan saran pengembangan.
- Tangkapan layar tiap layar utama di `docs/screenshots/`.

---

## 15. Kriteria Selesai

- [ ] Struktur terdiri dari **frontend (Flutter), backend (Express), REST API, dan database PostgreSQL**; tidak ada Firebase/Supabase.
- [ ] Registrasi, login, refresh token, dan role user/admin berfungsi.
- [ ] `GET /recommendations` menghasilkan skor, rincian, dan alasan yang berubah ketika cuaca, waktu, lokasi, atau budget berubah.
- [ ] Peta menampilkan tempat dengan filter gabungan; pencarian berfungsi.
- [ ] Ulasan dengan foto tersimpan, rating rata-rata terhitung, profil selera ikut berubah.
- [ ] "Makan Apa Hari Ini" menghasilkan 3 pilihan sesuai budget; tombol Acak berfungsi.
- [ ] Import CSV berjalan (preview, validasi, tanpa duplikat); import Places API berjalan atau terdokumentasi jika key belum ada.
- [ ] Admin dapat verifikasi tempat, moderasi ulasan, melengkapi atribut, dan melihat statistik.
- [ ] Rekomendasi hanya memakai tempat `VERIFIED` (kecuali mode demo).
- [ ] Data mencakup Surabaya, Sidoarjo, dan Gresik.
- [ ] Backend ter-deploy dan dapat diakses aplikasi; ada petunjuk menjalankan lokal via Docker Compose.
- [ ] Unit test backend dan algoritma lulus; Swagger dan Postman collection tersedia.
- [ ] Tidak ada secret/API key di repositori; `.env.example` lengkap.
- [ ] Dokumen di Bagian 14 tersedia.

---

## 16. Skenario Demo (untuk video presentasi)

1. Tunjukkan arsitektur singkat dan Swagger UI (bukti backend dan API sendiri).
2. User baru mendaftar dan mengisi preferensi (suka pedas, budget Rp20.000).
3. Beranda menampilkan rekomendasi dengan alasan ("Hujan, jam makan siang, ...").
4. Buka detail, lihat ulasan, buka rute.
5. "Makan Apa Hari Ini" dengan budget, tekan Acak.
6. Beri rating dan foto; tunjukkan profil selera berubah di halaman Seleraku.
7. Login admin: import/verifikasi tempat, lengkapi atribut, moderasi ulasan, statistik.
8. Ubah konteks lewat **mode demo** (simulasi cuaca/jam di pengaturan admin) dan tunjukkan rekomendasi berubah.

> Sediakan **mode demo** (header khusus atau toggle admin) untuk menyimulasikan cuaca dan waktu agar demo konsisten.

---

## 17. Output yang Diharapkan

Kode lengkap dan berjalan di repositori monorepo, `README.md` berisi langkah setup (prasyarat, Docker Compose, `.env`, migrasi, seed, menjalankan backend dan mobile), serta dokumentasi di `docs/` sesuai Bagian 14.
