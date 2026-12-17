# Oyun Performansını Etkileyen Faktörler — Çoklu Doğrusal Regresyon Analizi

Bu depo, video oyunlarında oyuncu skorunu etkileyen faktörleri (oyun süresi, ekipman kalitesi, harita zorluğu ve oyun türü) **R** kullanarak çoklu doğrusal regresyon, varsayım testleri, değişken seçimi ve Ridge regresyon yöntemleriyle inceleyen istatistiksel modelleme çalışmasını içermektedir.

**Hacettepe Üniversitesi İstatistik Bölümü — İST366 Regresyon Çözümlemesi** dersi kapsamında hazırlanmıştır.

---

## Değişkenler ve Veri Seti

- **Bağımlı Değişken (`y`):** Oyuncu Skoru (sürekli)
- **Bağımsız Değişkenler:**
  - `x1`: Oyun Süresi (saat)
  - `x2`: Ekipman Kalitesi Puanı (-5 ile +5 arası)
  - `x3`: Harita / Seviye Zorluk Derecesi
  - `x4`: Oyun Türü (kategorik — `1`: FPS [Referans], `2`: RPG, `3`: Strateji)
- **Gözlem Sayısı:** Ham veri seti $N = 190$ gözlemden oluşmaktadır. Boxplot ile 11 uç değerin ($N = 179$) ve ardından artık/etkili gözlem analizleriyle (Standartlaştırılmış Artıklar, Studentize Artıklar, Cook Uzaklığı, Leverage) aykırı gözlemlerin temizlenmesiyle nihai analizler **$N = 156$** gözlem (`42` FPS, `61` RPG, `53` Strateji) üzerinden gerçekleştirilmiştir.

---

## Uygulanan Yöntemler ve Temel Bulgular

### 1. Normallik ve Veri Temizliği
- Ham veride normallik varsayımı sağlanmadığından Log ve Box-Cox dönüşümleri incelenmiş; ardından Boxplot ve artık analizleriyle aykırı/etkili gözlemler çıkarılmıştır.
- Nihai veri setinde (`N = 156`) normallik varsayımı sağlanmıştır:
  - **Anderson-Darling Testi:** $A = 0.3274$, $p = 0.5161 > 0.05$
  - **Lilliefors (KS) Testi:** $D = 0.0512$, $p = 0.4049 > 0.05$

### 2. Nihai Çoklu Doğrusal Regresyon Modeli
$$\hat{y} = 2.9367 + 10.8029\,x_1 + 3.4677\,x_2 - 2.7853\,x_3 - 9.9286\,x_{4\_2} - 9.9748\,x_{4\_3}$$

| Değişken | Katsayı ($\hat{\beta}$) | Std. Hata | $t$-değeri | $p$-değeri | %99 Güven Aralığı |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Sabit Terim** | $2.9367$ | $0.2215$ | $13.26$ | $< 2\times 10^{-16}$ | $[2.3588,\; 3.5146]$ |
| **x1 (Oyun Süresi)** | $10.8029$ | $0.0415$ | $260.12$ | $< 2\times 10^{-16}$ | $[10.6945,\; 10.9112]$ |
| **x2 (Ekipman Kalitesi)** | $3.4677$ | $0.0532$ | $65.24$ | $< 2\times 10^{-16}$ | $[3.3291,\; 3.6064]$ |
| **x3 (Harita Zorluğu)** | $-2.7853$ | $0.0383$ | $-72.73$ | $< 2\times 10^{-16}$ | $[-2.8852,\; -2.6854]$ |
| **x4_2 (RPG vs. FPS)** | $-9.9286$ | $0.0326$ | $-304.48$ | $< 2\times 10^{-16}$ | $[-10.0137,\; -9.8436]$ |
| **x4_3 (Strateji vs. FPS)** | $-9.9748$ | $0.0338$ | $-295.33$ | $< 2\times 10^{-16}$ | $[-10.0629,\; -9.8867]$ |

- **Model Uyumu:** $R^2 = 0.9998$, Düzeltilmiş $R^2 = 0.9998$, Artık Standart Hata $= 0.1607$ ($df = 150$)
- **Genel Anlamlılık:** $F(5, 150) = 1.602 \times 10^5$, $p < 2.2 \times 10^{-16}$

### 3. Varsayım Tanı Testleri
- **Değişen Varyanslılık:** Breusch-Pagan testi anlamlı ($BP = 15.147$, $p = 0.0098$); mutlak artıklar ile tahmin değerleri arasındaki yardımcı regresyon ise anlamsız ($p = 0.3112$) bulunmuştur.
- **Öz İlişki (Durbin-Watson):** $DW = 2.1032$, $p = 0.685 > 0.05$ (birinci dereceden otokorelasyon tespit edilmemiştir).
- **Çoklu Bağlantı:** `x2` ($VIF = 15.12$), `x1` ($VIF = 8.81$) ve `x3` ($VIF = 7.28$) değişkenleri ile durum indeksi ($CI_{\max} = 63.69$) ciddi düzeyde çoklu bağlantıya işaret etmektedir.

### 4. Kestirim, Değişken Seçimi ve Ridge Regresyon
- **Uyum Kestirimi (%95 GA — 5. Gözlem, Gerçek $y = 70.2620$):** Tahmin $= 70.2741$, aralık $[70.2099,\; 70.3383]$
- **Ön Kestirim (%95 TA — Yeni Gözlem):** Tahmin $= 71.4213$, aralık $[71.0982,\; 71.7444]$
- **Değişken Seçimi (Forward, Backward, Stepwise AIC):** Üç yöntem de en düşük AIC ($-564.57$) ile tüm değişkenleri içeren tam modeli seçmiştir.
- **Ridge Regresyon:** Genelleştirilmiş Çapraz Doğrulama (GCV) kriteri $\lambda = 0$ değerinde minimize olmuştur (HKB $= 0.00048$, L-W $= 0.00058$), bu da OLS çözümünün bu veri seti için yeterli performans verdiğini göstermektedir.

---

## Depo İçeriği
- `regression_analysis.R` — Tüm veri temizliği, varsayım testleri, değişken seçimi ve Ridge regresyon kodları
- `cleaned_data.txt` — Aykırı ve etkili gözlemlerden temizlenmiş nihai veri seti ($N = 156$)
- `report.pdf` — Tüm grafik ve R çıktılarını içeren 43 sayfalık detaylı analiz raporu

> **Not:** R betiği ham veri (`veriler.txt`, $N = 190$) üzerinden adım adım temizleme sürecini göstermektedir. Depoda paylaşılan `cleaned_data.txt` dosyası temizleme sonrası elde edilen nihai veri setine (`last_data`) karşılık gelmektedir.

## Kullanılan R Paketleri
`ggplot2`, `nortest`, `MASS`, `GGally`, `lmtest`, `car`, `perturb`, `olsrr`, `stats`

---

## Yazar
**Muzaffer Kaan Karcı**  
Hacettepe Üniversitesi, İstatistik Bölümü
