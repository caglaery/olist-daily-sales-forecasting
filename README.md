# Olist günlük satış tahmini: derin öğrenme modelleri ve baseline karşılaştırması

Brezilya e-ticaret platformu Olist'in günlük satış tutarını geçmiş 7 günün satışına bakarak tahmin etmeye çalıştım. MLP, 1D CNN, SimpleRNN ve LSTM modellerini kurdum ve hepsini iki basit tahmin yöntemiyle karşılaştırdım.

## Veri

- Kaynak: [Olist Brazilian E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)
- Teslim edilmiş siparişler SQL Server'da bir view ile birleştirildi, ürün fiyatları gün bazında toplandı.
- Dönem: 1 Ocak 2017 - 29 Ağustos 2018, 606 gün
- Para birimi: Brezilya reali (BRL)
- Satış olmayan günler doğrusal interpolasyonla dolduruldu.

Veri dosyaları repoda yok, Kaggle'dan indirilebilir.

## Yöntem

- Veri zamana göre bölündü: %70 train, %15 validation, %15 test (424 / 91 / 91 gün).
- MinMaxScaler yalnızca train verisiyle fit edildi. Validation ve test dönemleri ölçekleme sırasında görülmedi.
- Her tahmin için geçmiş 7 gün kullanıldı. ACF ve PACF grafiklerinde haftalık döngü net görüldüğü için bu süreyi seçtim.
- LSTM'in hiperparametreleri Keras Tuner ile arandı.
- Karşılaştırma için iki baseline kullandım: dünkü satış ve geçen haftanın aynı günü.
- Model seçimi validation RMSE'ye göre yapıldı. Test seti yalnızca en sonda raporlandı.

## Sonuçlar (test seti)

| Tahmin | RMSE | MAPE |
|---|---|---|
| SimpleRNN | 6.891 | %31,05 |
| LSTM | 7.083 | %37,85 |
| Baseline: dünkü satış | 7.166 | %24,16 |
| MLP (validation'a göre seçilen) | 7.237 | %39,10 |
| 1D CNN | 9.138 | %49,65 |
| Baseline: geçen haftanın aynı günü | 10.481 | %59,29 |

RMSE'ye göre SimpleRNN ve LSTM dünkü satış baseline'ını çok az farkla geçiyor, MAPE'ye göre ise baseline bütün modellerden iyi. Yalnızca geçmiş 7 günün satışını kullanan derin öğrenme modelleri basit bir tahmine göre anlamlı bir üstünlük sağlamadı.

## Bilinen sorunlar

**Son 8 gün MAPE'yi şişiriyor.** Olist verisi Ağustos 2018 sonunda bittiği için 22-29 Ağustos arasında kayıtlı sipariş sayısı hızla düşüyor. Bu günlerde gerçek satış neredeyse sıfıra iniyor, modeller ise 14.000-20.000 BRL tahmin etmeye devam ediyor. Satışın çok düşük olduğu günlerde küçük bir sapma bile yüzde olarak büyük bir hataya dönüştüğü için test MAPE değerleri olduğundan yüksek görünüyor. Bu düşüş gerçek bir satış kaybı değil, verinin toplandığı dönemin bitmesinden kaynaklanıyor.

**Dış değişken yok.** Modeller yalnızca geçmiş satışa bakıyor. Black Friday gibi kampanya günlerini önceden bilemedikleri için sivri tepeleri yakalayamıyorlar.

## Sonraki adımlar

- Seriyi 20 Ağustos 2018'de kesip modelleri yeniden değerlendirmek
- Kampanya ve özel gün bilgisini modele eklemek
- Modelleri birden fazla zaman penceresinde test etmek (rolling validation)



- `olist_final_ödev.sql`: tabloları birleştiren SQL Server view'ı
- `olist_asıl_dataset.ipynb`: view çıktısını temizleyip `olist_en_son.xlsx` dosyasını oluşturur
- `ÇAĞLA_ERYILMAZ_ZAMAN_SERİSİ_final.ipynb`: zaman serisi analizi ve modeller
