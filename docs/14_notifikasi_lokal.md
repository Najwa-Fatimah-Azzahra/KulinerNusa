# Fitur 14 (Opsional): Notifikasi Lokal Jam Makan

> **Konteks proyek:** baca `KulinerNusa_Prompt_v2.md` (terutama Bagian 8.9). Aplikasi: frontend Flutter + backend Express/TypeScript + REST API + PostgreSQL. **Dilarang Firebase/Supabase.** Dilarang meniru project orang lain. Jangan hardcode API key.
> **Lingkup:** kerjakan HANYA fitur di file ini. Jangan menambah fitur lain atau mengubah fitur yang sudah selesai kecuali diperlukan, dan sebutkan jika terpaksa.
> **Minggu target:** Minggu 5 (pangkas jika waktu mepet)

## Prasyarat
- Fitur 08 dan 09 selesai

## Tujuan
Pengingat jam makan tanpa FCM/Firebase, memakai notifikasi lokal terjadwal.

## Tugas Backend
- (tidak ada)

## Tugas Mobile (Flutter)
- `flutter_local_notifications`: jadwal sarapan, siang, malam; izin notifikasi Android 13+
- Isi pesan memakai rekomendasi terakhir dari API saat aplikasi dibuka (jelaskan batasan: tanpa push server)
- Pengaturan: aktif/nonaktif dan pilih jam

## Cara Menguji
- Atur jadwal 1-2 menit ke depan dan cek notifikasi muncul
- Matikan di pengaturan dan pastikan tidak muncul

## Kriteria Selesai
- [ ] Notifikasi terjadwal muncul dan bisa dimatikan
- [ ] Batasan tercatat di dokumentasi

## Bukti Progress untuk Dosen
- Screenshot notifikasi dan pengaturan

## Bahan Artikel (isi hanya hasil nyata)
- Keterbatasan: tanpa push notification server (bagian pembahasan)

## Cara Menyelesaikan
1. Kerjakan backend dulu, uji lewat Swagger/Postman, tunjukkan hasilnya.
2. Setelah aku konfirmasi, kerjakan mobile.
3. Di akhir tulis: apa yang selesai, cara menjalankan, apa yang belum, dan saran commit message. **Jangan lanjut ke fitur berikutnya sebelum aku konfirmasi.**
