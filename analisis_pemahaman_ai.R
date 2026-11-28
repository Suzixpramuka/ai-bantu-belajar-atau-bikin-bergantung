# =====================================================================
# Pengaruh ketergantungan, kebiasaan memverifikasi, dan kemampuan AI
# menjelaskan konsep terhadap pemahaman belajar mahasiswa Teknik
# Kelompok 3 | Statistika
#
# Y  = Pemahaman belajar    (Y1..Y3)
# X1 = Ketergantungan pada AI    (X1_1..X1_3)
# X2 = Kebiasaan memverifikasi   (X2_1..X2_3)
# X3 = Kemampuan AI menjelaskan  (X3_1..X3_3)
#
# Cara pakai:
#   1. Taruh file CSV dari Google Form di folder yang sama dengan skrip ini.
#      (Kalau file mentah tidak ada, skrip memakai data_survei_anonim.csv.)
#   2. Ganti isi FILE di bawah dengan nama file CSV Anda (di dalam skrip, bukan konsol).
#   3. install.packages(c("lmtest", "car"))   # sekali saja
#   4. setwd("C:/folder/anda")  lalu  source("analisis_pemahaman_ai.R", echo = TRUE)
# =====================================================================

library(lmtest)
library(car)

FILE  <- "Responde_Kuesioner_analisis_pemahamanAi_statistika.csv"
ALPHA <- 0.05
dir.create("hasil", showWarnings = FALSE)

if (file.exists(FILE)) {
  # Jalur 1: data mentah dari Google Form (berisi email, hanya ada di komputer kelompok)
  raw <- read.csv(FILE, check.names = FALSE, stringsAsFactors = FALSE)
  names(raw) <- trimws(names(raw))
  
  # ---------- 1. Siapkan data ----------
  cari <- function(pola) {
    i <- grep(pola, names(raw), ignore.case = TRUE)
    if (length(i) != 1)
      stop("Kolom untuk pola '", pola, "' ditemukan ", length(i),
           " kali (harus tepat 1). Cek teks pertanyaan di form.")
    raw[[i]]
  }
  label <- c("sangat tidak setuju" = 1, "tidak setuju" = 2, "netral" = 3,
             "setuju" = 4, "sangat setuju" = 5)
  lik <- function(x) {
    if (is.numeric(x)) return(x)
    y <- suppressWarnings(as.numeric(x))
    if (!anyNA(y)) return(y)
    unname(label[tolower(trimws(x))])
  }
  
  # ---------- Saring baris sebelum dibaca ----------
  # Persetujuan: buang yang menjawab "Tidak"
  ip <- grep("bersedia|kesediaan", names(raw), ignore.case = TRUE)
  if (length(ip) == 1) raw <- raw[!grepl("^tidak", tolower(trimws(raw[[ip]]))), ]
  # Email (bila dikumpulkan): buang jawaban ganda, ambil yang terakhir
  ie <- grep("^Email", names(raw), ignore.case = TRUE)
  if (length(ie) == 1) raw <- raw[!duplicated(tolower(trimws(raw[[ie]])), fromLast = TRUE), ]
  
  d <- data.frame(
    angkatan  = trimws(cari("^Angkatan")),
    prodi     = trimws(cari("Program studi")),
    ai        = trimws(cari("AI yang paling sering")),
    frekuensi = trimws(cari("Frekuensi")),
    tujuan    = trimws(cari("Tujuan utama")),
    X1_1 = lik(cari("sulit mengerjakan tugas")),
    X1_2 = lik(cari("membuka AI lebih dulu")),
    X1_3 = lik(cari("cemas atau terhambat")),
    X2_1 = lik(cari("mengecek ulang")),
    X2_2 = lik(cari("membandingkan jawaban")),
    X2_3 = lik(cari("menjalankan atau menguji")),
    X3_1 = lik(cari("menjelaskan konsep dengan cara")),
    X3_2 = lik(cari("menjelaskan ulang dengan contoh")),
    X3_3 = lik(cari("alasan di balik")),
    Y1   = lik(cari("lebih paham materi")),
    Y2   = lik(cari("menjelaskan kembali")),
    Y3   = lik(cari("mengerjakan soal serupa"))
  )
} else {
  # Jalur 2: data anonim yang ada di repositori GitHub
  cat("File mentah tidak ditemukan, memakai data_survei_anonim.csv\n")
  d <- read.csv("data_survei_anonim.csv", stringsAsFactors = FALSE)
}

kolom_butir <- c("X1_1","X1_2","X1_3","X2_1","X2_2","X2_3","X3_1","X3_2","X3_3","Y1","Y2","Y3")
stopifnot(!anyNA(d[, kolom_butir]))
stopifnot(all(unlist(d[, kolom_butir]) %in% 1:5))
n <- nrow(d)
cat("Jumlah responden dipakai: n =", n, "\n")
if (n < 50 || n > 100) cat("PERINGATAN: ketentuan tugas meminta 50-100 responden.\n")

if (file.exists(FILE)) write.csv(d, "data_survei_anonim.csv", row.names = FALSE)   # tanpa email

butir <- list(X1 = c("X1_1","X1_2","X1_3"), X2 = c("X2_1","X2_2","X2_3"),
              X3 = c("X3_1","X3_2","X3_3"), Y  = c("Y1","Y2","Y3"))

# ---------- 2. Profil responden ----------
for (v in c("angkatan","prodi","ai","frekuensi","tujuan")) {
  cat("\n", v, "\n"); print(table(d[[v]]))
  print(round(prop.table(table(d[[v]])) * 100, 1))
}

# ---------- 3. Validitas: Pearson butir vs total terkoreksi ----------
valid <- data.frame()
for (v in names(butir)) {
  total <- rowSums(d[, butir[[v]]])
  for (b in butir[[v]]) {
    uji <- cor.test(d[[b]], total - d[[b]])
    valid <- rbind(valid, data.frame(Variabel = v, Butir = b,
                                     r = round(unname(uji$estimate), 3), p = signif(uji$p.value, 3),
                                     Keputusan = ifelse(uji$p.value < ALPHA, "Valid", "TIDAK valid")))
  }
}
rt <- qt(1 - ALPHA/2, n - 2); r_tabel <- rt / sqrt(rt^2 + (n - 2))
cat("\n=== Uji validitas (r tabel 5% =", round(r_tabel, 3), ") ===\n")
print(valid, row.names = FALSE)
write.csv(valid, "hasil/validitas.csv", row.names = FALSE)

# ---------- 4. Reliabilitas: Cronbach's alpha ----------
alpha_cb <- function(x) {
  k <- ncol(x)
  k / (k - 1) * (1 - sum(apply(x, 2, var)) / var(rowSums(x)))
}
rel <- data.frame()
for (v in names(butir)) {
  a <- alpha_cb(d[, butir[[v]]])
  rel <- rbind(rel, data.frame(Variabel = v, Jumlah_butir = 3, Alpha = round(a, 3),
                               Keputusan = ifelse(a >= 0.7, "Reliabel", "Kurang reliabel")))
}
cat("\n=== Reliabilitas (batas 0,70) ===\n"); print(rel, row.names = FALSE)
write.csv(rel, "hasil/reliabilitas.csv", row.names = FALSE)

# Butir tidak valid dibuang dari skor variabel; butir yang dibuang dicetak
buang <- valid$Butir[valid$Keputusan != "Valid"]
if (length(buang)) cat("\nButir dibuang dari skor:", buang, "\n")

# ---------- 5. Skor variabel (rata-rata butir yang dipakai) ----------
skor <- as.data.frame(lapply(butir, function(b) rowMeans(d[, setdiff(b, buang), drop = FALSE])))

desk <- t(sapply(skor, function(x) c(mean = mean(x), sd = sd(x), min = min(x), max = max(x))))
cat("\n=== Deskriptif skor variabel (skala 1-5) ===\n"); print(round(desk, 2))
write.csv(round(desk, 3), "hasil/deskriptif.csv")

cat("\n=== Korelasi Pearson ===\n");  print(round(cor(skor), 3))
cat("\n=== Korelasi Spearman ===\n"); print(round(cor(skor, method = "spearman"), 3))
write.csv(round(cor(skor), 3), "hasil/korelasi.csv")

# ---------- 6. Regresi linear berganda ----------
m <- lm(Y ~ X1 + X2 + X3, data = skor)
print(summary(m)); print(confint(m)); print(anova(m))
s <- summary(m)
pF <- pf(s$fstatistic[1], 3, n - 4, lower.tail = FALSE)
cat(sprintf("\nF(3, %d) = %.2f; p %s; F tabel 5%% = %.2f; R2 = %.3f; R2 adj = %.3f\n",
            n - 4, s$fstatistic[1], ifelse(pF < 0.001, "< 0,001", sprintf("= %.3f", pF)),
            qf(1 - ALPHA, 3, n - 4), s$r.squared, s$adj.r.squared))

tabel <- data.frame(B = coef(m), SE = s$coefficients[, 2],
                    t = s$coefficients[, 3], p = s$coefficients[, 4], confint(m))
write.csv(round(tabel, 4), "hasil/koefisien_regresi.csv")

z <- as.data.frame(scale(skor))
beta_std <- coef(lm(Y ~ X1 + X2 + X3, data = z))[-1]
cat("\nBeta terstandar:\n"); print(round(beta_std, 3))

# ---------- 7. Asumsi klasik ----------
cat("\n=== Asumsi klasik ===\n")
print(shapiro.test(residuals(m)))                  # normalitas
print(bptest(m))                                   # heteroskedastisitas
print(bgtest(m, order = 1))                        # autokorelasi
print(dwtest(m))                                   # Durbin-Watson
print(resettest(m, power = 2, type = "fitted"))    # linearitas
cat("\nVIF:\n"); print(round(vif(m), 2))           # multikolinearitas
cat("\nOutlier (|residual terstandar| > 3):", sum(abs(rstandard(m)) > 3), "\n")

# ---------- 8. Evaluasi prediksi (RMSE) ----------
# (a) Pisah data: 80% latih, 20% uji. set.seed dikunci agar hasil bisa diulang.
set.seed(2026)
idx   <- sample(n, size = round(0.8 * n))
latih <- skor[idx, ];  uji <- skor[-idx, ]
m_lat <- lm(Y ~ X1 + X2 + X3, data = latih)
pred  <- predict(m_lat, newdata = uji)
rmse  <- function(a, b) sqrt(mean((a - b)^2))
mae   <- function(a, b) mean(abs(a - b))
rmse_uji  <- rmse(uji$Y, pred)
mae_uji   <- mae(uji$Y, pred)
rmse_base <- rmse(uji$Y, rep(mean(latih$Y), nrow(uji)))   # pembanding: tebak rata-rata
cat(sprintf("\n=== Evaluasi data uji (latih n = %d, uji n = %d) ===\n", nrow(latih), nrow(uji)))
cat(sprintf("RMSE data uji = %.3f; MAE = %.3f; RMSE pembanding (rata-rata) = %.3f\n",
            rmse_uji, mae_uji, rmse_base))

# (b) Leave-one-out cross-validation: lebih stabil untuk sampel kecil
h <- hatvalues(m)
rmse_loo <- sqrt(mean((residuals(m) / (1 - h))^2))
cat(sprintf("RMSE leave-one-out (n = %d) = %.3f\n", n, rmse_loo))
write.csv(data.frame(Ukuran = c("RMSE uji", "MAE uji", "RMSE pembanding", "RMSE LOO"),
                     Nilai = round(c(rmse_uji, mae_uji, rmse_base, rmse_loo), 3)),
          "hasil/evaluasi_rmse.csv", row.names = FALSE)

# ---------- 9. Gambar (300 dpi) ----------
png("hasil/aktual_vs_prediksi.png", 1500, 1500, res = 300)
plot(fitted(m), skor$Y, pch = 19, col = "#2a6fdb99",
     xlab = "Pemahaman prediksi (skala 1-5)", ylab = "Pemahaman aktual (skala 1-5)",
     main = paste0("Aktual vs prediksi (n = ", n, ")"))
abline(0, 1, col = "red", lwd = 2); dev.off()

png("hasil/diagnostik_residual.png", 2400, 1200, res = 300)
par(mfrow = c(1, 2)); plot(m, which = 1:2); dev.off()

png("hasil/beta_terstandar.png", 1800, 1200, res = 300)
barplot(beta_std, names.arg = c("Ketergantungan", "Verifikasi", "Penjelasan AI"),
        ylab = "Beta terstandar", col = "#2a6fdb",
        main = "Pengaruh relatif terhadap pemahaman belajar"); dev.off()

cat("\nSelesai. Lihat folder hasil/ dan file data_survei_anonim.csv\n")