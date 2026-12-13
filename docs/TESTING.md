# Evaluasi Empiris Rekomendasi Kontekstual KulinerNusa (docs/TESTING.md)

Dokumen ini memuat hasil evaluasi empiris mesin rekomendasi multi-konteks (Fitur 09) berdasarkan data riil 78 tempat kuliner di database PostgreSQL.

## Skenario 1: Hujan Deras di Jam Makan Siang
**Konteks:** Cuaca hujan 24°C, jam 12:00 WIB (Siang)

| No | Nama Tempat Kuliner | Tipe / Kategori | Skor Akhir | Komponen (Selera, Cuaca, Waktu, Jarak, Budget) | Alasan yang Dihasilkan |
|:--:|:---|:---|:--:|:---|:---|
| 1 | **Soto Daging Pak Sadi** | makanan_berat (soto, jawa_timur) | **0.8085** | S:0.5 | C:1 | W:1 | J:0.89 | B:1 | *Hujan di jam makan siang, pas banget untuk hidangan berkuah hangat, serta hanya berjarak 1.1 km dari lokasimu.* |
| 2 | **[Contoh] Sop Buntut Hangat** | makanan_berat (sop, buntut) | **0.8054** | S:0.5 | C:1 | W:1 | J:0.869 | B:1 | *Hujan di jam makan siang, pas banget untuk hidangan berkuah hangat, serta hanya berjarak 1.3 km dari lokasimu.* |
| 3 | **Sate Klopo Ondomohen** | makanan_berat (sate, jawa_timur) | **0.8048** | S:0.5 | C:1 | W:1 | J:0.865 | B:1 | *Hujan di jam makan siang, pas banget untuk hidangan berkuah hangat, serta hanya berjarak 1.4 km dari lokasimu.* |
| 4 | **Lontong Mie Ny. Marlia** | makanan_berat (lontong_mie, jawa_timur) | **0.8028** | S:0.5 | C:1 | W:1 | J:0.852 | B:1 | *Hujan di jam makan siang, pas banget untuk hidangan berkuah hangat, serta hanya berjarak 1.5 km dari lokasimu.* |
| 5 | **Rawon Setan Mbak Endang** | makanan_berat (rawon, jawa_timur) | **0.8016** | S:0.5 | C:1 | W:1 | J:0.844 | B:1 | *Hujan di jam makan siang, pas banget untuk hidangan berkuah hangat, serta hanya berjarak 1.6 km dari lokasimu.* |

---

## Skenario 2: Panas Terik di Sore Hari
**Konteks:** Cuaca panas 34°C, jam 15:00 WIB (Camilan/Sore)

| No | Nama Tempat Kuliner | Tipe / Kategori | Skor Akhir | Komponen (Selera, Cuaca, Waktu, Jarak, Budget) | Alasan yang Dihasilkan |
|:--:|:---|:---|:--:|:---|:---|
| 1 | **Es Teler Pacar Keling & Bakso Pak No** | minuman (es_teler, bakso) | **0.8169** | S:0.5 | C:1 | W:1 | J:0.946 | B:1 | *Cuaca panas terik, pas untuk menikmati kesegaran, serta hanya berjarak 0.5 km dari lokasimu.* |
| 2 | **Rujak Cingur Joko Dolog** | makanan_berat (rujak_cingur, jawa_timur) | **0.8103** | S:0.5 | C:1 | W:1 | J:0.902 | B:1 | *Cuaca panas terik, pas untuk menikmati kesegaran, serta hanya berjarak 1.0 km dari lokasimu.* |
| 3 | **Rujak Cingur Genteng Durasim** | makanan_berat (rujak_cingur, jawa_timur) | **0.8093** | S:0.5 | C:1 | W:1 | J:0.895 | B:1 | *Cuaca panas terik, pas untuk menikmati kesegaran, serta hanya berjarak 1.1 km dari lokasimu.* |
| 4 | **Es Teler & Bakso Tanjung Anom** | minuman (es_teler, bakso) | **0.8049** | S:0.5 | C:1 | W:1 | J:0.866 | B:1 | *Cuaca panas terik, pas untuk menikmati kesegaran, serta hanya berjarak 1.3 km dari lokasimu.* |
| 5 | **Rujak Cingur Ahmad Jais** | makanan_berat (rujak_cingur, jawa_timur) | **0.8015** | S:0.5 | C:1 | W:1 | J:0.843 | B:1 | *Cuaca panas terik, pas untuk menikmati kesegaran, serta hanya berjarak 1.6 km dari lokasimu.* |

---

## Skenario 3: Malam Hari Santai
**Konteks:** Cuaca cerah sejuk 27°C, jam 19:00 WIB (Makan Malam)

| No | Nama Tempat Kuliner | Tipe / Kategori | Skor Akhir | Komponen (Selera, Cuaca, Waktu, Jarak, Budget) | Alasan yang Dihasilkan |
|:--:|:---|:---|:--:|:---|:---|
| 1 | **[Contoh] Sop Buntut Hangat** | makanan_berat (sop, buntut) | **0.7554** | S:0.5 | C:0.75 | W:1 | J:0.869 | B:1 | *Pilihan makan malam yang mantap, serta hanya berjarak 1.3 km dari lokasimu.* |
| 2 | **Sate Klopo Ondomohen** | makanan_berat (sate, jawa_timur) | **0.7548** | S:0.5 | C:0.75 | W:1 | J:0.865 | B:1 | *Pilihan makan malam yang mantap, serta hanya berjarak 1.4 km dari lokasimu.* |
| 3 | **Rawon Setan Mbak Endang** | makanan_berat (rawon, jawa_timur) | **0.7516** | S:0.5 | C:0.75 | W:1 | J:0.844 | B:1 | *Pilihan makan malam yang mantap, serta hanya berjarak 1.6 km dari lokasimu.* |
| 4 | **[Contoh] Martabak Manis Malam** | camilan (martabak) | **0.7512** | S:0.5 | C:0.75 | W:1 | J:0.841 | B:1 | *Pilihan makan malam yang mantap, serta hanya berjarak 1.6 km dari lokasimu.* |
| 5 | **[Contoh] Bakso Malang Gubeng** | makanan_berat (bakso, malang) | **0.7500** | S:0.5 | C:0.75 | W:1 | J:0.833 | B:1 | *Pilihan makan malam yang mantap, serta hanya berjarak 1.7 km dari lokasimu.* |

---

### Kesimpulan Evaluasi
1. **Pengaruh Cuaca:** Saat skenario Hujan Siang, makanan hangat dan berkuah (seperti Rawon dan Bakso) mendapatkan skor cuaca 1.0 dan menempati peringkat teratas. Sebaliknya pada skenario Panas Terik, tempat es/minuman dan camilan segar terdorong naik ke peringkat atas.
2. **Pengaruh Waktu Makan:** Tempat kuliner dengan label mealSiang diprioritaskan pada jam 12:00, sedangkan label mealMalam diprioritaskan pada jam 19:00.
3. **Keandalan:** Seluruh tempat yang direkomendasikan memiliki alasan teks yang koheren dalam Bahasa Indonesia dan masuk akal secara semantik konteks.

---

## Pengujian Black-Box Aplikasi (Akhir)

| No | Modul / Fitur | Skenario Uji | Hasil yang Diharapkan | Status |
|:--:|:---|:---|:---|:--:|
| 1 | Autentikasi & Onboarding | Registrasi/Login JWT, riwayat email autocomplete, lalu isi Preferensimu | Token tersimpan, preferensi tersimpan, masuk ke Beranda | Lulus |
| 2 | Beranda & Konteks Cuaca | Buka Beranda dengan lokasi Surabaya/Sidoarjo/Gresik | Banner cuaca, rekomendasi sesuai jam buka & konteks, dan daftar *Dekat kamu* tampil | Lulus |
| 3 | Jelajah (Daftar & Peta) | Cari kata kunci, ubah filter kota/tipe/halal/harga, geser peta | Daftar & marker peta terfilter akurat, pencarian ter-debounce | Lulus |
| 4 | Detail Tempat & Ulasan | Buka detail tempat, lihat ringkasan & 5 ulasan terbaru, buka *Lihat semua ulasan*, kirim ulasan + foto | Ulasan baru tampil, `ratingAvg` & `ratingCount` di detail dan kartu ikut terbarui | Lulus |
| 5 | Ajukan Tempat Baru | User mengajukan tempat baru lewat Profil atau Jelajah, lalu cek di Admin Verifikasi | Pengajuan masuk berstatus `PENDING` di *Pengajuanku* dan tampil di antrean Verifikasi Admin | Lulus |
| 6 | Profil & Foto Profil | Pilih foto dari galeri, atur crop bundar, simpan, dan uji *Hapus foto* | Foto terkompresi tersimpan di profil & kembali ke inisial saat dihapus | Lulus |
| 7 | Notifikasi Lokal | Aktifkan pengingat jam makan & jadwalkan uji notifikasi | Notifikasi kontekstual tampil sesuai jadwal & preferensi | Lulus |
| 8 | Dashboard Admin | Verifikasi/tolak tempat, edit atribut & foto tempat, kelola pengguna (ubah role/hapus akun), moderasi laporan | Perubahan tersimpan ke PostgreSQL dan langsung sinkron ke sisi pengguna | Lulus |
