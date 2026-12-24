# Madde madde değişiklik raporu (hoca geri bildirimi, 9 Aralık 2026)

Durum: **Hazır** = dosya teslim paketinde; **Çalıştırınca** = Şevval'in deneyi çalıştırmasından sonra tamamlanır; **Bekliyor** = yeni veriye bağlı.

| # | Aşama | İşlem | Dosya / bölüm | Kanıt | Durum |
|---|---|---|---|---|---|
| 1 | 1 | V2 ham veriden Tablo VII yeniden hesaplandı, makale ve `final_analiz_raporu.md` ile karşılaştırıldı | `analiz/analiz.py dogrula`, `dogrulama_ciktisi/` | 16 hücrenin 11'i uyumsuz; hocanın 7 örneği doğrulandı, 4+ ek sapma bulundu | Hazır |
| 2 | 1 | UNION tutarsızlığı çözümlendi | Tutarsızlık raporu (Docs), `dogrulama_ciktisi/tablolar/union_kontrol.csv` | Ham veri: 25/25 DINAMIK_OK, 5 kayıt, SqlException yok; olası neden 4/5 sütunlu yük | Hazır (neden doğrulanmadı) |
| 3 | 1 | Her çalıştırmaya benzersiz `RunId`; ham veri, günlük, meta aynı klasörde | `SqliLab/Program.cs`, `deney_meta.json` | Kod | Çalıştırınca |
| 4 | 1 | UNION sonucu satır içeriğiyle doğrulanır; hata / kayıt / yetkisiz erişim ayrı sütun | `DataAccess.cs`, `Row.YetkisizKayit`, `HataTuru` | Kod | Çalıştırınca |
| 5 | 1 | Tek analiz betiği tabloları ve grafikleri üretir | `analiz/analiz.py` | Sahte veriyle uçtan uca sınandı (sonuç değildir) | Hazır |
| 6 | 1 | TR/EN özet, katkılar, sonuç bölümleri güncellenecek | Makale | — | Bekliyor |
| 7 | 2 | Yüksek çözünürlüklü zaman ölçümü; ölçüm sınırı tanımı | `Program.cs` (`Stopwatch.GetTimestamp`), README protokol 1 | Kod, `deney_meta.json` | Çalıştırınca |
| 8 | 2 | Soğuk başlangıç / ısınma ayrımı; rastgele sıra; 100 tekrarlı ayrı benchmark | `--mode main/benchmark`, `Phase` sütunu | Kod | Çalıştırınca |
| 9 | 2 | Bağlantı havuzu, DbContext ömrü, veritabanı içeriği ve sürümler kaydedilir | `deney_meta.json` | Kod | Çalıştırınca |
| 10 | 2 | Tekrar ve benzersiz girdi ayrı raporlanır; 200 etiketli girdi (50/50/100) | `girdiler.csv`, `analiz.py` | 200 girdi, tümü benzersiz | Hazır |
| 11 | 3 | Dört yöntemde ortak, etiketsiz gözlem katmanı; Tespit/Engelleme/İzolasyon/Bilgi ayrı sınıflar | `Telemetry.cs` | Kural testi: TP 99, FP 3, TN 97, FN 1 (Python eşleniğiyle) | Hazır; C# çalıştırınca |
| 12 | 3 | Telemetri açık/kapalı 4×2 tasarım; tespit başarısı ve ek gecikme | `TelemetriModu`, `analiz.py` (telemetri_maliyeti, tespit_metrikleri) | Kod | Çalıştırınca |
| 13 | 3 | WAF/SIEM deneysel değil, gelecek çalışma olarak yazılacak | Makale Sonuç | — | Bekliyor |
| 14 | 4 | Ortalama, medyan, SD, IQR, P95, %95 GA (girdi kümelemeli bootstrap) | `analiz.py` | Sahte veriyle sınandı | Hazır |
| 15 | 4 | Friedman, ikili Wilcoxon + Holm, rank-biserial / Kendall W | `analiz.py` | Sahte veriyle sınandı | Hazır |
| 16 | 4 | TP/FP/TN/FN, precision, recall, F1, FPR, FNR; Normal ve saldırı ayrı | `analiz.py` | Sahte veriyle sınandı | Hazır |
| 17 | 4 | "Dört zararsız girdiyle genel FPR" iddiası kaldırılacak | Makale Tablo X, Özet | — | Bekliyor |
| 18 | 5 | 2021–2026 hakemli kaynaklar (22–30), DOI doğrulama, literatür karşılaştırma tablosu | Makale | — | Bekliyor (ayrı iş) |
| 19 | 5 | Özgünlük: ortak telemetri altında güvenli erişim ve görünürlük; başlık önerisi | Makale | — | Bekliyor |
| 20 | 6 | README, kurulum, protokol, veri sözlüğü | `README.md` | — | Hazır |
| 21 | 6 | Teslim paketinde bin/obj, Git geçmişi, bağlantı sırrı, makine adı yok | Paket | Kodda makine adı yok; sunucu `SQLI_LAB_SERVER` ile verilir | Hazır |
| 22 | 6 | Güncellenmiş makale (DOCX, PDF) | Makale | — | Bekliyor (yeni sonuçlarla) |

Açık not: C# kodu geliştirme ortamında derlenemedi (.NET SDK yoktu). İlk `dotnet build` hatası çıkarsa iletisini paylaşın.
