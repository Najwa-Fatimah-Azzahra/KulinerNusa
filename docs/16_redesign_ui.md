# 16. Redesign UI Kuliner Nusa

Dokumen ini adalah spesifikasi redesign tampilan (UI) aplikasi Flutter Kuliner Nusa, mengikuti mockup final.

**Cara memakai dokumen ini (untuk agent):**

1. Baca dokumen ini sampai habis sebelum menulis kode.
2. Kerjakan hanya tahap yang diminta pada pesan saat itu (lihat bagian *Urutan Kerja*).
3. Setelah tahap selesai, jalankan `flutter analyze` sampai 0 error, laporkan hasilnya, lalu berhenti dan tunggu perintah "lanjut".

---

## 1. Aturan Utama

- Ini murni perubahan **visual**. JANGAN ubah logika, state management (Riverpod), routing (go_router), endpoint, model, atau backend.
- Pertahankan struktur feature-first yang sudah ada: `core/` + `features/<fitur>/{data,domain,presentation}`.
- Satu file maksimal sekitar 300 baris. Pecah widget besar menjadi file kecil.
- Jangan jalankan `migrate`, `db push`, `reset`, atau `seed`.
- Jangan tambah fitur baru.
- Satu-satunya dependency baru yang boleh: `google_fonts`.

## 2. Aturan Data (penting)

Mockup berisi **data contoh**: angka statistik, nama tempat, "Terpopuler minggu ini", teks `[Alamat tempat]`, rating bintang, dan tombol login Google/Facebook.

- Semua data tetap berasal dari API dan state yang sudah ada. **Jangan hardcode** angka atau nama dari mockup.
- Bagian yang datanya tidak tersedia di app **jangan dibuat**. Lewati dan sebutkan di laporan. Contoh: "Terpopuler minggu ini", login Google/Facebook, rating bintang, dan "Profil rasa" pada detail tempat bila datanya belum ada.

## 3. Palet Warna

Jadikan konstanta di `core/theme/` (mis. `app_colors.dart`). Jangan menulis kode warna langsung di screen.

| Nama | Hex | Fungsi |
|---|---|---|
| brown | `#632713` | Tombol utama, chip filter aktif, teks judul sekunder |
| brownDark | `#4F1D0E` | Ujung gelap gradasi header; teks di atas kuning dan oranye |
| brownHeader | `#7A3318` | Ujung terang gradasi header |
| orange | `#EC6426` | Aksen: gradasi foto, batang progres, penanda peta |
| orangeText | `#B8470F` | Teks atau tautan beraksen ("Lihat semua", "Pilih Baru") |
| yellow | `#F8A91F` | Tombol aksi (CTA), badge bintang, avatar, bintang rating |
| cream | `#FDE3CF` | Pil/tag, kartu lembut, tombol "-" stepper |
| creamSoft | `#F8E2D2` | Track batang, isi kolom input layar login |
| background | `#FFF4EA` | Latar halaman |
| surface | `#FFFFFF` | Kartu |
| border | `#F3D3BC` | Garis tipis kartu dan input |
| ink | `#3A1A0C` | Teks utama |
| muted | `#7A5A4A` | Teks sekunder |
| danger | `#A52A1E` | Lencana hitungan, tombol "Tolak", "Keluar dari Akun Admin", "Hapus Akun Permanen" |
| mapGrey | `#7D6B60` | Penanda peta tidak aktif |

**Aturan kontras:**

- Tidak ada warna hijau di app ini.
- Di atas oranye hanya boleh teks `brownDark` dengan ukuran minimal 14 px dan bobot minimal 600.
- Teks putih tidak boleh diletakkan di atas oranye atau kuning.

## 4. Tipografi

- Font: **Plus Jakarta Sans** (bobot 400, 600, 800) lewat package `google_fonts`.
- Judul bobot 800, label bobot 600, isi bobot 400.

## 5. Bentuk

- Kartu: radius 16 sampai 20.
- Tombol dan input: radius 14. Tombol "Masuk" dan "Daftar" di layar auth berbentuk pil penuh.
- Chip: pil.
- Area ketuk minimal 44 px.
- Tanpa bayangan tebal. Gunakan garis `border` atau bayangan sangat tipis.

---

## 6. Komponen Bersama

Letakkan di `core/widgets/` dan pakai ulang di semua layar.

1. **AppHeader**: gradasi diagonal `brownDark` ke `brownHeader`, sudut bawah membulat 28. Teks berwarna cream atau putih. Varian:
   - (a) judul + subjudul, mis. "Verifikasi tempat / 4 menunggu"
   - (b) tombol kembali bulat putih 44 px di kiri dan ikon refresh di kanan (admin, Import, Moderasi, Favorit, Ulasan, Makan Apa)
   - (c) Beranda: lokasi kecil, sapaan, dan kolom cari pil putih
   - (d) Profil: avatar kuning dengan inisial, nama, email, pil peran "USER" kuning
2. **AuthHeader** (khusus Masuk): header tinggi dengan beberapa lingkaran transparan bernuansa cokelat, siluet mangkuk beruap di belakang, ubin logo cokelat tua berisi ikon garpu-sendok putih, tulisan "Kuliner Nusa", dan tepi bawah bergelombang. Gambar dekoratif (mangkuk, uap, daun) dibuat dengan `CustomPaint` atau shape sederhana, tanpa file gambar dan tanpa package baru. Motif daun oranye-kuning dipasang di samping judul layar Masuk dan Daftar.
3. **Tombol**:
   - `PrimaryButton`: latar brown, teks putih atau cream
   - `AccentButton`: latar yellow, teks brownDark, tebal
   - `OutlineButton`: border brown, latar putih, teks brown
   - `DangerOutlineButton`: border dan teks danger
4. **AppTextField**: varian *filled* (latar creamSoft, ikon di kiri, ikon mata untuk kata sandi, tanpa border; layar Masuk dan Daftar) dan varian *outlined* (latar putih, border `border`; layar lainnya).
5. **AppChip**:
   - filter: aktif = brown + teks cream, tidak aktif = putih + border
   - pilihan formulir: aktif = yellow + tanda centang. Pada "Cocok untuk" aktif = orange + tanda centang
   - Makan Apa: aktif = cream + border brown + tanda centang
6. **TagPill**:
   - cream + brownDark: status "Buka", "Pedas", "Pengguna", "ADMIN", "Anda"
   - yellow: kategori, mis. "Segar", "Makanan Berat"
   - orange + brownDark: "PLACE"
   - outlined: "Halal"
7. **CountBadge**: lencana bulat danger + teks putih untuk hitungan di navigasi admin.
8. **PlaceCard** (besar): foto atau gradasi, pil "Foto tempat", badge bintang kuning (bila ada data rating), nama, info muted. **PlaceListTile**: thumbnail 64 sampai 72 px radius 12, nama, info "kota · harga", tag. Bila tempat belum punya foto, pakai gradasi kuning ke oranye ke cokelat. Foto asli selalu diutamakan.
9. **TasteBar**: batang tinggi 8 px, track creamSoft. Pedas = orange, Manis = yellow, lainnya = brown.
10. **AppBottomNav**: latar putih, garis atas `border`, setiap item berupa **teks tanpa ikon**. Item aktif = pil cream dengan teks brown tebal. Item tidak aktif = muted.
    - Pengguna: Beranda, Jelajah, Makan Apa, Profil
    - Admin: Statistik, Verifikasi (+CountBadge), Atribut (+CountBadge), Pengaturan
11. **Slider**: track creamSoft, bagian aktif dan thumb brown.

Atur `ThemeData` (Material 3, ColorScheme dari palet, textTheme, tema tombol, input, chip, slider, navigasi) di `core/theme/app_theme.dart`.

---

## 7. Layar Pengguna

### Masuk
- `AuthHeader`.
- Judul "Selamat datang kembali" (rata tengah, motif daun di kanan) dan subjudul "Masuk ke akunmu".
- Field email dan kata sandi (filled, ikon surat, gembok, mata).
- Tautan "Lupa kata sandi?" (tebal, digarisbawahi, rata kanan).
- `AccentButton` pil "Masuk".
- Teks "Belum punya akun? **Daftar**" di bagian bawah.

### Daftar
- Tombol kembali bulat cream.
- Judul "Daftar" + "Buat akun barumu" + motif daun.
- Empat field filled: nama lengkap, email, kata sandi, konfirmasi kata sandi.
- `PrimaryButton` pil "Daftar".
- Teks "Sudah punya akun? **Masuk**".
- Bagian "Atau masuk dengan Google/Facebook" **jangan dibuat** kecuali loginnya sudah ada.

### Beranda
- `AppHeader` varian (c).
- Kartu cuaca berlatar cream dengan lingkaran kuning berisi suhu; judul dan subteks dari data cuaca yang sudah ada.
- Chip filter, judul "Rekomendasi untukmu" + "Lihat semua" (orangeText).
- Satu `PlaceCard` besar, lalu `PlaceListTile`.

### Jelajah
- Bagian atas berupa peta dengan kolom cari pil putih melayang.
- Penanda harga: brown dengan teks putih. Terpilih = yellow + teks brownDark.
- Tombol pil putih "Buka peta".
- Panel bawah radius 22: chip filter ("Dekat saya" aktif, "Buka", "Rp < 25rb"), teks "N tempat dalam 2 km" (muted), dan `PlaceListTile` dengan `TagPill`.

### Peta Penuh
- Bilah atas putih melayang: tombol kembali, kolom cari filled cream, tombol filter brown, ikon daftar.
- Penanda bulat bertepi putih: brown = biasa, orange = terpilih atau sorotan, mapGrey = tidak aktif (sesuaikan dengan status yang sudah ada di kode).
- Tombol lokasi persegi membulat putih di kanan bawah.
- Atribusi "© OpenStreetMap contributors" tetap tampil. Ubin peta OSM tidak perlu diberi warna khusus.

### Detail Tempat
- Foto atau gradasi selebar layar (tinggi sekitar 28% layar) dengan tombol kembali bulat putih dan, bila ada, tombol favorit bulat putih.
- Pil kategori kuning menempel di tepi bawah foto (tanpa panel melengkung).
- Di bawahnya: nama besar, pil "Buka" + jam buka, pil "Halal" outlined (bila ada), alamat + harga (muted), `TagPill`.
- Kartu "Menu Andalan" (daftar berpoin).
- Dua tombol: `PrimaryButton` "Buka Rute" dan `OutlineButton` "Pesan Online".
- Garis pemisah, judul "Ulasan (N)" + `AccentButton` "Tulis Ulasan".
- Teks "Belum ada ulasan. Jadilah yang pertama mengulas!" bila belum ada ulasan.
- "Profil rasa" (`TasteBar`) dan rating bintang hanya ditampilkan jika datanya ada.

### Makan Apa
- `AppHeader` varian (b).
- Kartu putih berisi: field "Total Budget (Rp)" outlined, stepper jumlah orang (tombol "-" cream bulat, angka, tombol "+" brown bulat; teks "Rp 35rb / orang" orangeText tebal), chip preferensi (varian Makan Apa), `PrimaryButton` "Cari rekomendasi".
- Teks bantuan di bawah kartu.
- `AccentButton` lebar penuh "Acak saja!".

### Favorit Saya
- `AppHeader` varian (b).
- Daftar `PlaceListTile` dengan pil "Buka" krem di kanan.

### Tulis Ulasan
- `AppHeader` varian (b).
- Nama tempat berukuran besar.
- "Beri Rating:" dengan lima bintang kuning besar.
- Kolom teks putih berlabel "Ceritakan Pengalamanmu:".
- "Foto (Maks. 3):" + ubin putus-putus brown "Tambah Foto".
- `AccentButton` lebar penuh "Kirim Ulasan".

### Profil & Pengaturan
- `AppHeader` varian (d).
- Seksi "Preferensi Kuliner": kartu baris label-nilai + chip menu.
- Seksi "Profil Seleraku": kartu `TasteBar` dengan nilai di kanan (Pedas = orange, Hangat = yellow, lainnya brown), tautan "Reset" (orangeText), `OutlineButton` "Buka Layar Seleraku Lengkap".
- Seksi "Radius Pencarian": kartu slider.
- Kartu cream "Pengingat Jam Makan" dengan lingkaran kuning.
- `PrimaryButton` "Keluar dari Akun", teks danger "Hapus Akun Permanen".

### Layar tanpa mockup
Splash, Onboarding, Riwayat, Seleraku lengkap, dan Pengaturan notifikasi: terapkan tema, header, tombol, dan chip yang sama **tanpa** mengarang tata letak baru dan tanpa mengubah alur.

---

## 8. Layar Admin

### Dashboard (tab Statistik)
- Header "Halo, *nama* / Dashboard Admin".
- Grid 2x2 kartu statistik: Pengguna (putih), Tempat (orange, teks brownDark), Ulasan (cream), Menunggu (yellow). Angka besar bobot 800.
- Kartu "Perlu perhatian": baris judul + subjudul + `CountBadge` atau pil (Menunggu verifikasi = yellow, Atribut belum lengkap = danger, Laporan ulasan = cream).
- Kartu "Aksi Cepat": tombol orange (teks brownDark) "Import Tempat (OpenStreetMap / Google)" yang boleh membungkus teks dua baris, serta tombol "Kelola Pengguna" dan "Moderasi Ulasan".
- "Terpopuler minggu ini" hanya jika datanya ada.

### Verifikasi Tempat
- Header "Verifikasi tempat / N menunggu".
- Chip filter: "Semua (N)" (aktif brown), "Pengguna (N)", "Google / OSM".
- Kartu per tempat: nama tebal + `TagPill` "Pengguna", alamat muted, "Atribut: belum lengkap · Rp..", dua tombol sebaris (`DangerOutlineButton` "Tolak", `AccentButton` "Verifikasi").

### Lengkapi Atribut
- Header + subjudul "N dari M selesai".
- Baris progres: teks kiri "N dari M selesai", kanan "X% selesai", batang orange di atas track creamSoft. Angka tetap dari data yang sudah ada.
- Kartu tempat (`TagPill`, nama, area).
- Kartu "Foto tempat" (ubin putus-putus cream "+ Unggah").
- Kartu "Tipe" dan "Sifat" (chip pilihan kuning).
- Kartu "Profil rasa": tiga slider dengan label nilai berupa pil cream, mis. "2 · Sedang".
- Kartu "Cocok untuk" (chip aktif orange).
- Kartu "Rentang harga per porsi" + `AccentButton` "Ubah".
- Di bawah: dua tombol "Lewati" (outline) dan "Simpan dan lanjut" (primary).

### Pengaturan
- Header "Bobot skor rekomendasi / Total harus 100%".
- Kartu lima slider (Selera, Cuaca, Waktu makan, Jarak, Budget) dengan persentase di kanan, pil kuning "Total 100%".
- Kartu "Aturan cuaca": baris label muted dan nilai tebal; nilai pertama orangeText.
- `PrimaryButton` "Simpan perubahan".
- `DangerOutlineButton` "Keluar dari Akun Admin".

### Kelola Pengguna
- Header varian (b) dengan judul di tengah.
- Kolom cari outlined.
- Baris pengguna: avatar bulat cream berinisial, nama tebal, email muted, `AccentButton` "↑ Jadikan Admin".
- Akun sendiri: kartu bertepi orange 1,5 px, `TagPill` "Anda" dan "ADMIN".

### Import Google Places
- Header varian (b).
- Dua field sebaris (dropdown "Kota Target" dan "Kata Kunci Kuliner") outlined.
- `AccentButton` lebar penuh "Cari & Pratinjau Tempat".
- Kotak info cream.
- Teks "Ditemukan: N (N baru, N duplikat)" dengan tautan "Pilih Baru" dan "Batal Semua" (orangeText).
- Kartu hasil: checkbox brown, nama, alamat muted, "Usulan:" + `TagPill`.
- Bilah bawah putih dengan `PrimaryButton` "Impor N Tempat Terpilih".

### Moderasi Laporan
- Header varian (b).
- Kartu: `TagPill` "PLACE" (orange) + "Pelapor: ...", alasan tebal, tempat terkait, `AccentButton` "Tandai Selesai" di kanan.

---

## 9. Urutan Kerja

Berhenti di akhir setiap tahap dan tunggu perintah "lanjut".

| Tahap | Cakupan |
|---|---|
| 1 | Tema (`app_theme.dart` + konstanta warna) dan semua komponen bersama di `core/widgets/`. Ubah screen hanya seperlunya agar app tetap berjalan. |
| 2 | Masuk dan Daftar |
| 3 | Beranda, Jelajah, Peta penuh, Detail tempat |
| 4 | Makan Apa, Favorit, Tulis Ulasan, Profil, dan layar tanpa mockup (Splash, Onboarding, Riwayat, dll.) |
| 5 | Seluruh layar admin. Jika terlalu besar, pecah menjadi (5a) Dashboard dan Verifikasi, lalu (5b) Atribut, Pengaturan, Kelola Pengguna, Import, Moderasi |

**Setiap tahap:**

1. Jalankan `flutter analyze` sampai 0 error.
2. Laporkan file yang diubah.
3. Laporkan layar yang perlu diuji manual.
4. Laporkan bagian mockup yang dilewati karena datanya tidak ada.
5. Berhenti dan tunggu "lanjut".

## 10. Catatan Mockup

- Mockup memakai chip terpilih dengan warna berbeda per layar (cokelat di filter, kuning di Atribut, oranye di "Cocok untuk", krem di Makan Apa). Ikuti apa adanya lewat varian `AppChip`.
- Ubin peta OpenStreetMap tidak diwarnai ulang. Yang berubah hanya penanda, kolom cari, dan tombol.
- Teks cokelat tua di atas kartu oranye ("Tempat" di dashboard) kontrasnya sekitar 4,2:1. Aman untuk angka besar, tetapi label kecilnya harus bobot 600 atau lebih.
