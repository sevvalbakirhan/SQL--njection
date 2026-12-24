# Windows PowerShell. Izole laboratuvar, sentetik veri. Calistirmadan once SQL Server Express'in acik oldugunu kontrol edin.
# Sunucu adi: ortam degiskeni SQLI_LAB_SERVER (varsayilan .\SQLEXPRESS). Ornek: $env:SQLI_LAB_SERVER = "localhost\SQLEXPRESS01"
$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot\SqliLab"

python ..\analiz\girdi_uret.py girdiler.csv                    # etiketli 200 girdi (sabit)
dotnet run -c Release -- --mode kural-testi                    # gozlem kurali veritabanisiz kontrol
dotnet run -c Release -- --mode main --reps 25                 # ana deney (~40.000 olcum)
dotnet run -c Release -- --mode benchmark --reps 100           # ayri performans benchmark'i

# Analiz (en son iki RunId icin elle yol verin):
#   python ..\analiz\analiz.py analiz --ham SqliLab\cikti\<RunId>\ham_olcum.csv --cikti sonuc_main
