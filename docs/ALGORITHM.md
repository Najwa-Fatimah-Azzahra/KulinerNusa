# Dokumen Spesifikasi Algoritma Rekomendasi KulinerNusa

Dokumen ini mendefinisikan formula matematis, representasi vektor fitur, normalisasi, dan contoh perhitungan langkah demi langkah untuk mesin rekomendasi KulinerNusa (Fitur 07).

---

## 1. Arsitektur & Alur Rekomendasi

Sistem rekomendasi KulinerNusa menggunakan pendekatan **Content-Based Filtering** yang dipadukan dengan **Multi-Criteria Scoring** (Selera, Jarak Geografis, dan Budget).

```
                      [ Database Tempat Kuliner ]
                                   │
                                   ▼
                       [ Tahap 1: Hard Filter ]
      (Tutup / Non-Halal / Jarak > Radius / Harga > 1.3x Budget / Belum VERIFIED)
                                   │
                                   ▼ (Kandidat Lolos)
                    [ Tahap 2: Komputasi Skor ]
         ┌─────────────────────────┼─────────────────────────┐
         ▼                         ▼                         ▼
  [ Skor Selera ]            [ Skor Jarak ]           [ Skor Budget ]
 (Cosine Similarity)     (Peluruhan Haversine)     (Kesesuaian Rentang)
         │                         │                         │
         └─────────────────────────┼─────────────────────────┘
                                   ▼
                       [ Tahap 3: Skor Gabungan ]
            S_akhir = w_selera*S_selera + w_jarak*S_jarak + w_budget*S_budget
                                   │
                                   ▼
             [ Tahap 4: Ranking & Generator Penjelasan ]
           (Top-N Rekomendasi + Kalimat Alasan Ramah Pengguna)
```

---

## 2. Tahap 1: Hard Filter (Penyaringan Awal)

Kandidat tempat kuliner harus memenuhi seluruh kriteria berikut sebelum dihitung skornya:
1. **Status Verifikasi:** `place.status == 'VERIFIED'`
2. **Status Buka/Tutup:** `place.isOpen == true` pada jam lokal (WIB).
3. **Kesesuaian Halal:** Jika `user.halalOnly == true`, maka `place.halal` wajib `true`.
4. **Batas Jarak:** $d \le R_{\text{user}}$ (di mana $d$ adalah jarak Haversine dan $R_{\text{user}}$ adalah radius pencarian pengguna, default 5 km).
5. **Batas Toleransi Budget:** $P_{\text{min}} \le 1.3 \times B_{\text{max}}$ (harga minimum tempat tidak boleh melampaui 130% budget maksimal pengguna).

---

## 3. Tahap 2 & 3: Formula Matematis Komponen Skor

Setiap komponen skor dinormalisasi ke rentang nilai $[0.0, 1.0]$.

### A. Skor Selera ($S_{\text{selera}}$) — Cosine Similarity
Vektor preferensi pengguna ($\vec{u}$) dan vektor atribut tempat ($\vec{p}$) dipetakan pada dimensi fitur yang sama:
* **Dimensi Rasa (0.0 – 1.0):**
  * `pedas`: level (0–3) dinormalisasi dengan dibagi 3.
  * `manis`: level (0–3) dinormalisasi dengan dibagi 3.
  * `gurih`: level (0–3) dinormalisasi dengan dibagi 3.
* **Dimensi Tekstur/Sifat (0.0 atau 1.0):**
  * `kuah`, `hangat`, `dingin`, `berat`, `ringan`.
* **Dimensi Kategori Masakan (0.0 – 1.0):**
  * Vektor biner/bobot untuk tag masakan (misal: `rawon`, `soto`, `bebek`, `bakso`, `penyetan`, dll).

Formula **Cosine Similarity**:
$$S_{\text{selera}} = \cos(\theta) = \frac{\vec{u} \cdot \vec{p}}{\|\vec{u}\| \|\vec{p}\|} = \frac{\sum_{i=1}^n u_i \cdot p_i}{\sqrt{\sum_{i=1}^n u_i^2} \sqrt{\sum_{i=1}^n p_i^2}}$$

Jika salah satu vektor bernilai 0 (kosong), nilai default $S_{\text{selera}} = 0.5$.

---

### B. Skor Jarak ($S_{\text{jarak}}$) — Linear Decay Haversine
Dihitung berdasarkan jarak riil $d$ (km) terhadap radius maksimum $R$ (km):
$$S_{\text{jarak}} = \max\left(0, 1 - \frac{d}{R}\right)$$
* Jarak $0\text{ km}$ (sangat dekat) $\rightarrow S_{\text{jarak}} = 1.0$.
* Tepat di batas radius $R$ $\rightarrow S_{\text{jarak}} = 0.0$.

---

### C. Skor Budget ($S_{\text{budget}}$)
Dihitung dari harga rata-rata tempat kuliner $P_{\text{avg}} = \frac{P_{\text{min}} + P_{\text{max}}}{2}$ dibandingkan rentang budget pengguna $[B_{\text{min}}, B_{\text{max}}]$:

1. **Ideal (Dalam Budget):**
   Jika $B_{\text{min}} \le P_{\text{avg}} \le B_{\text{max}}$, maka $S_{\text{budget}} = 1.0$.
2. **Hemat (Di bawah Budget Minimal):**
   Jika $P_{\text{avg}} < B_{\text{min}}$, tempat tetap terjangkau:
   $$S_{\text{budget}} = 0.9 + 0.1 \times \frac{P_{\text{avg}}}{B_{\text{min}}}$$
3. **Melebihi Budget (Toleransi hingga 130%):**
   Jika $B_{\text{max}} < P_{\text{avg}} \le 1.3 \times B_{\text{max}}$, skor menurun secara linear:
   $$S_{\text{budget}} = 1.0 - \frac{P_{\text{avg}} - B_{\text{max}}}{0.3 \times B_{\text{max}}}$$
4. **Di atas 130%:** $S_{\text{budget}} = 0.0$.

---

### D. Formula Skor Akhir Dasar ($S_{\text{akhir}}$)
Untuk versi dasar (Fitur 07), bobot komponen adalah:
* Bobot Selera ($w_{\text{selera}}$) = **0.50**
* Bobot Jarak ($w_{\text{jarak}}$) = **0.25**
* Bobot Budget ($w_{\text{budget}}$) = **0.25**

$$S_{\text{akhir}} = (0.50 \times S_{\text{selera}}) + (0.25 \times S_{\text{jarak}}) + (0.25 \times S_{\text{budget}})$$

*(Catatan: Bobot disimpan di konfigurasi `app_config` sehingga dapat disesuaikan di masa mendatang).*

---

## 4. Tahap 4: Generator Penjelasan (*Explanation Builder*)

Kalimat alasan disusun berdasarkan 2 faktor kontributor nilai tertinggi:
* Jika $S_{\text{selera}} \ge 0.75$: `"Sesuai selera makanan berkuah & gurih favoritmu"`
* Jika $S_{\text{jarak}} \ge 0.70$: `"Hanya berjarak {d} km dari lokasimu"`
* Jika $S_{\text{budget}} \ge 0.90$: `"Sangat ramah di kantong sesuai budgetmu"`

Contoh kalimat gabungan:
> *"Cocok dengan selera rawon berkuah favoritmu dan hanya 1.2 km dari lokasimu."*

---

## 5. Simulasi & Contoh Perhitungan Manual dengan Angka

### A. Profil Pengguna Simulasi
* **Nama:** Budi
* **Preferensi:** Halal Only = `true`, Budget: Rp 15.000 – Rp 35.000 ($B_{\text{min}}=15000, B_{\text{max}}=35000$).
* **Lokasi Pengguna:** Surabaya Pusat (-7.2575, 112.7521), Radius $R = 5\text{ km}$.
* **Vektor Selera Pengguna ($\vec{u}$)** pada dimensi:
  `[pedas, manis, gurih, kuah, hangat, dingin, berat, ringan, rawon, bebek, es]`
  $$\vec{u} = [0.67, 0.20, 0.90, 0.90, 0.80, 0.10, 0.80, 0.20, 0.90, 0.50, 0.10]$$
  Panjang vektor $\|\vec{u}\| = \sqrt{0.67^2 + 0.2^2 + 0.9^2 + 0.9^2 + 0.8^2 + 0.1^2 + 0.8^2 + 0.2^2 + 0.9^2 + 0.5^2 + 0.1^2} = \sqrt{4.2889} \approx \mathbf{2.0709}$

---

### B. Tiga Kandidat Tempat Kuliner

#### Tempat 1: Rawon Setan Embong Malang
* **Atribut:** Halal = `true`, Status = `VERIFIED`, Buka = `true`.
* **Harga:** Rp 25.000 – Rp 35.000 $\rightarrow P_{\text{avg}} = 30.000$.
* **Jarak:** $1.2\text{ km}$.
* **Vektor Tempat ($\vec{p}_1$):**
  `[pedas(1/3), manis(0), gurih(3/3), kuah(1), hangat(1), dingin(0), berat(1), ringan(0), rawon(1), bebek(0), es(0)]`
  $$\vec{p}_1 = [0.33, 0.0, 1.0, 1.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 0.0]$$
  Panjang vektor $\|\vec{p}_1\| = \sqrt{0.33^2 + 0 + 1 + 1 + 1 + 0 + 1 + 0 + 1 + 0 + 0} = \sqrt{5.1089} \approx \mathbf{2.2603}$

* **1. Skor Selera ($S_{\text{selera}}$):**
  $$\vec{u} \cdot \vec{p}_1 = (0.67 \times 0.33) + 0 + (0.9 \times 1) + (0.9 \times 1) + (0.8 \times 1) + 0 + (0.8 \times 1) + 0 + (0.9 \times 1) + 0 + 0$$
  $$\vec{u} \cdot \vec{p}_1 = 0.2211 + 0.9 + 0.9 + 0.8 + 0.8 + 0.9 = 4.5211$$
  $$S_{\text{selera}} = \frac{4.5211}{2.0709 \times 2.2603} = \frac{4.5211}{4.6808} \approx \mathbf{0.9659}$$

* **2. Skor Jarak ($S_{\text{jarak}}$):**
  $$S_{\text{jarak}} = 1 - \frac{1.2}{5.0} = 1 - 0.24 = \mathbf{0.7600}$$

* **3. Skor Budget ($S_{\text{budget}}$):**
  $P_{\text{avg}} = 30.000$ berada dalam $[15.000, 35.000] \rightarrow S_{\text{budget}} = \mathbf{1.0000}$.

* **4. Skor Akhir ($S_{\text{akhir}}$):**
  $$S_{\text{akhir}} = (0.50 \times 0.9659) + (0.25 \times 0.7600) + (0.25 \times 1.0000)$$
  $$S_{\text{akhir}} = 0.4830 + 0.1900 + 0.2500 = \mathbf{0.9230}$$

---

#### Tempat 2: Bebek Sinjay Tidar
* **Atribut:** Halal = `true`, Status = `VERIFIED`, Buka = `true`.
* **Harga:** Rp 22.000 – Rp 28.000 $\rightarrow P_{\text{avg}} = 25.000$.
* **Jarak:** $2.5\text{ km}$.
* **Vektor Tempat ($\vec{p}_2$):**
  `[pedas(2/3), manis(0), gurih(3/3), kuah(0), hangat(1), dingin(0), berat(1), ringan(0), rawon(0), bebek(1), es(0)]`
  $$\vec{p}_2 = [0.67, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 0.0, 1.0, 0.0]$$
  Panjang vektor $\|\vec{p}_2\| = \sqrt{0.67^2 + 0 + 1 + 0 + 1 + 0 + 1 + 0 + 0 + 1 + 0} = \sqrt{4.4489} \approx \mathbf{2.1092}$

* **1. Skor Selera ($S_{\text{selera}}$):**
  $$\vec{u} \cdot \vec{p}_2 = (0.67 \times 0.67) + 0 + (0.9 \times 1) + 0 + (0.8 \times 1) + 0 + (0.8 \times 1) + 0 + 0 + (0.5 \times 1) + 0$$
  $$\vec{u} \cdot \vec{p}_2 = 0.4489 + 0.9 + 0.8 + 0.8 + 0.5 = 3.4489$$
  $$S_{\text{selera}} = \frac{3.4489}{2.0709 \times 2.1092} = \frac{3.4489}{4.3679} \approx \mathbf{0.7896}$$

* **2. Skor Jarak ($S_{\text{jarak}}$):**
  $$S_{\text{jarak}} = 1 - \frac{2.5}{5.0} = 1 - 0.50 = \mathbf{0.5000}$$

* **3. Skor Budget ($S_{\text{budget}}$):**
  $P_{\text{avg}} = 25.000$ berada dalam $[15.000, 35.000] \rightarrow S_{\text{budget}} = \mathbf{1.0000}$.

* **4. Skor Akhir ($S_{\text{akhir}}$):**
  $$S_{\text{akhir}} = (0.50 \times 0.7896) + (0.25 \times 0.5000) + (0.25 \times 1.0000)$$
  $$S_{\text{akhir}} = 0.3948 + 0.1250 + 0.2500 = \mathbf{0.7698}$$

---

#### Tempat 3: Zangrandi Ice Cream
* **Atribut:** Halal = `true`, Status = `VERIFIED`, Buka = `true`.
* **Harga:** Rp 35.000 – Rp 45.000 $\rightarrow P_{\text{avg}} = 40.000$.
* **Jarak:** $1.0\text{ km}$.
* **Vektor Tempat ($\vec{p}_3$):**
  `[pedas(0), manis(3/3), gurih(0), kuah(0), hangat(0), dingin(1), berat(0), ringan(1), rawon(0), bebek(0), es(1)]`
  $$\vec{p}_3 = [0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 1.0, 0.0, 0.0, 1.0]$$
  Panjang vektor $\|\vec{p}_3\| = \sqrt{0 + 1 + 0 + 0 + 0 + 1 + 0 + 1 + 0 + 0 + 1} = \sqrt{4} = \mathbf{2.0000}$

* **1. Skor Selera ($S_{\text{selera}}$):**
  $$\vec{u} \cdot \vec{p}_3 = 0 + (0.2 \times 1) + 0 + 0 + 0 + (0.1 \times 1) + 0 + (0.2 \times 1) + 0 + 0 + (0.1 \times 1)$$
  $$\vec{u} \cdot \vec{p}_3 = 0.2 + 0.1 + 0.2 + 0.1 = 0.6000$$
  $$S_{\text{selera}} = \frac{0.6000}{2.0709 \times 2.0000} = \frac{0.6000}{4.1418} \approx \mathbf{0.1449}$$

* **2. Skor Jarak ($S_{\text{jarak}}$):**
  $$S_{\text{jarak}} = 1 - \frac{1.0}{5.0} = 1 - 0.20 = \mathbf{0.8000}$$

* **3. Skor Budget ($S_{\text{budget}}$):**
  $P_{\text{avg}} = 40.000$ (melebihi budget max 35.000, batas toleransi $1.3 \times 35.000 = 45.500$).
  $$S_{\text{budget}} = 1.0 - \frac{40.000 - 35.000}{0.3 \times 35.000} = 1.0 - \frac{5.000}{10.500} = 1.0 - 0.4762 = \mathbf{0.5238}$$

* **4. Skor Akhir ($S_{\text{akhir}}$):**
  $$S_{\text{akhir}} = (0.50 \times 0.1449) + (0.25 \times 0.8000) + (0.25 \times 0.5238)$$
  $$S_{\text{akhir}} = 0.0725 + 0.2000 + 0.1310 = \mathbf{0.4035}$$

---

### C. Ringkasan Peringkat Rekomendasi

| Peringkat | Tempat Kuliner | Skor Selera (50%) | Skor Jarak (25%) | Skor Budget (25%) | Skor Akhir ($S_{\text{akhir}}$) | Alasan yang Dihasilkan |
| :---: | :--- | :---: | :---: | :---: | :---: | :--- |
| **#1** | **Rawon Setan Embong Malang** | **0.9659** | 0.7600 | 1.0000 | **0.9230** | *"Sangat cocok dengan selera rawon gurih berkuah favoritmu, harga pas di kantong, dan hanya 1.2 km dari lokasimu."* |
| **#2** | **Bebek Sinjay Tidar** | 0.7896 | 0.5000 | 1.0000 | **0.7698** | *"Cocok dengan kesukaanmu pada bebek gurih pedas dan pas dengan anggaranmu (2.5 km)."* |
| **#3** | **Zangrandi Ice Cream** | 0.1449 | **0.8000** | 0.5238 | **0.4035** | *"Sangat dekat (1.0 km), tetapi kurang sesuai dengan preferensi makanan utama gurih berkuah."* |

Hasil simulasi membuktikan algoritma berhasil memprioritaskan tempat yang paling relevan dengan profil pengguna secara objektif dan matematis.
