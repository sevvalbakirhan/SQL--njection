# SQL Enjeksiyonu Deneyi (v3): kurulum, calistirma, protokol

> Yalnizca **izole laboratuvarda ve sentetik veritabaninda** calistirin. Saldiri girdileri salt-okunur ve zararsizdir
> (DROP, xp_cmdshell vb. yok); gercek sistemlere karsi kullanilmamalidir.

## Icindekiler
| Yol | Gorev |
|---|---|
| `SqliLab/` | C# (.NET 8) deney uygulamasi: 4 yontem, ortak telemetri, yuksek cozunurluklu olcum |
| `SqliLab/girdiler.csv` | 200 etiketli girdi (50 Normal, 50 ZararsizOzel, 100 Saldiri = 10 tur x 10) |
| `analiz/girdi_uret.py` | `girdiler.csv`'yi sabit ve tekrarlanabilir uretir |
| `analiz/analiz.py` | Tek analiz betigi: `dogrula` (eski V2) ve `analiz` (yeni calistirma) |
| `analiz/test/simule_veri.py` | Yalnizca boru hatti testi icin SAHTE veri; sonuc degildir |
| `dogrulama_ciktisi/` | Eski V2 ham verisinden yeniden hesaplanan tablolar (Asama 1) |

## Gereksinimler
- Windows, .NET 8 SDK, SQL Server Express (Windows kimlik dogrulamasi), Python 3.10+ (`pip install -r requirements.txt`).
- Sunucu adi: `SQLI_LAB_SERVER` ortam degiskeni (varsayilan `.\SQLEXPRESS`). Baglanti dizesinde sifre tutulmaz; kodda makine adi yoktur.
- Olcumden once: diger agir uygulamalari kapatin, guc planini "Yuksek performans" yapin, ayni kosulda tum calistirmalari yapin.

## Calistirma (adim adim)
```powershell
cd SqliLab
python ..\analiz\girdi_uret.py girdiler.csv
dotnet run -c Release -- --mode kural-testi            # veritabani gerekmez; gozlem kurali TP/FP kontrolu
dotnet run -c Release -- --mode main --reps 25         # ana deney, ~40.000 olcum
dotnet run -c Release -- --mode benchmark --reps 100   # ayri benchmark (zaman tabanli girdiler haric)
cd ..\analiz
python analiz.py analiz --ham ..\SqliLab\cikti\<RunId>\ham_olcum.csv --cikti ..\sonuc_main
python analiz.py analiz --ham ..\SqliLab\cikti\<RunId2>\ham_olcum.csv --cikti ..\sonuc_benchmark
```
Her calistirma `SqliLab/cikti/<RunId>/` altina sunlari yazar: `ham_olcum.csv`, `telemetri_gunlugu.log`, `deney_meta.json`
(RunId, surumler, veritabani icerik hash'i, girdi dosyasi hash'i, zamanlayici cozunurlugu, derleme turu).
Ham veri, gunluk ve rapor ayni `RunId` ile baglanir.

## Deney protokolu (ozet)
1. **Olcum siniri:** surec ici veri erisim cagrisi (havuzdan baglanti alma, sorgu, satir okuma). HTTP katmani yoktur.
   `Stopwatch.GetTimestamp` ile mikrosaniye; `SureUs` = cagrinin tamami (telemetri dahil), `SorguUs` = yalniz sorgu,
   `TelemetriUs` = gozlem katmaninin eklediği sure. `0 ms` yerine gercek mikrosaniye degerleri raporlanir.
2. **Soguk baslangic:** her yontemin surecteki ilk cagrisi (`Phase=Cold`, sira rastgele). Isinma: yontem x telemetri basina 100 cagri, atilir.
3. **Rastgelelestirme:** tum denemeler (girdi x yontem x telemetri x tekrar) sabit tohumla (`--seed`) karistirilir; `SiraNo` kaydedilir.
4. **Kontroller:** `Pooling=True; Min=4; Max=100`; EF Core her cagrida yeni `DbContext`, `AsNoTracking`; veritabani her calistirmada DROP/CREATE/INSERT ile
   kurulur, icerik hash'i `deney_meta.json`'a yazilir; .NET, SqlClient, EF Core, SQL Server surumleri ve collation kaydedilir.
5. **Ortak telemetri (4x2 tasarimi):** `TelemetriModu = Kapali | Acik`. Gozlem katmani dort yontemde ayni kurallari kullanir ve
   etikete/senaryo adina bakmaz: (a) girdi imzasi (`Inspect`), (b) sonuc anomalisi (girdiyle eslesmeyen satir, sure >= esik, hata).
   Siniflar: `Engelleme`, `TespitEtkili`, `Izolasyon`, `Tespit`, `Bilgi`, `Yok`. WAF/SIEM deneysel olarak yapilmamistir; gelecek calisma.
6. **Yetkisiz veri:** donen her satirin `KullaniciAdi` degeri girdiyle karsilastirilir; eslesmeyen satir sayisi `YetkisizKayit`'tir.
   Hata (`HataTuru`), kayit donusu ve yetkisiz erisim ayri sutunlardir. `Etki` = yetkisiz kayit **veya** beklenenden farkli kayit sayisi **veya** sure >= 250 ms.
   Not: Boolean "yanlis" kol (`AND 1=2`) sonucu beklenenle ayni kalir; bu kol `Etki=0` olur ve yalnizca imza/sonuc karsilastirmasiyla gorulur.
7. **Istatistik (`analiz.py`):** birim = girdi (tekrarlar girdi icinde ozetlenir, bagimsiz ornek sayilmaz); GA = girdi duzeyinde kume bootstrap (5000);
   Friedman (blok=girdi), ikili Wilcoxon + Holm, rank-biserial; tespit icin TP/FP/TN/FN, precision, recall, F1, FPR, FNR (Wilson GA);
   Normal, ZararsizOzel ve Saldiri ayri raporlanir.

## Veri sozlugu (`ham_olcum.csv`)
| Sutun | Anlam |
|---|---|
| RunId, Phase, SiraNo | Calistirma kimligi; Cold/Main/Benchmark; rastgele yurutme sirasi |
| Yontem, TelemetriModu | DynamicSql / FilteredDynamicSql / ParameterizedSql / EfCoreOrm; Kapali / Acik |
| InputId, Kategori, SaldiriTuru, TehditEtiketi, Girdi, TekrarNo | Girdi kimligi ve etiketi |
| SureUs, SorguUs, TelemetriUs | Mikrosaniye (bkz. protokol 1) |
| KayitSayisi, BeklenenKayit, YetkisizKayit | Donen / beklenen / girdiyle eslesmeyen satir sayisi |
| HataTuru, SqlHataNo, Engellendi | Istisna turu, SQL hata no, kara liste engeli (0/1) |
| Etki | Saldirinin gozlenebilir etkisi (protokol 6) |
| TelTespit, TelImza, TelSonuc, TelBilgi, TelIzole, TelSeviye, TelKurallar | Gozlem katmani ciktisi (telemetri Kapali iken 0/bos) |

## Bilinen sinirlar
- Tek makine, ag gecikmesi yok; sentetik 4 satirlik tablo (sorgu sureleri cok kisa, 10^2 us mertebesi).
- Gozlem katmani gunluk yazimi ayri bir is parcacigiyla yapilir (kuyruga ekleme olculur, disk yazimi olculmez).
- SQL Server varsayilan collation'i harf duyarsizdir (`SEVVAL` = `sevval`); `BeklenenKayit` buna gore hesaplanir.
- Imza kurallari sezgiseldir (regex); `--mode kural-testi` ile dogrulugu veritabanisiz gorulebilir.
- **Bu C# kodu yazilirken derlenip calistirilamamistir** (gelistirme ortaminda .NET SDK yoktu). Derleme hatasi olursa hata iletisini paylasin.
