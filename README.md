# Ketergantungan, Verifikasi, dan Penjelasan AI terhadap Pemahaman Belajar Mahasiswa Teknik

Tugas akhir mata kuliah Statistika (INF625103), Informatika, Fakultas Teknik, Universitas Sultan Ageng Tirtayasa, semester Gasal 2026/2027. Kelompok 3, tema AI pendukung kuliah dan coding.

## Pertanyaan penelitian

Banyak mahasiswa memakai ChatGPT, Gemini, Claude, dan sejenisnya untuk mengerjakan tugas dan belajar. Kami ingin tahu apakah pemakaian itu benar-benar terasa membantu pemahaman, dan faktor apa yang berkaitan dengannya. Tiga hal yang kami uji:

1. Seberapa bergantung seorang mahasiswa pada AI (X1).
2. Seberapa sering ia mengecek ulang jawaban AI (X2).
3. Seberapa baik AI menjelaskan konsep menurut pengalamannya (X3).

Ketiganya dibandingkan dengan pemahaman belajar yang dirasakan mahasiswa (Y).

Hipotesis yang diuji pada taraf signifikansi 5%:

| Kode | Hipotesis                                                       | Uji   |
| ---- | --------------------------------------------------------------- | ----- |
| H1   | Ketergantungan pada AI berpengaruh terhadap pemahaman belajar   | uji t |
| H2   | Kebiasaan memverifikasi berpengaruh terhadap pemahaman belajar  | uji t |
| H3   | Kemampuan AI menjelaskan berpengaruh terhadap pemahaman belajar | uji t |
| H4   | Ketiganya berpengaruh secara bersama-sama                       | uji F |

## Data

Data dikumpulkan lewat kuesioner online (Google Form) pada [26 November 2026]. Sebanyak 61 mahasiswa Fakultas Teknik mengisi, dan seluruhnya menyatakan bersedia datanya dipakai. Tidak ada jawaban ganda dan tidak ada sel kosong, jadi semua responden dianalisis.

Profil responden: 85,2% angkatan 2026 dan 68,9% dari Informatika. Sisanya dari Teknik Kimia (9,8%), Teknik Mesin (8,2%), Teknik Elektro (8,2%), Teknik Industri (3,3%), dan Teknik Sipil (1,6%). Sebanyak 52,5% memakai AI setiap hari. AI yang paling sering dipakai adalah ChatGPT (41,0%), disusul Gemini (29,5%) dan Claude (27,9%).

Kuesioner berisi 12 pernyataan berskala 1 (sangat tidak setuju) sampai 5 (sangat setuju), masing-masing variabel diukur dengan 3 butir. Skor variabel adalah rata-rata ketiga butirnya. Teks lengkap ada di `kuesioner.pdf`.

| Variabel            | Butir            | Contoh pernyataan                                                 |
| ------------------- | ---------------- | ----------------------------------------------------------------- |
| X1 Ketergantungan   | X1_1 sampai X1_3 | Saya merasa sulit mengerjakan tugas kuliah tanpa bantuan AI.      |
| X2 Verifikasi       | X2_1 sampai X2_3 | Saya mengecek ulang jawaban atau kode dari AI sebelum memakainya. |
| X3 Penjelasan AI    | X3_1 sampai X3_3 | AI menjelaskan konsep dengan cara yang mudah saya pahami.         |
| Y Pemahaman belajar | Y1 sampai Y3     | Setelah memakai AI, saya lebih paham materi kuliah.               |

## Metode

Analisis dilakukan dengan R. Urutannya:

1. Statistika deskriptif dan korelasi (Pearson, dengan Spearman sebagai pembanding karena data Likert bersifat ordinal).
2. Uji validitas dengan korelasi Pearson butir terhadap skor total terkoreksi (butir valid bila p < 0,05).
3. Uji reliabilitas dengan Cronbach's alpha (batas 0,70).
4. Regresi linear berganda dengan metode kuadrat terkecil, diuji dengan uji F, uji t, R², dan R² yang disesuaikan.
5. Uji asumsi klasik: Shapiro-Wilk (normalitas residual), Breusch-Pagan (heteroskedastisitas), Breusch-Godfrey dan Durbin-Watson (autokorelasi), RESET (linearitas), dan VIF (multikolinearitas). Outlier dicari lewat residual terstandar yang melebihi 3.
6. Evaluasi prediksi dengan RMSE. Data dibagi 80% latih (49 responden) dan 20% uji (12 responden) dengan `set.seed(2026)`, ditambah leave-one-out sebagai pembanding yang lebih stabil untuk sampel kecil.

## Hasil

**Kualitas kuesioner.** Semua 12 butir valid (r antara 0,54 dan 0,76, di atas r tabel 0,252 untuk n = 61). Semua variabel reliabel: alpha X1 = 0,796, X2 = 0,794, X3 = 0,817, dan Y = 0,828.

**Skor variabel (skala 1 sampai 5).**

| Variabel              | Rata-rata | SD   |
| --------------------- | --------- | ---- |
| Ketergantungan (X1)   | 3,52      | 0,73 |
| Verifikasi (X2)       | 4,09      | 0,67 |
| Penjelasan AI (X3)    | 3,93      | 0,67 |
| Pemahaman belajar (Y) | 3,88      | 0,68 |

**Model regresi (n = 61).** Model signifikan secara simultan, _F_(3, 57) = 40,55; _p_ < 0,001; R² = 0,681; R² adj. = 0,664.

| Variabel            | B      | SE    | t     | p       | Beta   |
| ------------------- | ------ | ----- | ----- | ------- | ------ |
| Konstanta           | 0,552  | 0,379 | 1,46  | 0,150   |        |
| Ketergantungan (X1) | -0,213 | 0,075 | -2,86 | 0,006   | -0,229 |
| Verifikasi (X2)     | 0,513  | 0,090 | 5,69  | < 0,001 | 0,511  |
| Penjelasan AI (X3)  | 0,503  | 0,086 | 5,83  | < 0,001 | 0,501  |

Variabel dependen: skor pemahaman belajar. Dengan hasil ini H1, H2, H3, dan H4 didukung data.

Kebiasaan memverifikasi dan kemampuan AI menjelaskan sama-sama berhubungan positif dengan pemahaman, dengan besar pengaruh yang hampir sama. Ketergantungan berhubungan negatif. Perlu dicatat, korelasi sederhana X1 dan Y hampir nol (r = 0,06). Tanda negatifnya baru muncul setelah X2 dan X3 dikendalikan, jadi sebaiknya dibaca dengan hati-hati.

**Asumsi klasik.** Semua terpenuhi: Shapiro-Wilk p = 0,228; Breusch-Pagan p = 0,626; Breusch-Godfrey p = 0,211; RESET p = 0,339; Durbin-Watson = 1,68; VIF antara 1,15 dan 1,44; tidak ada outlier.

**Evaluasi prediksi.**

| Ukuran                            | Nilai |
| --------------------------------- | ----- |
| RMSE data uji (n = 12)            | 0,438 |
| MAE data uji                      | 0,398 |
| RMSE jika hanya menebak rata-rata | 0,636 |
| RMSE leave-one-out (n = 61)       | 0,403 |

Model meleset sekitar 0,4 poin pada skala 1 sampai 5 dan lebih akurat daripada menebak rata-rata.

## Keterbatasan

- Sampel tidak merata. Mayoritas responden angkatan 2026 dan dari Informatika, jadi hasil belum tentu berlaku untuk seluruh mahasiswa Teknik.
- Semua variabel berupa persepsi yang dilaporkan sendiri oleh responden, bukan pengukuran pemahaman yang sebenarnya.
- Data bersifat survei satu waktu, sehingga yang ditemukan adalah hubungan, bukan sebab-akibat.
- Tiap variabel hanya diukur dengan 3 butir.
- Data uji hanya 12 responden, sehingga RMSE data uji kurang stabil.
- Responden dijaring lewat penyebaran form, bukan pengambilan sampel acak.
- Skor rata-rata butir Likert diperlakukan sebagai data interval, praktik yang umum tetapi tetap sebuah asumsi. Korelasi Spearman dilaporkan sebagai pembanding.
- Semua variabel diisi oleh responden yang sama dalam satu kuesioner, sehingga sebagian hubungan bisa muncul karena cara menjawab, bukan karena hubungan yang sebenarnya.
- Responden tidak diurutkan menurut waktu secara bermakna, sehingga uji autokorelasi (Breusch-Godfrey, Durbin-Watson) dilaporkan untuk melengkapi lima uji asumsi, dan tidak banyak menambah informasi pada data survei seperti ini.

## Isi repositori

```
.
├── README.md
├── KuesionerPemahamanAi.pdf              kuesioner yang disebarkan
├── data_survei_anonim.csv     jawaban 61 responden, tanpa email
├── analisis_pemahaman_ai.R    kode analisis
└── hasil/
    ├── validitas.csv
    ├── reliabilitas.csv
    ├── deskriptif.csv
    ├── korelasi.csv
    ├── koefisien_regresi.csv
    ├── evaluasi_rmse.csv
    ├── aktual_vs_prediksi.png
    ├── diagnostik_residual.png
    └── beta_terstandar.png
```

Kolom `data_survei_anonim.csv`: lima kolom profil responden (`angkatan`, `prodi`, `ai`, `frekuensi`, `tujuan`) dan 12 kolom butir (`X1_1` sampai `Y3`). Data mentah dari Google Form tidak diunggah karena memuat alamat email responden.

## Cara menjalankan ulang

Dibutuhkan R (versi yang kami pakai: `R version 4.6.1 (2026-06-24 ucrt)` ) dan dua paket:

```r
install.packages(c("lmtest", "car"))
```

Unduh repositori ini, lalu di R atur folder kerja ke folder hasil unduhan dan jalankan:

```r
setwd("C:/lokasi/folder/repositori")
source("analisis_pemahaman_ai.R", echo = TRUE)
```

Karena data mentah tidak ada di repositori, skrip otomatis memakai `data_survei_anonim.csv`. Hasil akan muncul di konsol dan di folder `hasil/`. Angka yang harus sama dengan tabel di atas: n = 61, _F_(3, 57) = 40,55, R² = 0,681, dan RMSE data uji = 0,438.

## Anggota Kelompok 3

| Nama                   | NIM          |
| ---------------------- | ------------ |
| Syahril Amri         | 3337260021 |
| Galang Adi Apriyanto | 3337260110 |
| Fathar Razza Adam    | 3337260052 |
| Arsya Faiz Al Hasby  | 3337260135 |
| Muhammad Dandi Gazali| 3337260156 |

Dosen pengampu: Ferdian Bangkit Wijaya, S.Stat., M.Si. dan Miftahus Sholihin, M.Si.
