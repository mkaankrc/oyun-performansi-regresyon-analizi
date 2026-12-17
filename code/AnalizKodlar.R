# ==============================================================================
# Oyun Performansini Etkileyen Faktorler - Coklu Dogrusal Regresyon Analizi
# Hacettepe Universitesi Istatistik Bolumu - IST366 Regresyon Cozumlemesi
# Not: Asagidaki akis ham veri (veriler.txt, N = 190) uzerinden kurgulanmistir.
# Depoda paylasilan cleaned_data.txt dosyasi, temizleme sonrasi olusan
# last_data asamasina (N = 156) karsilik gelmektedir.
# ==============================================================================

library(ggplot2)
library(nortest)
library(MASS)
library(GGally)
library(lmtest)
library(car)
library(perturb)
library(olsrr)
library(stats)

# 1. Veri Girisi ve Faktor Atamasi
data <- read.table("veriler.txt", header = TRUE)
names(data)
data$x4 <- as.factor(data$x4)

# Tanimlayici istatistikler
summary(data)

# 2. Dogrusallik ve Normallik Kontrolleri (Ham Veri)
pairs(data, main = "Dogrusallik Kontrolu")

qqnorm(data$y)
qqline(data$y)
ad.test(data$y)
lillie.test(data$y)

# Log donusumu ve normallik kontrolu
lny <- log(data$y)
qqnorm(lny)
qqline(lny)
ad.test(lny)
lillie.test(lny)

# Box-Cox donusumu
model <- lm(y ~ x1 + x2 + x3 + x4, data = data)
boxcox(model, lambda = seq(-2, 2, 0.1))

# 3. Boxplot ile Aykiri Deger Temizligi
boxplot(data$y, main = "Boxplot")

outliers <- boxplot.stats(data$y)$out
which(data$y %in% outliers)
data_clean <- data[!(data$y %in% outliers), ]

summary(data_clean)
pairs(data_clean, main = "Yeni Verilerle Dogrusallik Kontrolu")

qqnorm(data_clean$y)
qqline(data_clean$y)
ad.test(data_clean$y)
lillie.test(data_clean$y)

# 4. Ilk Model ve Art??k / Etkili Gozlem Incelemesi
sonuc <- lm(y ~ x1 + x2 + x3 + x4, data = data_clean)
summary(sonuc)

inf <- ls.diag(sonuc)
inf

k <- length(coef(sonuc)) - 1
n <- nrow(data_clean)
hat_threshold <- 2 * (k + 1) / n

indeks_cooks    <- which(inf$cooks > 4 / n)
indeks_hat      <- which(inf$hat > hat_threshold)
indeks_std_res  <- which(inf$std.res < -2 | inf$std.res > 2)
indeks_stud_res <- which(inf$stud.res < -3 | inf$stud.res > 3)

# Aykiri ve etkili gozlem indekslerinin birlestirilmesi
aykirilar <- union(
  union(indeks_cooks, indeks_hat),
  union(indeks_std_res, indeks_stud_res)
)
aykirilar

# Temizlenmis nihai veri seti (N = 156)
last_data <- data_clean[-aykirilar, ]
summary(last_data)

# 5. Nihai Veri Seti Kontrolleri ve Model Kurulumu
pairs(last_data, main = "Dogrusallik Kontrolu (Nihai Veri)")

qqnorm(last_data$y)
qqline(last_data$y)
ad.test(last_data$y)
lillie.test(last_data$y)

last_model <- lm(y ~ x1 + x2 + x3 + x4, data = last_data)
summary(last_model)

inf_last <- ls.diag(last_model)
inf_last

# Regresyon katsayilari icin %99 guven araliklari
confint(last_model, level = 0.99)

# 6. Varsayim Kontrolleri (Degisen Varyans, Oziliski, Coklu Baglanti)
par(mfrow = c(2, 2))
plot(
  predict(last_model),
  abs(inf_last$stud.res),
  ylab = "Studentized Residuals",
  xlab = "Predicted Value"
)

# Degisen varyanslilik (Breusch-Pagan ve artik modeli)
bptest(last_model)
summary(lm(abs(residuals(last_model)) ~ fitted(last_model)))

# Oziliski (Durbin-Watson)
dwtest(last_model)

# Coklu baglanti (VIF ve Condition Index)
vif(last_model)
ols_coll_diag(last_model)

# 7. Uyum Kestirimi ve On Kestirim (%95 Guven ve Tahmin Araliklari)
selected_obs <- last_data[5, ]
selected_obs

prediction_ci <- predict(
  last_model,
  newdata = selected_obs,
  interval = "confidence",
  level = 0.95
)

prediction_results <- data.frame(
  Gozlem_ID    = rownames(selected_obs),
  Gercek_Deger = selected_obs$y,
  Tahmin       = prediction_ci[, "fit"],
  Alt_Sinir    = prediction_ci[, "lwr"],
  Ust_Sinir    = prediction_ci[, "upr"]
)

new_observation <- data.frame(
  x1 = 7.5, # ornek deger
  x2 = 2.3, # ornek deger
  x3 = 3.8, # ornek deger
  x4 = factor(2, levels = c(1, 2, 3), labels = c(1, 2, 3)) # Kategori 2
)

prediction <- predict(
  last_model,
  newdata = new_observation,
  interval = "prediction",
  level = 0.95
)

result <- data.frame(
  Gercek_Deger       = NA, # Yeni gozlem oldugu icin bilinmiyor
  Tahmin             = prediction[, "fit"],
  Tahmin_Araligi_Alt = prediction[, "lwr"],
  Tahmin_Araligi_Ust = prediction[, "upr"]
)

# 5. gozleme ait uyum tahmini ve %95 guven araligi
print(prediction_results)

# Yeni gozleme ait tahmin ve %95 tahmin araligi
print(result)

# 8. Degisken Secimi Yontemleri (Forward, Backward, Stepwise AIC)
lm.null <- lm(y ~ 1, data = last_data)

forward <- step(lm.null, scope = ~ x1 + x2 + x3 + x4, direction = "forward")
summary(forward)

backward <- step(last_model, direction = "backward")
summary(backward)

step.model <- stepAIC(last_model, direction = "both", trace = FALSE)
summary(step.model)

# 9. Ridge Regresyon
ridge <- lm.ridge(y ~ x1 + x2 + x3 + x4, data = last_data, lambda = seq(0, 1, 0.05))
matplot(
  ridge$lambda,
  t(ridge$coef),
  type = "l",
  xlab = expression(lambda),
  ylab = expression(hat(beta))
)
abline(h = 0, lwd = 2)

ridge$coef
select(ridge)
ridge$coef[, ridge$lam == 0.0]